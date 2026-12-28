using System.Security.Cryptography;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;

namespace Velomine.Server.Features.Connections;

/// <summary>The one place that reads and writes a connection's tokens. They are encrypted in the database and never logged.</summary>
public sealed class ConnectionTokens(
    VelomineDbContext db,
    IEnumerable<ServiceClient> services,
    IDataProtectionProvider protection,
    TimeProvider time,
    ILogger<ConnectionTokens> logger)
{
    private readonly IDataProtector protector = protection.CreateProtector("velomine.connection-tokens");

    public ServiceClient Client(ServiceConnection connection) => services.Single(s => s.Service == connection.Service);

    public string Protect(string secret) => protector.Protect(secret);

    public string Unprotect(string secret) => protector.Unprotect(secret);

    /// <summary>Puts new tokens on the connection. The caller saves.</summary>
    public void SetTokens(ServiceConnection connection, ServiceTokens tokens)
    {
        connection.AccessToken = protector.Protect(tokens.AccessToken);
        connection.RefreshToken = protector.Protect(tokens.RefreshToken ?? throw new ServiceRefusedException());
        connection.AccessTokenExpiresAt = time.GetUtcNow().AddSeconds(tokens.ExpiresIn);
    }

    /// <summary>
    /// A token that works for the next few minutes, renewed when needed. A renewed pair is saved before it is used:
    /// a service may end the old pair at the first call with the new one.
    /// </summary>
    public async Task<string> AccessTokenAsync(ServiceConnection connection, CancellationToken ct)
    {
        try
        {
            if (connection.AccessTokenExpiresAt > time.GetUtcNow().AddMinutes(5)) return protector.Unprotect(connection.AccessToken);
            var refresh = protector.Unprotect(connection.RefreshToken);
            var tokens = await Client(connection).RefreshAsync(refresh, ct);
            // A service that sends no new refresh token goes on accepting this one.
            SetTokens(connection, tokens with { RefreshToken = tokens.RefreshToken ?? refresh });
            await db.SaveChangesAsync(ct);
            return tokens.AccessToken;
        }
        catch (CryptographicException)
        {
            // The server's keys were replaced, so what is stored can no longer be read.
            throw new ServiceRefusedException();
        }
    }

    /// <summary>
    /// Withdraws the approval at the service. Best effort: one that is down or already forgot the rider must not keep
    /// them from disconnecting here, or from deleting their account.
    /// </summary>
    public async Task RevokeAsync(Guid userId, string service, CancellationToken ct)
    {
        if (await db.ServiceConnections.FirstOrDefaultAsync(c => c.UserId == userId && c.Service == service, ct)
            is not { } connection) return;
        try
        {
            await Client(connection).RevokeAsync(await AccessTokenAsync(connection, ct), ct);
        }
        catch (Exception ex) when (ex is HttpRequestException or ServiceRefusedException or System.Text.Json.JsonException or DbUpdateException
            || (ex is TaskCanceledException && !ct.IsCancellationRequested))
        {
            logger.LogWarning("Could not withdraw an approval at {Service} ({Exception}).", service, ex.GetType().Name);
        }
    }

    /// <summary>Withdraws every approval, before the account goes.</summary>
    public async Task RevokeAllAsync(Guid userId, CancellationToken ct)
    {
        foreach (var service in await db.ServiceConnections.Where(c => c.UserId == userId).Select(c => c.Service).ToListAsync(ct))
            await RevokeAsync(userId, service, ct);
    }
}
