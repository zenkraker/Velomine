using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.OAuth;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Connections;

/// <summary>
/// What Velomine adds to ASP.NET Core's OAuth handler, which does the approval itself: it keeps the tokens for the rider
/// who pressed Connect instead of signing anyone in, and always ends on the Connections page, which says how it went.
/// </summary>
public sealed class ConnectionSignIn(VelomineDbContext db, IEnumerable<ServiceClient> services, ConnectionTokens tokens, TimeProvider time) : OAuthEvents
{
    /// <summary>The rider who pressed Connect, kept in the handler's own protected state.</summary>
    public const string RiderItem = "rider";

    private const string ResultPage = "/profile/connections?result=";

    /// <summary>The app asked with a POST, so it gets the address to open instead of a redirect it cannot follow.</summary>
    public override Task RedirectToAuthorizationEndpoint(RedirectContext<OAuthOptions> context) =>
        context.Response.WriteAsJsonAsync(new StartConnectionResponse(context.RedirectUri), context.HttpContext.RequestAborted);

    /// <summary>Anything thrown here ends in <see cref="RemoteFailure"/>.</summary>
    public override async Task CreatingTicket(OAuthCreatingTicketContext context)
    {
        var ct = context.HttpContext.RequestAborted;
        // The handler proved it is the same browser. Someone else may have signed in to it since.
        var signedIn = (await context.HttpContext.AuthenticateAsync()).Principal;
        if (signedIn?.Identity?.IsAuthenticated != true
            || signedIn.UserId().ToString() != context.Properties.Items[RiderItem])
            throw new AuthenticationFailureException("Another rider came back from the service.");
        if (context is not { AccessToken: { } access, RefreshToken: { } refresh, ExpiresIn: { } expiresIn })
            throw new AuthenticationFailureException("The service's answer has no tokens.");

        var service = context.Scheme.Name;
        var client = services.Single(s => s.Service == service);
        var externalId = await client.UserIdAsync(access, context.TokenResponse.Response!.RootElement, ct);
        var userId = signedIn.UserId();
        var connection = await db.ServiceConnections
            .FirstOrDefaultAsync(c => c.UserId == userId && c.Service == service, ct);
        if (connection is null)
        {
            connection = new ServiceConnection { Id = Guid.CreateVersion7(), UserId = userId, Service = service };
            db.ServiceConnections.Add(connection);
        }

        connection.ExternalUserId = externalId;
        tokens.SetTokens(connection, new(access, refresh, (int)expiresIn.TotalSeconds));
        connection.ConnectedAt = time.GetUtcNow();
        connection.Error = null;
        // Every page again: what was recorded while the connection was broken may be further back than the first one.
        connection.HistoryDone = !client.HasHistory;
        connection.NextCheckAt = time.GetUtcNow();
        await db.SaveChangesAsync(ct);
    }

    public override Task TicketReceived(TicketReceivedContext context) => End(context, "connected");

    public override Task AccessDenied(AccessDeniedContext context) => End(context, "denied");

    public override Task RemoteFailure(RemoteFailureContext context) => End(context, "failed");

    /// <summary>Handled here, so the handler signs nobody in.</summary>
    private static Task End<T>(HandleRequestContext<T> context, string result) where T : AuthenticationSchemeOptions
    {
        context.Response.Redirect(ResultPage + result);
        context.HandleResponse();
        return Task.CompletedTask;
    }
}
