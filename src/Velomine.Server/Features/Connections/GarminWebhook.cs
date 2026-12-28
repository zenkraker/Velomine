using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using FastEndpoints;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Velomine.Server.Data;

namespace Velomine.Server.Features.Connections;

/// <summary>
/// Garmin says which activities have a file, and who disconnected or changed what they allow. A file's address is kept
/// for ConnectionSync, which also asks Garmin itself what is still allowed: nothing here ends a connection.
/// </summary>
public sealed class GarminWebhook(
    VelomineDbContext db, IOptions<ConnectionsOptions> options, ConnectionTokens tokens, TimeProvider time) : EndpointWithoutRequest
{
    private const int MaxBodyBytes = 1024 * 1024;

    private sealed record Message(List<Notice>? ActivityFiles, List<Notice>? Deregistrations, List<Notice>? UserPermissionsChange);

    private sealed record Notice(string? UserId, JsonElement ActivityId, string? FileType, string? CallbackUrl);

    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public override void Configure()
    {
        Post("connections/garmin/webhook/{token}");
        AllowAnonymous(); // Garmin signs nothing, so the address itself holds the secret
        Options(b => b.WithMetadata(new RequestSizeLimitAttribute(MaxBodyBytes)));
        Description(d => d.ExcludeFromDescription()); // only Garmin calls it, so it is not in the app's client
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var app = options.Value.Garmin;
        if (!app.WebhookEnabled || !CryptographicOperations.FixedTimeEquals(
                Encoding.UTF8.GetBytes(Route<string>("token") ?? ""), Encoding.UTF8.GetBytes(app.WebhookToken!)))
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        var message = await JsonSerializer.DeserializeAsync<Message>(HttpContext.Request.Body, Json, ct);
        foreach (var notice in message?.ActivityFiles ?? [])
        {
            if (notice is { FileType: "FIT", UserId: { } rider } && notice.ActivityId.ValueKind is JsonValueKind.Number or JsonValueKind.String
                && Uri.TryCreate(notice.CallbackUrl, UriKind.Absolute, out var file) && GarminClient.IsFile(file))
                await KeepAsync(rider, notice.ActivityId.ToString(), file, ct);
        }

        await db.SaveChangesAsync(ct);
        // After the addresses are saved, so a check that starts now finds them.
        foreach (var rider in new[] { message?.ActivityFiles, message?.Deregistrations, message?.UserPermissionsChange }
            .SelectMany(n => n ?? []).Select(n => n.UserId).OfType<string>().Distinct())
            await db.MakeDueAsync(ConnectionServices.Garmin, rider, time.GetUtcNow(), ct);

        // Garmin sends anything but a 200 again.
        await Send.OkAsync(ct);
    }

    private async Task KeepAsync(string rider, string externalId, Uri file, CancellationToken ct)
    {
        var connections = await db.ServiceConnections.AsNoTracking()
            .Where(c => c.Service == ConnectionServices.Garmin && c.ExternalUserId == rider).Select(c => c.Id).ToListAsync(ct);
        foreach (var id in connections)
        {
            var activity = await db.ConnectionActivities.FindAsync([id, externalId], ct);
            if (activity is null)
                db.ConnectionActivities.Add(activity = new ConnectionActivity { ConnectionId = id, ExternalId = externalId });
            else if (activity.FileUrl is null)
                continue; // already here
            activity.FileUrl = tokens.Protect(file.AbsoluteUri);
        }
    }
}
