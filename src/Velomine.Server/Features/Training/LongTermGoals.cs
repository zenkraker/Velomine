using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Npgsql;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Clubs;

namespace Velomine.Server.Features.Training;

public sealed record ListLongTermGoalsResponse(LongTermGoalResponse[] Goals);

public sealed class AddLongTermGoalRequest
{
    /// <summary>fitter, faster or endurance. One goal of each kind at most.</summary>
    public required string Kind { get; set; }

    /// <summary>What to reach, in the measure's unit: CTL points, watts or metres. Leave empty to set it later.</summary>
    public double? Target { get; set; }
}

/// <summary>Changing a goal's target. To read something else, remove the goal and add another.</summary>
public sealed class ChangeLongTermGoalRequest
{
    /// <summary>From the address.</summary>
    public Guid Id { get; set; }

    /// <summary>What to reach, in the measure's unit; null takes the target away.</summary>
    public double? Target { get; set; }
}

public sealed class LongTermGoalIdRequest
{
    public Guid Id { get; set; }
}

public sealed class AddLongTermGoalValidator : Validator<AddLongTermGoalRequest>
{
    public AddLongTermGoalValidator()
    {
        RuleFor(x => x.Kind).Must(k => LongTermGoalKinds.All.Contains(k)).WithMessage("Choose fitter, faster or endurance.");
        RuleFor(x => x.Target).GreaterThan(0).When(x => x.Target.HasValue);
        RuleFor(x => x.Target)
            .Must((x, t) => t is null || !LongTermGoalKinds.All.Contains(x.Kind) || t <= LongTermGoalKinds.MaxTarget(x.Kind))
            .WithMessage("That target is too high.");
    }
}

public sealed class ChangeLongTermGoalValidator : Validator<ChangeLongTermGoalRequest>
{
    public ChangeLongTermGoalValidator() =>
        RuleFor(x => x.Target).GreaterThan(0).When(x => x.Target.HasValue);
}

/// <summary>The rider's long-term goals with how far each has got, in the order fitter, faster, endurance.</summary>
public sealed class ListLongTermGoals(VelomineDbContext db, TimeProvider time) : EndpointWithoutRequest<ListLongTermGoalsResponse>
{
    public override void Configure()
    {
        Get("training/long-term-goals");
        Description(d => d.Produces<ListLongTermGoalsResponse>(200).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var userId = User.UserId();
        var goals = await db.LongTermGoals.Where(g => g.UserId == userId).ToListAsync(ct);
        var clock = await MemberClock.ForAsync(db, userId, time, ct);
        await Send.OkAsync(new ListLongTermGoalsResponse(await LongTermGoalReading.ForAsync(db, userId, clock, time, goals, ct)), ct);
    }
}

public sealed class AddLongTermGoal(VelomineDbContext db, TimeProvider time, IOptions<TrainingOptions> training) : Endpoint<AddLongTermGoalRequest, LongTermGoalResponse>
{
    private const string KindTaken = "goal_kind_taken";

    public override void Configure()
    {
        Post("training/long-term-goals");
        Description(d => d.Accepts<AddLongTermGoalRequest>("application/json").Produces<LongTermGoalResponse>(201)
            .ProducesProblem(400).Produces(401).ProducesProblem(409)
            .WithDescription("A 409 carries the code goal_kind_taken in its problem details: the rider already has a goal of that kind, and at most three exist."), clearDefaults: true);
    }

    public override async Task HandleAsync(AddLongTermGoalRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        // Three kinds and one goal of each: a fourth goal is always a second of its kind, so one check covers both limits.
        if (await db.LongTermGoals.AnyAsync(g => g.UserId == userId && g.Kind == req.Kind, ct))
        {
            await RefuseAsync(ct);
            return;
        }

        var clock = await MemberClock.ForAsync(db, userId, time, ct);
        var measure = LongTermGoalKinds.MeasureOf(req.Kind);
        var goal = new LongTermGoal
        {
            Id = Guid.CreateVersion7(),
            UserId = userId,
            Kind = req.Kind,
            Measure = measure,
            StartValue = await LongTermGoalReading.ValueAsync(db, userId, clock, time, measure, clock.Today, ct),
            TargetValue = req.Target,
            CreatedAt = time.GetUtcNow(),
        };

        db.LongTermGoals.Add(goal);
        try
        {
            await db.SaveChangesAsync(ct);
        }
        catch (DbUpdateException ex) when (ex.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
        {
            // Two requests passed the check together; the unique index is the real guard.
            await RefuseAsync(ct);
            return;
        }

        var response = (await LongTermGoalReading.ForAsync(db, userId, clock, time, [goal], ct))[0];
        await PlanGoal.ReplanIfChangedAsync(db, training, time, userId, ct);
        await Send.ResponseAsync(response, 201, ct);
    }

    private async Task RefuseAsync(CancellationToken ct)
    {
        await Send.ResultAsync(ClubAdmission.Conflict(
            "You already have a goal of that kind. A rider keeps at most three, one of each kind.", KindTaken));
    }
}

public sealed class ChangeLongTermGoal(VelomineDbContext db, TimeProvider time, IOptions<TrainingOptions> training) : Endpoint<ChangeLongTermGoalRequest, LongTermGoalResponse>
{
    public override void Configure()
    {
        Put("training/long-term-goals/{id}");
        Description(d => d.Accepts<ChangeLongTermGoalRequest>("application/json").Produces<LongTermGoalResponse>(200)
            .ProducesProblem(400).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(ChangeLongTermGoalRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var goal = await db.LongTermGoals.FirstOrDefaultAsync(g => g.Id == req.Id && g.UserId == userId, ct);
        if (goal is null)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        if (req.Target > LongTermGoalKinds.MaxTarget(goal.Kind))
        {
            AddError(r => r.Target!, "That target is too high.");
            await Send.ErrorsAsync(400, ct);
            return;
        }

        goal.TargetValue = req.Target;
        await db.SaveChangesAsync(ct);

        var clock = await MemberClock.ForAsync(db, userId, time, ct);
        var response = (await LongTermGoalReading.ForAsync(db, userId, clock, time, [goal], ct))[0];
        await PlanGoal.ReplanIfChangedAsync(db, training, time, userId, ct);
        await Send.OkAsync(response, ct);
    }
}

public sealed class RemoveLongTermGoal(VelomineDbContext db, TimeProvider time, IOptions<TrainingOptions> training) : Endpoint<LongTermGoalIdRequest>
{
    public override void Configure()
    {
        Delete("training/long-term-goals/{id}");
        Description(d => d.Produces(204).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(LongTermGoalIdRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var removed = await db.LongTermGoals.Where(g => g.Id == req.Id && g.UserId == userId).ExecuteDeleteAsync(ct);
        if (removed == 0)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        await PlanGoal.ReplanIfChangedAsync(db, training, time, userId, ct);
        await Send.NoContentAsync(ct);
    }
}
