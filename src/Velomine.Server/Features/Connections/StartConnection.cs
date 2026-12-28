using FastEndpoints;
using Microsoft.AspNetCore.Authentication;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Connections;

public sealed class ConnectionServiceRequest
{
    /// <summary>"wahoo", "hammerhead" or "garmin".</summary>
    public string Service { get; set; } = "";
}

/// <summary>The service's own page, where the rider signs in and approves. Open it in the browser that is signed in here.</summary>
public sealed record StartConnectionResponse(string Url);

public sealed class StartConnection(IEnumerable<ServiceClient> services) : Endpoint<ConnectionServiceRequest, StartConnectionResponse>
{
    public override void Configure()
    {
        Post("connections/{service}/start");
        Description(d => d.Produces<StartConnectionResponse>(200).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(ConnectionServiceRequest req, CancellationToken ct)
    {
        if (!services.Any(s => s.Service == req.Service && s.App.Enabled))
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        // Answered by ConnectionSignIn, with the cookie that ties the approval to this browser.
        var properties = new AuthenticationProperties { Items = { [ConnectionSignIn.RiderItem] = User.UserId().ToString() } };
        await Send.ResultAsync(Results.Challenge(properties, [req.Service]));
    }
}
