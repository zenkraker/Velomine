using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Moderation;

namespace Velomine.Server.Features.Routes;

/// <summary>
/// A route in a list. OwnerName is the display name of the member who added it, shown to whoever may see the route;
/// an email address never is. Audience is only_me, club or everyone, and IsShared is true unless it is only_me.
/// HiddenBy is club or server when an admin hid the route from the people it was shared with; only its owner sees a
/// hidden route, so it is null for everyone else.
/// Picked is true when the signed-in member chose the route with "Ride this" (their own pick, never anyone else's).
/// Latitude and Longitude are the line thinned to a preview, so every card draws it on the map.
/// </summary>
public sealed record RouteSummaryResponse(
    Guid Id,
    string Name,
    string? Description,
    string Surface,
    double DistanceM,
    double? ClimbingM,
    Guid OwnerId,
    string OwnerName,
    DateTimeOffset CreatedAt,
    bool IsMine,
    bool IsShared,
    string Audience,
    string? HiddenBy,
    bool Picked,
    double[] Latitude,
    double[] Longitude);

/// <summary>A route as the database has it, its line whole: the list thins it to <see cref="RouteSummaryResponse"/>.</summary>
public sealed record RouteSummaryRow(
    Guid Id,
    string Name,
    string? Description,
    string Surface,
    double DistanceM,
    double? ClimbingM,
    Guid OwnerId,
    string OwnerName,
    DateTimeOffset CreatedAt,
    bool IsMine,
    bool IsShared,
    string Audience,
    string? HiddenBy,
    bool Picked,
    double[] Latitude,
    double[] Longitude)
{
    public RouteSummaryResponse ToResponse()
    {
        var (latitude, longitude) = RouteGeometry.Preview(Latitude, Longitude);
        return new RouteSummaryResponse(
            Id, Name, Description, Surface, DistanceM, ClimbingM, OwnerId, OwnerName, CreatedAt, IsMine, IsShared, Audience, HiddenBy, Picked,
            latitude, longitude);
    }
}

/// <summary>
/// A route with its line: latitude and longitude of every point, and elevation in metres when the route has it.
/// ClubRideCount is how many rides of the caller's own club were planned on it; 0 for a caller with no club.
/// Audience and IsShared are as in <see cref="RouteSummaryResponse"/>. EstimatedTimeS is an estimate, the same for
/// every rider: the moving time of a reference rider (EstimateRiderKg) at an easy effort (EstimateEffortPercent of
/// FTP, 2.5 W/kg); it is null for a line with no elevation, which has no gradient to ride, and until the route is
/// measured. IsLoop is null until the route is measured. RiderTimeS is the caller's own time and RiderTimeSource what it
/// comes from, rides or ftp, as in <see cref="RouteSearchHit"/>; both are null when the caller has neither, or the line has
/// no elevation.
/// </summary>
public sealed record RouteDetailResponse(
    Guid Id,
    string Name,
    string? Description,
    string Surface,
    double DistanceM,
    double? ClimbingM,
    Guid OwnerId,
    string OwnerName,
    DateTimeOffset CreatedAt,
    bool IsMine,
    bool IsShared,
    string Audience,
    string? HiddenBy,
    double[] Latitude,
    double[] Longitude,
    double[]? Elevation,
    int ClubRideCount,
    double? EstimatedTimeS,
    int EstimateEffortPercent,
    int EstimateRiderKg,
    bool? IsLoop,
    double? RiderTimeS = null,
    string? RiderTimeSource = null);

public sealed record RouteListResponse(RouteSummaryResponse[] Routes);

/// <summary>
/// The line a member is about to share, as it will be stored: positions already thinned and, for a ride, already
/// redacted by the member's privacy rules. Nothing is saved until the member confirms with a create request.
/// </summary>
public sealed record RouteDraftResponse(
    string? Name,
    double[] Latitude,
    double[] Longitude,
    double[]? Elevation,
    double DistanceM,
    double? ClimbingM);

/// <summary>An address, on this server, that downloads one route as GPX. It works for two minutes.</summary>
public sealed record RouteDownloadLinkResponse(string Path, DateTimeOffset ExpiresAt);

public static class RouteQueries
{
    public const string NoClubMessage = "Join a club to share a route with it.";

