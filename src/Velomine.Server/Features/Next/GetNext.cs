using FastEndpoints;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Clubs;
using Velomine.Server.Features.Routes;
using Velomine.Server.Features.Training;

namespace Velomine.Server.Features.Next;

/// <summary>Today's training session, when auto training is on and it is planned for today.</summary>
public sealed record NextTrainingItem(Guid SessionId, string EnglishName, string ItalianName, int Minutes);

/// <summary>A club activity the caller signed up for, on the day it starts. The club sees none of this.</summary>
public sealed record NextClubActivityItem(
    Guid Id,
    string Title,
    DateTimeOffset StartsAt,
    string MeetingName,
    string Pace,
    Guid? RouteId,
    string? RouteName);

/// <summary>A route the caller chose with "Ride this", while they may still see it.</summary>
public sealed record NextRouteItem(Guid Id, string Name, string Surface, double DistanceM, double? ClimbingM);

/// <summary>An event of the rider's dated today, with its route while the rider may still see it (else null).</summary>
public sealed record NextEventItem(Guid Id, string Name, string Kind, NextRouteItem? Route);

/// <summary>
/// What the rider can start today: their planned training session, the club activities they joined on their day, and
/// the routes they chose, and the events dated today with their route. <see cref="Day"/> is today on the member's own clock.
/// </summary>
public sealed record NextResponse(
    DateOnly Day,
    NextTrainingItem? Training,
    NextClubActivityItem[] ClubActivities,
    NextRouteItem[] Routes,
    NextEventItem[] Events);

/// <summary>
/// The Next page. Owner only: every part is the caller's own, and the caller's club is read only through their own
/// sign-ups, never through the club's role or membership list.
/// </summary>
public sealed class GetNext(VelomineDbContext db, TimeProvider time) : EndpointWithoutRequest<NextResponse>
{
    public override void Configure()
    {
        Get("next");
        Description(d => d.Produces<NextResponse>(200).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var userId = User.UserId();
        var user = await db.Users.AsNoTracking().FirstAsync(u => u.Id == userId, ct);
        var clock = MemberClock.For(user.TimeZone, user.FirstDayOfWeek, time);
        var clubId = await RouteQueries.ClubIdAsync(db, userId, ct);

        NextTrainingItem? training = null;
        var plan = await db.TrainingPlans.AsNoTracking().FirstOrDefaultAsync(p => p.UserId == userId, ct);
        if (plan is { IsOn: true })
        {
            var session = await db.TrainingSessions.AsNoTracking()
                .FirstOrDefaultAsync(s => s.UserId == userId && s.LocalDate == clock.Today && s.State == TrainingSessionStates.Planned, ct);
            if (session is not null)
            {
                var recipe = Recipes.ByCode(session.Recipe);
                training = new NextTrainingItem(session.Id, recipe.EnglishName, recipe.ItalianName, session.Minutes);
            }
        }

        // A club's rides are read only through the caller's own sign-ups in their current club.
        var now = time.GetUtcNow();
        List<PlannedRide> signUps = [];
        if (clubId is { } club)
        {
            signUps = await db.RideSignUps.AsNoTracking()
                .Where(s => s.UserId == userId
                    && s.PlannedRide.ClubId == club
                    && s.PlannedRide.CancelledAt == null
                    && s.PlannedRide.StartsAt >= now.AddDays(-2) && s.PlannedRide.StartsAt <= now.AddDays(2))
                .Select(s => s.PlannedRide)
                .OrderBy(r => r.StartsAt).ThenBy(r => r.Id)
                .ToListAsync(ct);
        }
        // The day is the one at the meeting point, which is how the planner wrote it.
        var clubRides = signUps
            .Where(r => DateOnly.FromDateTime(r.StartsAt.ToOffset(TimeSpan.FromMinutes(r.UtcOffsetMinutes)).DateTime) == clock.Today)
            .ToList();

        var visible = RouteQueries.Visible(db, userId, clubId);
        var routeIds = clubRides.Where(r => r.RouteId is not null).Select(r => r.RouteId!.Value).ToList();
        var routeNames = await visible.Where(r => routeIds.Contains(r.Id)).ToDictionaryAsync(r => r.Id, r => r.Name, ct);
        var activities = clubRides.Select(r => new NextClubActivityItem(
            r.Id,
            r.Title,
            r.StartsAt,
            r.MeetingName,
            r.Pace,
            r.RouteId is { } routeId && routeNames.ContainsKey(routeId) ? routeId : null,
            r.RouteId is { } id && routeNames.TryGetValue(id, out var name) ? name : null)).ToArray();

        var picks = await db.RoutePicks.AsNoTracking()
            .Where(p => p.UserId == userId)
            .OrderByDescending(p => p.PickedAt)
            .Join(visible, p => p.RouteId, r => r.Id, (p, r) => new { r.Id, r.Name, r.Surface, r.DistanceM, r.ClimbingM })
            .ToListAsync(ct);

        // An event's route shows on its own day only; one the rider may no longer see leaves the event without it.
        var events = await db.Events.AsNoTracking()
            .Where(e => e.UserId == userId && e.Date == clock.Today)
            .OrderBy(e => e.Name).ThenBy(e => e.Id)
            .Select(e => new
            {
                e.Id,
                e.Name,
                e.Kind,
                Route = visible.Where(r => r.Id == e.RouteId).Select(r => new { r.Id, r.Name, r.Surface, r.DistanceM, r.ClimbingM }).FirstOrDefault(),
            })
            .ToListAsync(ct);

        await Send.OkAsync(new NextResponse(
            clock.Today,
            training,
            activities,
            [.. picks.Select(p => new NextRouteItem(p.Id, p.Name, p.Surface, p.DistanceM, p.ClimbingM))],
            [.. events.Select(e => new NextEventItem(e.Id, e.Name, e.Kind,
                e.Route is { } r ? new NextRouteItem(r.Id, r.Name, r.Surface, r.DistanceM, r.ClimbingM) : null))]), ct);
    }
}
