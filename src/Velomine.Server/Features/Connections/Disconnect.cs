using FastEndpoints;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Connections;

/// <summary>
/// Withdraws the approval at the service and forgets the tokens. The rides already here stay: they are the rider's, and
/// each one can be deleted like any other.
/// </summary>
public sealed class Disconnect(VelomineDbContext db, ConnectionTokens tokens) : Endpoint<ConnectionServiceRequest>
{
    public override void Configure()
    {
        Delete("connections/{service}");
        Description(d => d.Produces(204).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(ConnectionServiceRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        // Works with the app keys removed too, so a rider can always take the tokens out.
        if (!await db.ServiceConnections.AnyAsync(c => c.UserId == userId && c.Service == req.Service, ct))
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        await tokens.RevokeAsync(userId, req.Service, ct);
        await db.ServiceConnections.Where(c => c.UserId == userId && c.Service == req.Service).ExecuteDeleteAsync(ct);
        await Send.NoContentAsync(ct);
    }
}