    /// <summary>The club the member belongs to, or null when they have none.</summary>
    public static Task<Guid?> ClubIdAsync(VelomineDbContext db, Guid userId, CancellationToken ct) =>
        db.ClubMemberships.AsNoTracking()
            .Where(m => m.UserId == userId)
            .Select(m => (Guid?)m.ClubId)
            .FirstOrDefaultAsync(ct);

    /// <summary>
    /// The routes this member may open: their own, those their club's members shared with the club, and those
    /// anyone on this server shared with everyone. The rule is part of the query, never a filter on its result, so a
    /// route the member may not see is not returned, ranked or counted. A member of another club, or of none, matches
    /// their own and the ones shared with everyone. A route an admin hid is the owner's alone, and two riders of whom one
    /// blocked the other see none of each other's.
    /// </summary>
    public static IQueryable<CyclingRoute> Visible(VelomineDbContext db, Guid userId, Guid? clubId) =>
        db.Routes.Where(r =>
            r.UserId == userId
            || (r.HiddenBy == null
                && !RiderBlocks.Of(db, userId).Contains(r.UserId)
                && (r.Audience == RouteAudiences.Everyone
                    || (clubId != null && r.Audience == RouteAudiences.Club && r.ClubId == clubId))));

    /// <summary>
    /// The routes someone shared with this member, or the member shared with others: <see cref="Visible"/> without
    /// the ones kept to their owner, so a member's own private routes stay in their own list.
    /// </summary>
    public static IQueryable<CyclingRoute> Shared(VelomineDbContext db, Guid userId, Guid? clubId) =>
        Visible(db, userId, clubId).Where(r => r.Audience != RouteAudiences.OnlyMe);

    /// <summary>The routes this member chose with "Ride this", one row each, with when: the one place that is read from.</summary>
    public static IQueryable<RoutePick> PickedBy(VelomineDbContext db, Guid userId) =>
        db.RoutePicks.AsNoTracking().Where(p => p.UserId == userId);

    public static IQueryable<RouteSummaryRow> Summaries(VelomineDbContext db, IQueryable<CyclingRoute> routes, Guid viewerId) =>
        routes.Select(r => new RouteSummaryRow(
            r.Id,
            r.Name,
            r.Description,
            r.Surface,
            r.DistanceM,
            r.ClimbingM,
            r.UserId,
            r.Owner.DisplayName,
            r.CreatedAt,
            r.UserId == viewerId,
            r.Audience != RouteAudiences.OnlyMe,
            r.Audience,
            r.HiddenBy,
            PickedBy(db, viewerId).Any(p => p.RouteId == r.Id),
            r.Line!.Latitude,
            r.Line.Longitude));

    public static RouteDetailResponse Detail(CyclingRoute route, Guid viewerId, int clubRideCount = 0, RouteProfile? profile = null) => new(
        route.Id,
        route.Name,
        route.Description,
        route.Surface,
        route.DistanceM,
        route.ClimbingM,
        route.UserId,
        route.Owner.DisplayName,
        route.CreatedAt,
        route.UserId == viewerId,
        route.Audience != RouteAudiences.OnlyMe,
        route.Audience,
        route.HiddenBy,
        route.Line!.Latitude,
        route.Line.Longitude,
        route.Line.Elevation is { } elevation ? [.. elevation.Select(e => (double)e)] : null,
        clubRideCount,
        profile?.EstimatedTimeS,
        RouteProfiler.EffortPercent,
        (int)RouteProfiler.ReferenceRiderKg,
        profile?.IsLoop);

    /// <summary>
    /// A draft of <paramref name="points"/>. A ride is measured at full resolution; a file is measured as it will be
    /// stored, because the member sends that line back and the server measures what it receives.
    /// </summary>
    public static RouteDraftResponse Draft(string? name, IReadOnlyList<RoutePoint> points, bool measureStored = false)
    {
        var simplified = RouteGeometry.Simplify(points);
        var (distance, climbing) = RouteGeometry.Measure(measureStored ? simplified : points);
        return DraftOf(name, simplified, distance, climbing);
    }

    public static RouteDraftResponse DraftOf(string? name, IReadOnlyList<RoutePoint> stored, double distanceM, double? climbingM) => new(
        name is { Length: > 120 } ? name[..120] : name,
        [.. stored.Select(p => p.Latitude)],
        [.. stored.Select(p => p.Longitude)],
        RouteGeometry.FilledElevation(stored) is { } elevation ? [.. elevation.Select(e => (double)e)] : null,
        distanceM,
        climbingM);
}
