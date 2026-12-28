using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using FastEndpoints;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;
using Velomine.Server.Data;

namespace Velomine.Server.Features.Connections;

/// <summary>Hammerhead says a rider has a new activity. As with Wahoo's, only who it is about is used.</summary>
public sealed class HammerheadWebhook(VelomineDbContext db, IOptions<ConnectionsOptions> options, TimeProvider time) : EndpointWithoutRequest
{
    private const int MaxBodyBytes = 16 * 1024;

    public override void Configure()
    {
        Post("connections/hammerhead/webhook");
        AllowAnonymous(); // Hammerhead proves itself by signing the body
        Options(b => b.WithMetadata(new RequestSizeLimitAttribute(MaxBodyBytes)));
        Description(d => d.ExcludeFromDescription()); // only Hammerhead calls it, so it is not in the app's client
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var app = options.Value.Hammerhead;
        if (!app.WebhookEnabled)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        using var body = new MemoryStream();
        await HttpContext.Request.Body.CopyToAsync(body, ct);
        var expected = HMACSHA256.HashData(Encoding.UTF8.GetBytes(app.WebhookToken!), body.ToArray());
        if (!Signed(HttpContext.Request.Headers["X-Hmac-Signature"].ToString(), expected))
        {
            await Send.UnauthorizedAsync(ct);
            return;
        }

        using var message = JsonDocument.Parse(body.ToArray());
        if (message.RootElement.TryGetProperty("userId", out var rider))
            await db.MakeDueAsync(ConnectionServices.Hammerhead, rider.ToString(), time.GetUtcNow(), ct);
        await Send.OkAsync(ct);
    }

    /// <summary>Their documentation does not say how the signature is written, so both usual ways are read.</summary>
    private static bool Signed(string signature, byte[] expected)
    {
        var given = Encoding.UTF8.GetBytes(signature);
        return CryptographicOperations.FixedTimeEquals(given, Encoding.UTF8.GetBytes(Convert.ToHexStringLower(expected)))
            || CryptographicOperations.FixedTimeEquals(given, Encoding.UTF8.GetBytes(Convert.ToBase64String(expected)));
    }
}
