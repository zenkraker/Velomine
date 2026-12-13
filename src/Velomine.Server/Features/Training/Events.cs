using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Routes;

namespace Velomine.Server.Features.Training;

/// <summary>
/// An event as the API shows it. <see cref="Date"/> is the rider's local date; distances are metres and times seconds.
/// The distance, climbing and <see cref="LongestClimbM"/> are the attached route's, copied when it was attached, or what the
/// rider typed. <see cref="ExpectedTimeS"/> is the typed time, else an estimate from the rider's usual speed
/// (<see cref="ExpectedTimeSource"/> says which; docs/training-models.md, G3). The preparation fields are set only while
/// <see cref="Prepare"/> is on: the first day, the number of weeks, the current week (null before the start and after the
/// event) and the share done as a whole percentage, worked out as <see cref="ShareDoneSource"/> says (auto or manual).
/// <see cref="SteersPlan"/> is true for the one nearest upcoming prepared event only.
/// </summary>
public sealed record EventResponse(
    Guid Id,
    string Name,
    DateOnly Date,
    string Kind,
    double? DistanceM,
    double? ElevationGainM,
    string? Notes,
    Guid? RideId,
    DateTimeOffset CreatedAt,
    bool Prepare,
    Guid? RouteId,
    double? LongestClimbM,
    double? ExpectedTimeS,
    string? ExpectedTimeSource,
    DateOnly? PreparationStart,
    int? PreparationWeeks,
    int? PreparationWeek,
    int? ShareDonePercent,
    string? ShareDoneSource,
    bool SteersPlan,
    /// <summary>What a Manual rider can aim at for a prepared event: about this many minutes a week (G5); null without an expected time.</summary>
    int? AimWeeklyMinutes = null,
    /// <summary>The same aim's one long ride in minutes, over which a ride counts (G5); null without an expected time.</summary>
    int? AimLongRideMinutes = null);

/// <summary>What the rider types for an event: everything but its id and the ride it turned out to be.</summary>
public class EventRequest
{
    public required string Name { get; set; }

    /// <summary>The local date, <c>yyyy-MM-dd</c>.</summary>
    public DateOnly Date { get; set; }

    /// <summary>race, sportive, tour or other.</summary>
    public string Kind { get; set; } = TrainingEventKinds.Race;

    /// <summary>In metres. Ignored while the event has a route (its own distance is used).</summary>
    public double? DistanceM { get; set; }

    /// <summary>In metres. Ignored while the event has a route.</summary>
    public double? ElevationGainM { get; set; }

    public string? Notes { get; set; }

    /// <summary>
    /// A route the rider can see. Its distance, climbing and longest climb are copied into the event; a route the rider
    /// cannot see answers 404. Absent or null keeps the event's current route; to detach it send <see cref="RemoveRoute"/>.
    /// </summary>
    public Guid? RouteId { get; set; }

    /// <summary>True detaches the event's route and drops its longest climb; the distance and climbing then follow the request. Ignored with a <see cref="RouteId"/>.</summary>
    public bool RemoveRoute { get; set; }

    /// <summary>In seconds. Absent or null keeps the time already typed; 0 clears it, and Velomine estimates it from the rider's usual speed.</summary>
    public double? ExpectedTimeS { get; set; }

    /// <summary>
    /// Switch <i>Prepare for this event</i> on or off: an event that is prepared for is a goal. Absent or null keeps the
    /// current choice (a new event is not prepared). Switching on is refused for an event dated today or earlier.
    /// </summary>
    public bool? Prepare { get; set; }
}

public sealed class EventRequestValidator : Validator<EventRequest>
{
    public EventRequestValidator()
    {
        RuleFor(x => x.Name).NotEmpty().WithMessage("Give the event a name.").Length(1, 100);
        RuleFor(x => x.Kind).Must(k => TrainingEventKinds.All.Contains(k))
            .WithMessage("Choose race, sportive, tour or other.");
        RuleFor(x => x.Date).NotEmpty().WithMessage("Choose the date of the event.");
        RuleFor(x => x.DistanceM).GreaterThanOrEqualTo(0).LessThanOrEqualTo(1_000_000);
        RuleFor(x => x.ElevationGainM).GreaterThanOrEqualTo(0).LessThanOrEqualTo(30_000);
        RuleFor(x => x.Notes).MaximumLength(500);
        RuleFor(x => x.ExpectedTimeS).GreaterThanOrEqualTo(0).LessThanOrEqualTo(7 * 86_400);
    }
}

/// <summary>The rider's events, the next ones first and then the past ones, newest first. At most 100.</summary>
public sealed record ListEventsResponse(EventResponse[] Events);

