using FastEndpoints;
using Microsoft.AspNetCore.Authentication;
using Microsoft.Extensions.Options;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Connections;

public sealed class ConnectionServiceRequest
{
    /// <summary>"wahoo".</summary>
    public string Service { get; set; } = "";
}

/// <summary>The service's own page, where the rider signs in and approves. Open it in the browser that is signed in here.</summary>
public sealed record StartConnectionResponse(string Url);

public sealed class StartConnection(IOptions<ConnectionsOptions> options) : Endpoint<ConnectionServiceRequest, StartConnectionResponse>
{
    public override void Configure()
    {
        Post("connections/{service}/start");
        Description(d => d.Produces<StartConnectionResponse>(200).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(ConnectionServiceRequest req, CancellationToken ct)
    {
        if (req.Service != ConnectionServices.Wahoo || !options.Value.Wahoo.Enabled)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        // Answered by WahooSignIn, with the cookie that ties the approval to this browser.
        var properties = new AuthenticationProperties { Items = { [WahooSignIn.RiderItem] = User.UserId().ToString() } };
        await Send.ResultAsync(Results.Challenge(properties, [ConnectionServices.Wahoo]));
    }
}
