using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Routes;

public static class RouteSorts
{
    public const string Newest = "newest";
    public const string Shortest = "shortest";
    public const string Longest = "longest";

    public static readonly string[] All = [Newest, Shortest, Longest];
}

public sealed class ListRoutesRequest
{
    /// <summary>newest (default), shortest or longest.</summary>
    [QueryParam]
    public string? Sort { get; set; }

    /// <summary>Only routes of this surface: road, gravel, mountain or mixed.</summary>
    [QueryParam]
    public string? Surface { get; set; }

    /// <summary>True: only the routes the caller chose with "Ride this". Absent or false: no filter.</summary>
    [QueryParam]
    public bool? Picked { get; set; }
}

public sealed class ListRoutesValidator : Validator<ListRoutesRequest>
{
    public ListRoutesValidator()
    {
        RuleFor(x => x.Sort).Must(s => RouteSorts.All.Contains(s!)).When(x => x.Sort is not null)
            .WithMessage("Sort by newest, shortest or longest.");
        RuleFor(x => x.Surface).Must(s => RouteSurfaces.All.Contains(s!)).When(x => x.Surface is not null)
            .WithMessage("Choose road, gravel, mountain or mixed.");
    }
}

/// <summary>
/// The routes shared with the signed-in member: those shared with their club and those shared with everyone on this
/// server, their own included. A member with no club sees the ones shared with everyone. Every route carries its line
/// thinned to at most <see cref="RouteGeometry.MaxPreviewPoints"/> points, which is what the list's cards draw on the
/// map; the full line is the route's own page.
/// </summary>
public sealed class ListRoutes(VelomineDbContext db) : Endpoint<ListRoutesRequest, RouteListResponse>
{
    public override void Configure()
    {
        Get("routes");
        Description(d => d.Produces<RouteListResponse>(200).ProducesProblem(400).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(ListRoutesRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var clubId = await RouteQueries.ClubIdAsync(db, userId, ct);

        var routes = RouteQueries.Shared(db, userId, clubId).AsNoTracking();
        if (req.Surface is not null) routes = routes.Where(r => r.Surface == req.Surface);
        var picked = req.Picked == true;
        if (picked) routes = routes.Where(r => RouteQueries.PickedBy(db, userId).Any(p => p.RouteId == r.Id));
        routes = req.Sort switch
        {
            RouteSorts.Shortest => routes.OrderBy(r => r.DistanceM).ThenBy(r => r.Id),
            RouteSorts.Longest => routes.OrderByDescending(r => r.DistanceM).ThenBy(r => r.Id),
            // The picked ones come the latest pick first, as the Next page and the recorder list them.
            _ when picked => routes.OrderByDescending(r => RouteQueries.PickedBy(db, userId).Where(p => p.RouteId == r.Id).Select(p => p.PickedAt).First()).ThenByDescending(r => r.Id),
            _ => routes.OrderByDescending(r => r.CreatedAt).ThenByDescending(r => r.Id),
        };

        await Send.OkAsync(new RouteListResponse(Preview(await RouteQueries.Summaries(db, routes, userId).ToArrayAsync(ct))), ct);
    }

    /// <summary>Each route with its line thinned to a preview: enough for a card's map, no more.</summary>
    internal static RouteSummaryResponse[] Preview(RouteSummaryRow[] routes) =>
        [.. routes.Select(r => r.ToResponse())];
}

/// <summary>
/// Every route the member added, shared or not, newest first. It is their own data, so it works without a club: a
/// route outlives the share. A route someone else shared is never in this list.
/// </summary>
public sealed class ListMyRoutes(VelomineDbContext db) : EndpointWithoutRequest<RouteListResponse>
{
    public override void Configure()
    {
        Get("routes/mine");
        Description(d => d.Produces<RouteListResponse>(200).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var userId = User.UserId();
        var routes = db.Routes.AsNoTracking().Where(r => r.UserId == userId)
            .OrderByDescending(r => r.CreatedAt).ThenByDescending(r => r.Id);
        await Send.OkAsync(new RouteListResponse(ListRoutes.Preview(await RouteQueries.Summaries(db, routes, userId).ToArrayAsync(ct))), ct);
    }
}
