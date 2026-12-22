using FastEndpoints;
using Microsoft.AspNetCore.DataProtection;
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

/// <summary>Names the rider who pressed Connect, so an approval can only land on the account that asked for it.</summary>
public sealed class ConnectionStateTokens(IDataProtectionProvider provider, TimeProvider time) : UserToken(provider, time)
{
    protected override string Purpose => "velomine.connect.wahoo";

    public override TimeSpan Lifetime => TimeSpan.FromMinutes(15);
}

public sealed class StartConnection(
    WahooClient wahoo,
    ConnectionStateTokens states,
    IOptions<ConnectionsOptions> options,
    IOptions<PublicUrlOptions> address) : Endpoint<ConnectionServiceRequest, StartConnectionResponse>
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

        await Send.OkAsync(new StartConnectionResponse(
            wahoo.AuthorizeUrl(FinishConnection.RedirectUri(address.Value), states.Issue(User.UserId()))), ct);
    }
}
