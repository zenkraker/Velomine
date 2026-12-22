using System.Text.Json;
using FastEndpoints;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Connections;

public sealed class FinishConnectionRequest
{
    public string? Code { get; set; }

    public string? State { get; set; }

    /// <summary>Set by Wahoo instead of a code, "access_denied" when the rider said no.</summary>
    public string? Error { get; set; }
}

/// <summary>
/// Where Wahoo sends the browser after the rider answered. Always ends with a redirect to the Connections page, which
/// says how it went. The browser must be signed in as the rider who pressed Connect: without that check, someone could
/// have another person approve and collect that person's rides in their own account.
/// </summary>
public sealed class FinishConnection(
    VelomineDbContext db,
    WahooClient wahoo,
    WahooConnections connections,
    ConnectionStateTokens states,
    IOptions<ConnectionsOptions> options,
    IOptions<PublicUrlOptions> address,
    TimeProvider time,
    ILogger<FinishConnection> logger) : Endpoint<FinishConnectionRequest>
{
    private const string Path = "connections/wahoo/callback";

    /// <summary>Registered at Wahoo by the operator; built from the public address, never from the Host header.</summary>
    public static string RedirectUri(PublicUrlOptions address) => address.PublicUrl.TrimEnd('/') + "/api/v1/" + Path;

    public override void Configure()
    {
        Get(Path);
        AllowAnonymous(); // a signed-out browser gets the page that says so, not a bare 401
    }

    public override async Task HandleAsync(FinishConnectionRequest req, CancellationToken ct)
    {
        if (!options.Value.Wahoo.Enabled)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        await Send.RedirectAsync("/profile/connections?result=" + await FinishAsync(req, ct), allowRemoteRedirects: false);
    }

    private async Task<string> FinishAsync(FinishConnectionRequest req, CancellationToken ct)
    {
        if (User.Identity?.IsAuthenticated != true || states.Read(req.State ?? "") != User.UserId()) return "expired";
        if (req.Error is not null) return "denied";
        if (string.IsNullOrEmpty(req.Code)) return "failed";

        WahooTokens tokens;
        string externalId;
        try
        {
            tokens = await wahoo.ExchangeAsync(req.Code, RedirectUri(address.Value), ct);
            externalId = await wahoo.UserIdAsync(tokens.AccessToken, ct);
        }
        catch (Exception ex) when (ex is HttpRequestException or WahooRefusedException or JsonException
            || (ex is TaskCanceledException && !ct.IsCancellationRequested))
        {
            logger.LogWarning("Connecting to Wahoo failed ({Exception}).", ex.GetType().Name);
            return "failed";
        }

        var userId = User.UserId();
        var connection = await db.ServiceConnections
            .FirstOrDefaultAsync(c => c.UserId == userId && c.Service == ConnectionServices.Wahoo, ct);
        if (connection is null)
        {
            connection = new ServiceConnection { Id = Guid.CreateVersion7(), UserId = userId, Service = ConnectionServices.Wahoo };
            db.ServiceConnections.Add(connection);
        }

        connection.ExternalUserId = externalId;
        connections.SetTokens(connection, tokens);
        connection.ConnectedAt = time.GetUtcNow();
        connection.Error = null;
        // Every page again: what was recorded while the connection was broken may be further back than the first one.
        connection.HistoryDone = false;
        connection.NextCheckAt = time.GetUtcNow();
        await db.SaveChangesAsync(ct);
        return "connected";
    }
}