public sealed class ListEvents(VelomineDbContext db, TimeProvider time) : EndpointWithoutRequest<ListEventsResponse>
{
    private const int MaxShown = 100;

    public override void Configure()
    {
        Get("training/events");
        Description(d => d.Produces<ListEventsResponse>(200).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var userId = User.UserId();
        var clock = await MemberClock.ForAsync(db, userId, time, ct);
        var today = clock.Today;

        // One query with a single limit: the next ones first (soonest first), then the past ones newest first.
        var events = await db.Events.AsNoTracking()
            .Where(e => e.UserId == userId)
            .OrderBy(e => e.Date >= today ? 0 : 1)
            .ThenBy(e => e.Date >= today ? e.Date : DateOnly.MaxValue)
            .ThenByDescending(e => e.Date)
            .ThenBy(e => e.Id)
            .Take(MaxShown)
            .ToListAsync(ct);
        await Send.OkAsync(new ListEventsResponse(await EventResponses.ForAsync(db, userId, clock, time, events, ct)), ct);
    }
}

public sealed class AddEvent(VelomineDbContext db, TimeProvider time, IOptions<TrainingOptions> training) : Endpoint<EventRequest, EventResponse>
{
    public override void Configure()
    {
        Post("training/events");
        Description(d => d.Accepts<EventRequest>("application/json").Produces<EventResponse>(201)
            .ProducesProblem(400).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(EventRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var clock = await MemberClock.ForAsync(db, userId, time, ct);
        var e = new TrainingEvent { Id = Guid.CreateVersion7(), UserId = userId, CreatedAt = time.GetUtcNow() };
        if (await ApplyAsync(db, clock, e, req, ct) is { } refusal)
        {
            await Send.ResultAsync(refusal);
            return;
        }

        db.Events.Add(e);
        // The rider's only ride of that day fills the event by itself; another event of the day leaves the choice
        // to them.
        await EventRideLink.ForEventAsync(db, clock, e, ct);
        await db.SaveChangesAsync(ct);
        var response = await EventResponses.OneAsync(db, userId, clock, time, e, ct);
        await PlanGoal.ReplanIfChangedAsync(db, training, time, userId, ct);
        await Send.ResponseAsync(response, 201, ct);
    }

    /// <summary>
    /// The rider's own fields, as both adding and changing write them; null when it worked, else the refusal to send. A
    /// route that is given and new to the event is copied into it (404 when the rider cannot see it); one already
    /// attached keeps what it copied.
    /// </summary>
    internal static async Task<IResult?> ApplyAsync(
        VelomineDbContext db, MemberClock clock, TrainingEvent e, EventRequest req, CancellationToken ct)
    {
        var prepare = req.Prepare ?? e.Prepare;
        if (prepare && !e.Prepare && req.Date <= clock.Today)
            return TypedResults.Problem("An event that has passed cannot be prepared for.", statusCode: StatusCodes.Status400BadRequest);

        if (req.RouteId is { } routeId)
        {
            if (routeId != e.RouteId)
            {
                var clubId = await RouteQueries.ClubIdAsync(db, e.UserId, ct);
                var route = await RouteQueries.Visible(db, e.UserId, clubId).AsNoTracking()
                    .Where(r => r.Id == routeId)
                    .Select(r => new { r.DistanceM, r.ClimbingM })
                    .FirstOrDefaultAsync(ct);
                if (route is null) return TypedResults.NotFound();
                e.RouteId = routeId;
                e.DistanceM = route.DistanceM;
                e.ElevationGainM = route.ClimbingM;
                e.LongestClimbM = await db.RouteProfiles.AsNoTracking()
                    .Where(p => p.RouteId == routeId).Select(p => p.LongestClimbM).FirstOrDefaultAsync(ct);
            }
        }
        else
        {
            // Detaching drops the longest climb; a route that was deleted already left its numbers, which stay.
            if (req.RemoveRoute)
            {
                if (e.RouteId is not null) e.LongestClimbM = null;
                e.RouteId = null;
            }

            // An attached route keeps its own distance and climbing; the typed ones apply to an event with none.
            if (e.RouteId is null)
            {
                e.DistanceM = req.DistanceM;
                e.ElevationGainM = req.ElevationGainM;
            }
        }

        e.Name = req.Name.Trim();
        e.Date = req.Date;
        e.Kind = req.Kind;
        e.Notes = string.IsNullOrWhiteSpace(req.Notes) ? null : req.Notes.Trim();
        if (req.ExpectedTimeS is { } time) e.ExpectedTimeS = time == 0 ? null : time;
        // Switching on starts the preparation today; saving a prepared event again keeps its day.
        e.PrepareStartedOn = prepare ? e.PrepareStartedOn ?? clock.Today : null;
        e.Prepare = prepare;
        return null;
    }
}
