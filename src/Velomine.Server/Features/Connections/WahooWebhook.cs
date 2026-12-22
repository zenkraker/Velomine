using System.Security.Cryptography;
using System.Text;
using System.Text.Json.Serialization;
using FastEndpoints;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Velomine.Server.Data;

namespace Velomine.Server.Features.Connections;

public sealed record WahooWebhookUser(long Id);

public sealed class WahooWebhookRequest
{
    [JsonPropertyName("webhook_token")]
    public string? WebhookToken { get; set; }

    [JsonPropertyName("user")]
    public WahooWebhookUser? Rider { get; set; }
}

/// <summary>
/// Wahoo says a rider has something new. Nothing in the message is used but who: the ride is then read from Wahoo itself
/// at the next look (see WahooSync), so a forged message can at worst cause an extra check.
/// </summary>
public sealed class WahooWebhook(VelomineDbContext db, IOptions<ConnectionsOptions> options, TimeProvider time)
    : Endpoint<WahooWebhookRequest>
{
    private const long MaxBodyBytes = 256 * 1024;

    public override void Configure()
    {
        Post("connections/wahoo/webhook");
        AllowAnonymous(); // Wahoo proves itself with the token in the body
        Options(b => b.WithMetadata(new RequestSizeLimitAttribute(MaxBodyBytes)));
        Description(d => d.Accepts<WahooWebhookRequest>("application/json").Produces(200).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(WahooWebhookRequest req, CancellationToken ct)
    {
        if (!options.Value.Wahoo.WebhookEnabled)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        if (!CryptographicOperations.FixedTimeEquals(
                Encoding.UTF8.GetBytes(req.WebhookToken ?? ""), Encoding.UTF8.GetBytes(options.Value.Wahoo.WebhookToken!)))
        {
            await Send.UnauthorizedAsync(ct);
            return;
        }

        if (req.Rider is { } rider)
        {
            var externalId = rider.Id.ToString(System.Globalization.CultureInfo.InvariantCulture);
            // A connection that waits for the rider has no next check, and a webhook does not give it one.
            await db.ServiceConnections
                .Where(c => c.Service == ConnectionServices.Wahoo && c.ExternalUserId == externalId && c.NextCheckAt != null)
                .ExecuteUpdateAsync(s => s.SetProperty(c => c.NextCheckAt, time.GetUtcNow()), ct);
        }

        // Wahoo retries anything but a 200.
        await Send.OkAsync(ct);
    }
}
