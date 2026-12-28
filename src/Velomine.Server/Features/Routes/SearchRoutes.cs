using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Routes;

public sealed class SearchRoutesRequest
{
    /// <summary>The visible part of the map. A route is found when its start lies inside it.</summary>
    [QueryParam]
    public double MinLatitude { get; set; }

    [QueryParam]
    public double MaxLatitude { get; set; }

    [QueryParam]
    public double MinLongitude { get; set; }

    [QueryParam]
    public double MaxLongitude { get; set; }

    /// <summary>Only routes at least this long, in metres.</summary>
    [QueryParam]
    public double? MinDistanceM { get; set; }

    /// <summary>Only routes at most this long, in metres.</summary>
    [QueryParam]
    public double? MaxDistanceM { get; set; }

    /// <summary>Only routes the caller would ride in at most this many seconds, by the caller's own estimate. A line with no elevation has no estimate and is left out.</summary>
    [QueryParam]
    public double? MaxTimeS { get; set; }

    /// <summary>road, gravel, mountain or mixed.</summary>
    [QueryParam]
    public string? Surface { get; set; }

    /// <summary>
    /// Wishes from the sentence box, comma separated: easy, hard, steep, flat, rolling, short, long, loop, road, gravel.
    /// Their limits filter and their targets rank. Easy with hard, or flat with steep, is refused: the rider picks one.
    /// </summary>
    [QueryParam]
    public string? Intents { get; set; }

    /// <summary>Only routes the caller can ride at their easy effort: at 65 % of their FTP no step falls under 6 km/h. A line with no elevation is neither easy nor hard, so it is left out.</summary>
    [QueryParam]
    public bool? Easy { get; set; }
}

public sealed class SearchRoutesValidator : Validator<SearchRoutesRequest>
{
    public SearchRoutesValidator()
    {
        RuleFor(x => x.MinLatitude).InclusiveBetween(-90, 90);
        RuleFor(x => x.MaxLatitude).InclusiveBetween(-90, 90).GreaterThanOrEqualTo(x => x.MinLatitude);
        RuleFor(x => x.MinLongitude).InclusiveBetween(-180, 180);
        RuleFor(x => x.MaxLongitude).InclusiveBetween(-180, 180).GreaterThanOrEqualTo(x => x.MinLongitude);
        RuleFor(x => x.MinDistanceM).GreaterThanOrEqualTo(0).When(x => x.MinDistanceM is not null);
        RuleFor(x => x.MaxDistanceM).GreaterThanOrEqualTo(0).When(x => x.MaxDistanceM is not null);
        RuleFor(x => x.MaxTimeS).GreaterThan(0).When(x => x.MaxTimeS is not null);
        RuleFor(x => x.Surface).Must(s => RouteSurfaces.All.Contains(s!)).When(x => x.Surface is not null)
            .WithMessage("Choose road, gravel, mountain or mixed.");
        RuleFor(x => x.Intents).Must(i => SearchRoutes.ParseIntents(i) is { } wishes && wishes.All(RouteIntents.All.Contains))
            .When(x => !string.IsNullOrEmpty(x.Intents))
            .WithMessage("Unknown wish. Choose among " + string.Join(", ", RouteIntents.All) + ".");
        RuleFor(x => x.Intents).Must(i => !RouteIntents.ConflictsIn(SearchRoutes.ParseIntents(i)!).Any())
            .When(x => !string.IsNullOrEmpty(x.Intents) && SearchRoutes.ParseIntents(x.Intents) is { } wishes && wishes.All(RouteIntents.All.Contains))
            .WithMessage("Easy and hard, or flat and steep, pull in different directions: choose one.");
    }
}

/// <summary>
/// One route found on the map. StartLatitude and StartLongitude are the first point of the stored line, which is the
/// owner's line after their privacy zones and trimming. EstimatedTimeS is the caller's own estimate, worked out for this
/// search and never stored. EstimateSource says from what: rides (how fast they rode their last ones), ftp (their FTP and
/// weight at an easy effort) or reference, the reference rider's time, because there is neither; IsReferenceEstimate is
/// true for the last. EffortWatts is 65 % of the FTP, the power the ftp and reference times assume. IsEasy is null for a line with no elevation.
/// </summary>
public sealed record RouteSearchHit(
    Guid Id,
    string Name,
    string Surface,
    double DistanceM,
    double? ClimbingM,
    string OwnerName,
    bool IsMine,
    string Audience,
    double StartLatitude,
    double StartLongitude,
    double[] Latitude,
    double[] Longitude,
    double? EstimatedTimeS,
    int EffortWatts,
    bool IsReferenceEstimate,
    bool? IsEasy,
    string? EstimateSource = null);

