using FastEndpoints;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Training;

public sealed class GoalSentenceRequest
{
    /// <summary>What the rider wants to reach, in their own words, English or Italian. At most 200 characters.</summary>
    public required string Text { get; set; }
}

public sealed class GoalSentenceValidator : Validator<GoalSentenceRequest>
{
    public GoalSentenceValidator() => RuleFor(x => x.Text).NotEmpty().MaximumLength(200);
}

/// <summary>
/// One goal the sentence named. <see cref="GoalId"/> is set when the rider already has that goal: the chip then offers
/// to change its target from <see cref="CurrentTarget"/> to <see cref="NewTarget"/>. Targets are in watts, metres or CTL
/// points. <see cref="NewTarget"/> is the number in the sentence, else for an existing goal the suggestion of G2; it is
/// null for a new goal when the sentence has no number, and the rider may add it without a target.
/// </summary>
public sealed record GoalChipResponse(string Kind, Guid? GoalId, double? CurrentTarget, double? NewTarget);

/// <summary>
/// What a sentence meant. Chips are in the order fitter, faster, endurance. Conflicts are codes, for now only
/// faster_less_time. CouldNotUse are the wishes the app cannot plan for, in the form they were recognised ("lose some
/// weight"). Full is true when the rider already has three goals, so none can be added.
/// </summary>
public sealed record GoalSentenceResponse(GoalChipResponse[] Chips, string[] Conflicts, string[] CouldNotUse, bool Full);

/// <summary>
/// Reads a typed sentence into long-term goal chips. It is a POST so the sentence is in a body, never in an address; it
/// is not stored or logged. Saving is the rider's confirmation, through the long-term goal endpoints.
/// </summary>
public sealed class ReadGoalSentence(VelomineDbContext db, TimeProvider time) : Endpoint<GoalSentenceRequest, GoalSentenceResponse>
{
    public override void Configure()
    {
        Post("training/long-term-goals/read");
        Description(d => d.Accepts<GoalSentenceRequest>("application/json").Produces<GoalSentenceResponse>(200).ProducesProblem(400).Produces(401)
            .WithDescription("Chips hold the goals the sentence names; a chip with a goalId changes that goal's target. Conflicts is faster_less_time when the sentence holds both sides."), clearDefaults: true);
    }

    public override async Task HandleAsync(GoalSentenceRequest req, CancellationToken ct)
    {
        var userId = User.UserId();
        var sentence = GoalSentenceReader.Read(req.Text);
        var goals = await db.LongTermGoals.Where(g => g.UserId == userId).ToListAsync(ct);

        var named = goals.Where(g => sentence.Kinds.Contains(g.Kind)).ToList();
        var clock = await MemberClock.ForAsync(db, userId, time, ct);
        var readings = (await LongTermGoalReading.ForAsync(db, userId, clock, time, named, ct)).ToDictionary(r => r.Kind);

        var chips = sentence.Kinds.Select(kind =>
        {
            double? written = sentence.Targets.TryGetValue(kind, out var t) ? t : null;
            var goal = named.FirstOrDefault(g => g.Kind == kind);
            return goal is null
                ? new GoalChipResponse(kind, null, null, written)
                : new GoalChipResponse(kind, goal.Id, goal.TargetValue, written ?? readings[kind].SuggestedTarget);
        });

        await Send.OkAsync(new GoalSentenceResponse([.. chips], sentence.Conflicts, sentence.CouldNotUse, goals.Count >= LongTermGoalKinds.All.Length), ct);
    }
}
