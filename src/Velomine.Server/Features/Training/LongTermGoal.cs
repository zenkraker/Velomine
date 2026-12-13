using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Features.Training;

/// <summary>The three long-term goals a rider can keep, and the number each one reads (docs/training-models.md, G2).</summary>
public static class LongTermGoalKinds
{
    public const string Fitter = "fitter";
    public const string Faster = "faster";
    public const string Endurance = "endurance";

    public const string FitnessMeasure = "fitness";
    public const string Best20MinPowerMeasure = "best_20min_power";
    public const string LongestRideMeasure = "longest_ride";

    public static readonly string[] All = [Fitter, Faster, Endurance];

    public static string MeasureOf(string kind) => kind switch
    {
        Fitter => FitnessMeasure,
        Faster => Best20MinPowerMeasure,
        Endurance => LongestRideMeasure,
        _ => throw new ArgumentOutOfRangeException(nameof(kind), kind, "Not a long-term goal kind."),
    };

    /// <summary>The largest target worth typing, in the measure's unit (CTL points, watts, metres); stops typing mistakes.</summary>
    public static double MaxTarget(string kind) => kind switch
    {
        Fitter => 500,
        Faster => 2_500,
        _ => 2_000_000,
    };
}

/// <summary>
/// What a rider wants to reach, long term: at most one goal of each kind, so at most three. <see cref="StartValue"/>
/// is the measure when the goal was added (null when it had no data then); the current value, percentage, trend and
/// suggestion are worked out when asked for and never stored. Units are SI: watts, metres, CTL points.
/// </summary>
public sealed class LongTermGoal
{
    public Guid Id { get; set; }

    public Guid UserId { get; set; }

    /// <summary>One of <see cref="LongTermGoalKinds"/>.</summary>
    public string Kind { get; set; } = LongTermGoalKinds.Fitter;

    /// <summary>fitness, best_20min_power or longest_ride: what <see cref="Kind"/> reads.</summary>
    public string Measure { get; set; } = LongTermGoalKinds.FitnessMeasure;

    public double? StartValue { get; set; }

    public double? TargetValue { get; set; }

    public DateTimeOffset CreatedAt { get; set; }
}

public sealed class LongTermGoalConfiguration : IEntityTypeConfiguration<LongTermGoal>
{
    public void Configure(EntityTypeBuilder<LongTermGoal> b)
    {
        b.ToTable("long_term_goals", "training", t =>
        {
            t.HasCheckConstraint("ck_long_term_goals_kind", "kind IN ('fitter', 'faster', 'endurance')");
            t.HasCheckConstraint("ck_long_term_goals_measure", "measure IN ('fitness', 'best_20min_power', 'longest_ride')");
            t.HasCheckConstraint("ck_long_term_goals_kind_measure",
                "(kind = 'fitter' AND measure = 'fitness') OR (kind = 'faster' AND measure = 'best_20min_power') OR (kind = 'endurance' AND measure = 'longest_ride')");
            t.HasCheckConstraint("ck_long_term_goals_start_value", "start_value IS NULL OR start_value >= 0");
            t.HasCheckConstraint("ck_long_term_goals_target_value", "target_value IS NULL OR target_value > 0");
        });
        b.HasKey(g => g.Id);
        b.Property(g => g.Kind).HasMaxLength(16);
        b.Property(g => g.Measure).HasMaxLength(16);
        // One goal per kind, and only three kinds exist: this is also the limit of three goals per rider.
        b.HasIndex(g => new { g.UserId, g.Kind }).IsUnique();
        b.HasOne<User>().WithMany().HasForeignKey(g => g.UserId).OnDelete(DeleteBehavior.Cascade);
    }
}
