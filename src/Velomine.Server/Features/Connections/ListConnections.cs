using FastEndpoints;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Connections;

/// <summary>A service this server offers, and the rider's connection to it when there is one.</summary>
/// <param name="Service">"wahoo", "hammerhead" or "garmin".</param>
/// <param name="Error">"reconnect" when the rider must approve again, "unavailable" while the service does not answer; null otherwise.</param>
/// <param name="Importing">The rides from before the connection are still coming in.</param>
public sealed record ConnectionResponse(
    string Service, bool Connected, DateTimeOffset? ConnectedAt, DateTimeOffset? LastSyncAt, string? Error, bool Importing);

public sealed record ConnectionsResponse(IReadOnlyList<ConnectionResponse> Connections);

/// <summary>The services this server has app keys for. Empty when the operator set none.</summary>
public sealed class ListConnections(VelomineDbContext db, IEnumerable<ServiceClient> services) : EndpointWithoutRequest<ConnectionsResponse>
{
    public override void Configure()
    {
        Get("connections");
        Description(d => d.Produces<ConnectionsResponse>(200).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var userId = User.UserId();
        var mine = await db.ServiceConnections.AsNoTracking().Where(c => c.UserId == userId).ToDictionaryAsync(c => c.Service, ct);
        await Send.OkAsync(new ConnectionsResponse(
        [
            .. services.Where(s => s.App.Enabled).Select(s =>
            {
                var c = mine.GetValueOrDefault(s.Service);
                return new ConnectionResponse(
                    s.Service, c is not null, c?.ConnectedAt, c?.LastSyncAt, c?.Error, c is { HistoryDone: false, Error: null });
            }),
        ]), ct);
    }
}
