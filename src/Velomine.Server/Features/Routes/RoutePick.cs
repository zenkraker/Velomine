using FastEndpoints;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Routes;

/// <summary>
/// A route the rider chose with "Ride this" so it is listed on their Next page. It is the rider's own choice, kept
/// only for them: a route someone else shared is picked for this rider alone, and nobody else learns of it. It goes
/// with the account and with the route.
/// </summary>
public sealed class RoutePick
{
    public Guid UserId { get; set; }

    public Guid RouteId { get; set; }

    public DateTimeOffset PickedAt { get; set; }
}

public sealed class RoutePickConfiguration : IEntityTypeConfiguration<RoutePick>
{
    public void Configure(EntityTypeBuilder<RoutePick> pick)
    {
        pick.ToTable("route_picks", "routes");
        pick.HasKey(p => new { p.UserId, p.RouteId });
        pick.HasOne<Velomine.Server.Features.Accounts.User>().WithMany().HasForeignKey(p => p.UserId).OnDelete(DeleteBehavior.Cascade);
        pick.HasOne<CyclingRoute>().WithMany().HasForeignKey(p => p.RouteId).OnDelete(DeleteBehavior.Cascade);
        pick.HasIndex(p => new { p.UserId, p.PickedAt });
    }
}

/// <summary>
/// "Ride this": lists a route on the rider's Next page. Only a route the rider may see can be chosen, and choosing it
/// again changes nothing.
/// </summary>
public sealed class PickRoute(VelomineDbContext db, TimeProvider time) : Endpoint<RouteIdRequest>
{
    public override void Configure()
    {
        Put("routes/{id}/next");
        Description(d => d.Produces(204).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(RouteIdRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var clubId = await RouteQueries.ClubIdAsync(db, userId, ct);
        if (!await RouteQueries.Visible(db, userId, clubId).AnyAsync(r => r.Id == req.Id, ct))
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        if (!await db.RoutePicks.AnyAsync(p => p.UserId == userId && p.RouteId == req.Id, ct))
        {
            db.RoutePicks.Add(new RoutePick { UserId = userId, RouteId = req.Id, PickedAt = time.GetUtcNow() });
            await db.SaveChangesAsync(ct);
        }

        await Send.NoContentAsync(ct);
    }
}

/// <summary>Takes a route off the rider's Next page. The route itself is untouched; any other rider's pick is not theirs to change.</summary>
public sealed class UnpickRoute(VelomineDbContext db) : Endpoint<RouteIdRequest>
{
    public override void Configure()
    {
        Delete("routes/{id}/next");
        Description(d => d.Produces(204).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(RouteIdRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        await db.RoutePicks.Where(p => p.UserId == userId && p.RouteId == req.Id).ExecuteDeleteAsync(ct);
        await Send.NoContentAsync(ct);
    }
}