/// <summary>At most <see cref="SearchRoutes.MaxResults"/> routes, best fit first. HasMore says more matched than are shown.</summary>
public sealed record RouteSearchResponse(RouteSearchHit[] Routes, bool HasMore);

/// <summary>
/// The routes the caller may see (their own, their club's, everyone's) whose start is in the visible part of the map.
/// The visibility rule is the one every route query uses and is part of this query, so a route the caller may not see is
/// never returned, ranked or counted. The best fit is the one that starts nearest the middle of the view. The search
/// is rate limited, and its parameters are in the query string, which is never logged.
/// </summary>
public sealed class SearchRoutes(VelomineDbContext db, TimeProvider time) : Endpoint<SearchRoutesRequest, RouteSearchResponse>
{
    public const int MaxResults = 50;

    /// <summary>The wishes in a request, in order and without repeats; null when the text is not a list of words.</summary>
    public static string[]? ParseIntents(string? text) =>
        text?.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries).Distinct().ToArray();

    /// <summary>
    /// A search by time is answered from this many candidates at most, nearest the middle first, because the caller's time
    /// is worked out per route and never stored. shortcut: a very busy view may miss a route past the cap; zoom in.
    /// </summary>
    private const int TimeCandidates = 300;

    public override void Configure()
    {
        Get("routes/search");
        Options(b => b.RequireRateLimiting("route-search"));
        Description(d => d.Produces<RouteSearchResponse>(200).ProducesProblem(400).Produces(401).ProducesProblem(429), clearDefaults: true);
    }

    public override async Task HandleAsync(SearchRoutesRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var clubId = await RouteQueries.ClubIdAsync(db, userId, ct);
        var me = await db.Users.AsNoTracking().Where(u => u.Id == userId).Select(u => new { u.FtpW, u.WeightKg }).FirstAsync(ct);
        var effort = RouteProfiler.EffortOf(me.FtpW, me.WeightKg);
        var pace = await RiderPace.LoadAsync(db, userId, time, ct);
        var source = pace is not null ? RouteTimeSources.Rides : effort.Reference ? RouteTimeSources.Reference : RouteTimeSources.Ftp;

        var wishes = ParseIntents(req.Intents) ?? [];
        var found = from r in RouteQueries.Visible(db, userId, clubId).AsNoTracking()
                    join p in db.RouteProfiles on r.Id equals p.RouteId
                    where r.Line!.Latitude[0] >= req.MinLatitude && r.Line.Latitude[0] <= req.MaxLatitude
                        && r.Line.Longitude[0] >= req.MinLongitude && r.Line.Longitude[0] <= req.MaxLongitude
                    select new RouteAndProfile { Route = r, Profile = p };
        foreach (var wish in wishes) found = RouteIntents.Limit(found, wish);
        var targets = RouteIntents.Targets(wishes);
        if (req.Surface is not null) found = found.Where(x => x.Route.Surface == req.Surface);
        if (req.MinDistanceM is { } min) found = found.Where(x => x.Route.DistanceM >= min);
        if (req.MaxDistanceM is { } max) found = found.Where(x => x.Route.DistanceM <= max);
        if (req.Easy == true)
        {
            var limit = RouteProfiler.EasyGradeLimitPct(effort);
            found = found.Where(x => x.Profile.HasElevation && x.Profile.SteepestGradePct <= limit);
        }

        var centreLatitude = (req.MinLatitude + req.MaxLatitude) / 2;
        var centreLongitude = (req.MinLongitude + req.MaxLongitude) / 2;
        var longitudeScale = Math.Cos(centreLatitude * Math.PI / 180);
        var ranked = found
            .OrderBy(x => (x.Route.Line!.Latitude[0] - centreLatitude) * (x.Route.Line.Latitude[0] - centreLatitude)
                + (x.Route.Line.Longitude[0] - centreLongitude) * longitudeScale * (x.Route.Line.Longitude[0] - centreLongitude) * longitudeScale)
            .ThenBy(x => x.Route.Id);

        var limitRows = req.MaxTimeS is null && targets.Count == 0 ? MaxResults + 1 : TimeCandidates;
        var rows = await ranked
            .Select(x => new
            {
                x.Route.Id,
                x.Route.Name,
                x.Route.Surface,
                x.Route.DistanceM,
                x.Route.ClimbingM,
                Owner = x.Route.Owner.DisplayName,
                x.Route.UserId,
                x.Route.Audience,
                x.Route.Line!.Latitude,
                x.Route.Line.Longitude,
                x.Route.Line.Elevation,
                x.Profile.SteepestGradePct,
                x.Profile.EstimatedTimeS,
                x.Profile.HasElevation,
            })
            .Take(limitRows)
            .ToListAsync(ct);

        // The wishes' targets rank the candidates the query already limited and made visible: this only puts them in order,
        // by their distance to the target on the dimensions the wishes aim at, in the profile vector. No vector ranks last.
        if (targets.Count > 0 && rows.Count > 1)
        {
            var ids = rows.Select(r => r.Id).ToArray();
            var dimensions = targets.Keys.Select(d => d + 1).ToArray();
            var values = targets.Values.Select(v => (float)v).ToArray();
            // EXPERIMENTAL: "hard" also aims at kilometres under 6 km/h, the share of the distance over 8 % (vector 7 and 8,
            // the last two bands) times the distance back out of its log scaling (vector 9), up to the cap.
            var hardRanking = RouteIntents.ExperimentalHardRanking && wishes.Contains(RouteIntents.Hard);
            var slowKmCap = RouteIntents.HardSlowKmCap;
            var order = await db.Database.SqlQuery<Guid>($@"
                SELECT p.route_id AS ""Value"" FROM routes.route_profiles p
                WHERE p.route_id = ANY({ids})
                ORDER BY p.profile_vector IS NULL,
                    (SELECT COALESCE(SUM(POWER(u.v - t.v, 2)), 0)
                     FROM unnest(p.profile_vector::real[]) WITH ORDINALITY AS u(v, i)
                     JOIN unnest({dimensions}::int[], {values}::real[]) AS t(i, v) ON t.i = u.i)
                    + CASE WHEN {hardRanking} THEN POWER(1 - LEAST(
                        ((p.profile_vector::real[])[7] + (p.profile_vector::real[])[8])
                        * (EXP((p.profile_vector::real[])[9] * LN(201.0)) - 1), {slowKmCap}) / {slowKmCap}, 2) ELSE 0 END,
                    p.route_id").ToListAsync(ct);
            var rank = order.Select((id, i) => (id, i)).ToDictionary(x => x.id, x => x.i);
            rows = [.. rows.OrderBy(r => rank.GetValueOrDefault(r.Id, int.MaxValue))];
        }

        var easyLimit = RouteProfiler.EasyGradeLimitPct(effort);
        var hits = new List<RouteSearchHit>();
        foreach (var row in rows)
        {
            // The caller's own time, from their rides, else from their FTP and the stored line; the reference rider's, already
            // measured, when they have neither.
            var timeS = pace is { } own ? RiderPace.TimeFor(row.DistanceM, row.HasElevation ? row.ClimbingM : null, own)
                : effort.Reference ? row.EstimatedTimeS
                : RouteProfiler.TimeFor(RouteGeometry.PointsOf(new RouteLine { Latitude = row.Latitude, Longitude = row.Longitude, Elevation = row.Elevation }), effort);
            if (req.MaxTimeS is { } maxTime && (timeS is null || timeS > maxTime)) continue;
            var (previewLatitude, previewLongitude) = RouteGeometry.Preview(row.Latitude, row.Longitude);
            hits.Add(new RouteSearchHit(
                row.Id, row.Name, row.Surface, row.DistanceM, row.ClimbingM, row.Owner, row.UserId == userId, row.Audience,
                row.Latitude[0], row.Longitude[0], previewLatitude, previewLongitude,
                timeS, (int)Math.Round(effort.PowerW), source == RouteTimeSources.Reference,
                row.HasElevation ? row.SteepestGradePct <= easyLimit : null, source));
        }

        await Send.OkAsync(new RouteSearchResponse([.. hits.Take(MaxResults)], hits.Count > MaxResults), ct);
    }
}
