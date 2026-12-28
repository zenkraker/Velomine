using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Rides.Ingestion;
using Velomine.Server.Features.Training;

namespace Velomine.Server.Tests.Training;

/// <summary>
/// A rider's long-term goals (docs/training-models.md, G2): what each reads, the percentage, the suggestion and the
/// trend against hand-worked values, and the limit of one goal per kind.
/// </summary>
public sealed class LongTermGoalTests(PostgresFixture postgres)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private static readonly DateTimeOffset Now = new(2026, 12, 12, 12, 0, 0, TimeSpan.Zero);

    private Task<TestApi> StartAsync() => TestApi.StartAsync(postgres, b =>
    {
        b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false");
        b.ConfigureTestServices(s => s.AddSingleton<TimeProvider>(new FixedTime(Now)));
    });

    /// <summary>A ready ride the given days ago, as an upload would leave it: its distance, its TSS and its best 20 minutes.</summary>
    private static async Task AddRideAsync(TestApi api, Guid userId, int daysAgo, double km, int? best20MinW = null, double? tss = null)
    {
        var rideId = Guid.NewGuid();
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        db.Rides.Add(new Ride
        {
            Id = rideId,
            UserId = userId,
            Status = RideStatus.Ready,
            StartTime = Now.AddDays(-daysAgo),
            DistanceM = km * 1000,
            Tss = tss,
        });
        if (best20MinW is { } watts) db.RidePowerBests.Add(new RidePowerBest { RideId = rideId, DurationS = 1200, Watts = watts });
        await db.SaveChangesAsync(Ct);
    }

    private static Task<HttpResponseMessage> AddAsync(HttpClient client, string kind, double? target = null) =>
        client.PostAsJsonAsync("/api/v1/training/long-term-goals", new { Kind = kind, Target = target }, Ct);

    private static async Task<LongTermGoalResponse[]> ListAsync(HttpClient client) =>
        (await client.GetFromJsonAsync<ListLongTermGoalsResponse>("/api/v1/training/long-term-goals", Ct))!.Goals;

    [Fact]
    public async Task LongTermGoals_ShouldReadFiftyThreeAndThirtyEightPercent_WhenTheRiderHasGoneFromTheStartToWhereTheyAre()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        // Where the rider starts: best 20 min 262 W and a longest ride of 80 km.
        await AddRideAsync(api, member.Id, 30, 80, 262);
        var faster = await (await AddAsync(member.Client, "faster", 300)).Content.ReadFromJsonAsync<LongTermGoalResponse>(Ct);
        var endurance = await (await AddAsync(member.Client, "endurance", 120_000)).Content.ReadFromJsonAsync<LongTermGoalResponse>(Ct);
        Assert.Equal(262, faster!.StartValue);
        Assert.Equal(80_000, endurance!.StartValue);
        Assert.Equal(0, faster.Percent);

        // Then a ride of 95 km with 282 W for 20 minutes.
        await AddRideAsync(api, member.Id, 5, 95, 282);
        var goals = await ListAsync(member.Client);

        // Faster: (282 - 262) / (300 - 262) = 20 / 38 = 52.6, shown as 53. Endurance: (95 - 80) / (120 - 80) = 37.5, shown as 38.
        Assert.Equal(["faster", "endurance"], goals.Select(g => g.Kind));
        Assert.Equal(["best_20min_power", "longest_ride"], goals.Select(g => g.Measure));
        Assert.Equal(282, goals[0].CurrentValue);
        Assert.Equal(53, goals[0].Percent);
        Assert.Equal(95_000, goals[1].CurrentValue);
        Assert.Equal(38, goals[1].Percent);
        // A goal with a target has no trend.
        Assert.Null(goals[0].Trend90Days);
    }

    [Fact]
    public async Task LongTermGoals_ShouldSuggestTargetsFromTheHistory_WhenTheGoalsHaveNoTarget()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        // Best 20 min 262 W and a longest ride of 95 km in the last 90 days; 250 W and 60 km in the 90 before.
        await AddRideAsync(api, member.Id, 20, 95, 262);
        await AddRideAsync(api, member.Id, 100, 60, 250);
        await AddAsync(member.Client, "faster");
        await AddAsync(member.Client, "endurance");

        var goals = await ListAsync(member.Client);

        // 262 x 1.07 = 280.34, to the nearest 5 W: 280. 95 km x 1.25 = 118.75 km, to the nearest 5 km: 120.
        Assert.Equal(280, goals[0].SuggestedTarget);
        Assert.Equal(120_000, goals[1].SuggestedTarget);
        // The 90 days before today ended with 250 W and 60 km: up 12 W and 35 km.
        Assert.Equal(12, goals[0].Trend90Days);
        Assert.Equal(35_000, goals[1].Trend90Days);
        Assert.All(goals, g => Assert.Null(g.Percent));
    }

    [Fact]
    public async Task LongTermGoals_ShouldReadFitnessAndSuggestTenMore_WhenTheRiderHasRidden()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        // Fitness of a ride with a load of 100 ten days ago: 100 x (1 - e^(-1/42)) x e^(-10/42) = 1.854. The one of 200 a
        // hundred days ago still adds 200 x (1 - e^(-1/42)) x e^(-100/42) = 0.435: 2.289 in all, shown as 2.3.
        // Ninety days ago that ride alone was 200 x (1 - e^(-1/42)) x e^(-10/42) = 3.709, shown as 3.7.
        await AddRideAsync(api, member.Id, 10, 40, tss: 100);
        await AddRideAsync(api, member.Id, 100, 40, tss: 200);
        await AddAsync(member.Client, "fitter");

        var fitter = Assert.Single(await ListAsync(member.Client));

        Assert.Equal("fitness", fitter.Measure);
        Assert.Equal(2.3, fitter.CurrentValue);
        // 2.3 + 10 = 12.3, rounded: 12. The trend is 2.3 - 3.7.
        Assert.Equal(12, fitter.SuggestedTarget);
        Assert.Equal(-1.4, fitter.Trend90Days!.Value, 1);
    }

    [Fact]
    public async Task LongTermGoals_ShouldHaveNoCurrentValueOrPercent_WhenTheRiderHasNoPowerMeter()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        // Rides without power, and fast ones: average speed must never stand in for power.
        await AddRideAsync(api, member.Id, 3, 60);
        var added = await (await AddAsync(member.Client, "faster", 300)).Content.ReadFromJsonAsync<LongTermGoalResponse>(Ct);

        var faster = Assert.Single(await ListAsync(member.Client));

        Assert.Null(added!.StartValue);
        Assert.Null(faster.CurrentValue);
        Assert.Null(faster.Percent);
        Assert.Null(faster.SuggestedTarget);
    }

    [Fact]
    public async Task LongTermGoals_ShouldStartAtTheFirstValue_WhenTheGoalWasAddedWithoutData()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        await AddRideAsync(api, member.Id, 10, 40);
        await AddAsync(member.Client, "faster", 300);
        Assert.Null(Assert.Single(await ListAsync(member.Client)).StartValue);

        // The first ride with power: its best 20 min, 262 W, becomes the start, so the percentage is 0 / 38 = 0.
        await AddRideAsync(api, member.Id, 3, 40, 262);
        var faster = Assert.Single(await ListAsync(member.Client));

        Assert.Equal(262, faster.StartValue);
        Assert.Equal(0, faster.Percent);
        // It is stored: a better ride later does not move it.
        await AddRideAsync(api, member.Id, 1, 40, 282);
        var later = Assert.Single(await ListAsync(member.Client));
        Assert.Equal(262, later.StartValue);
        Assert.Equal(53, later.Percent);
    }

    private static async Task<GoalSentenceResponse> ReadAsync(HttpClient client, string text)
    {
        var response = await client.PostAsJsonAsync("/api/v1/training/long-term-goals/read", new { Text = text }, Ct);
        response.EnsureSuccessStatusCode();
        return (await response.Content.ReadFromJsonAsync<GoalSentenceResponse>(Ct))!;
    }

    [Fact]
    public async Task ReadGoalSentence_ShouldOfferToChangeTheTarget_WhenTheRiderAlreadyHasTheGoal()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        await AddRideAsync(api, member.Id, 20, 95, 262);
        var faster = await (await AddAsync(member.Client, "faster", 300)).Content.ReadFromJsonAsync<LongTermGoalResponse>(Ct);

        var withSuggestion = await ReadAsync(member.Client, "I want to ride faster but with less time");
        var withNumber = await ReadAsync(member.Client, "I want to ride faster, 310 W");
        var newGoal = await ReadAsync(member.Client, "I want to build endurance, 120 km");

        // 262 x 1.07 = 280.34, to the nearest 5 W: 280. The sentence has no number, so the suggestion is offered.
        var chip = Assert.Single(withSuggestion.Chips);
        Assert.Equal(new GoalChipResponse("faster", faster!.Id, 300, 280), chip);
        Assert.Equal(["faster_less_time"], withSuggestion.Conflicts);
        Assert.False(withSuggestion.Full);
        // A number in the sentence wins over the suggestion, and nothing conflicts.
        Assert.Equal(new GoalChipResponse("faster", faster.Id, 300, 310), Assert.Single(withNumber.Chips));
        Assert.Empty(withNumber.Conflicts);
        // A goal the rider does not have is offered as new: no goal id, no current target, the number in metres.
        Assert.Equal(new GoalChipResponse("endurance", null, null, 120_000), Assert.Single(newGoal.Chips));
    }

    [Fact]
    public async Task ReadGoalSentence_ShouldSayFullAndOfferNoNewGoal_WhenTheRiderHasThreeGoals()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        await AddAsync(member.Client, "fitter", 40);
        await AddAsync(member.Client, "faster", 300);
        await AddAsync(member.Client, "endurance", 120_000);

        var read = await ReadAsync(member.Client, "I want to get fitter and lose some weight");

        Assert.True(read.Full);
        // The goal is theirs already, so the chip changes it; with no history there is no suggestion and no number.
        var chip = Assert.Single(read.Chips);
        Assert.Equal("fitter", chip.Kind);
        Assert.NotNull(chip.GoalId);
        Assert.Equal(40, chip.CurrentTarget);
        Assert.Null(chip.NewTarget);
        Assert.Equal(["lose some weight"], read.CouldNotUse);
    }

    [Fact]
    public async Task ReadGoalSentence_ShouldRefuseAnEmptySentence_WhenTheTextIsBlank()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();

        var response = await member.Client.PostAsJsonAsync("/api/v1/training/long-term-goals/read", new { Text = "" }, Ct);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Theory]
    [InlineData(262, 280)] // 280.34
    [InlineData(282, 300)] // 301.74
    [InlineData(100, 105)] // 107.0 -> 105
    [InlineData(2, 5)]     // 2.14 -> 0, never under one step
    public void LongTermGoalReading_ShouldSuggestTheBestPlusSevenPercentToFiveWatts_WhenTheKindIsFaster(double best, double expected) =>
        Assert.Equal(expected, LongTermGoalReading.Suggest("faster", best));

    [Theory]
    [InlineData(95_000, 120_000)] // 118.75 km
    [InlineData(80_000, 100_000)] // 100.0 km
    [InlineData(42_000, 55_000)] // 52.5 km, halves up
    [InlineData(1_000, 5_000)]    // 1.25 km -> 0, never under one step
    public void LongTermGoalReading_ShouldSuggestTheLongestRidePlusTwentyFivePercentToFiveKilometres_WhenTheKindIsEndurance(double longest, double expected) =>
        Assert.Equal(expected, LongTermGoalReading.Suggest("endurance", longest));

    [Theory]
    [InlineData(54.3, 64)]
    [InlineData(54.5, 65)] // 64.5, halves up
    public void LongTermGoalReading_ShouldAddTenToFitness_WhenTheKindIsFitter(double fitness, double expected) =>
        Assert.Equal(expected, LongTermGoalReading.Suggest("fitter", fitness));

    [Fact]
    public void LongTermGoalReading_ShouldSuggestNothing_WhenThereIsNoCurrentValue() =>
        Assert.Null(LongTermGoalReading.Suggest("faster", null));

    [Theory]
    [InlineData(262, 300, 282, 53)] // 20 / 38 = 52.6
    [InlineData(80_000, 120_000, 95_000, 38)] // 15 / 40 = 37.5, halves up
    [InlineData(262, 300, 250, 0)] // below the start: clamped
    [InlineData(262, 300, 320, 100)] // past the target: clamped
    public void LongTermGoalReading_ShouldClampThePercentageBetweenZeroAndOneHundred_WhenTheRiderIsOutsideTheRange(
        double start, double target, double now, int expected) =>
        Assert.Equal(expected, LongTermGoalReading.Percent(start, target, now));

    [Fact]
    public void LongTermGoalReading_ShouldHaveNoPercentage_WhenAnyNumberIsMissingOrTheTargetIsTheStart()
    {
        Assert.Null(LongTermGoalReading.Percent(262, null, 282));
        Assert.Null(LongTermGoalReading.Percent(null, 300, 282));
        Assert.Null(LongTermGoalReading.Percent(262, 300, null));
        Assert.Null(LongTermGoalReading.Percent(262, 262, 282));
    }

    [Fact]
    public async Task LongTermGoals_ShouldRefuseWith409_WhenTheRiderAlreadyHasThatKind()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        foreach (var kind in new[] { "fitter", "faster", "endurance" })
            Assert.Equal(HttpStatusCode.Created, (await AddAsync(member.Client, kind)).StatusCode);

        // Three goals, one of each kind: a fourth is a second of a kind, whichever it is.
        var fourth = await AddAsync(member.Client, "faster", 300);

        Assert.Equal(HttpStatusCode.Conflict, fourth.StatusCode);
        var problem = JsonDocument.Parse(await fourth.Content.ReadAsStringAsync(Ct)).RootElement;
        Assert.Equal("goal_kind_taken", problem.GetProperty("code").GetString());
        Assert.Equal(3, (await ListAsync(member.Client)).Length);
    }

    [Fact]
    public async Task LongTermGoals_ShouldRefuseInTheDatabase_WhenAGoalOfThatKindIsInsertedTwice()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        db.LongTermGoals.Add(new LongTermGoal { Id = Guid.NewGuid(), UserId = member.Id, Kind = "fitter", Measure = "fitness", CreatedAt = Now });
        db.LongTermGoals.Add(new LongTermGoal { Id = Guid.NewGuid(), UserId = member.Id, Kind = "fitter", Measure = "fitness", CreatedAt = Now });

        await Assert.ThrowsAsync<DbUpdateException>(() => db.SaveChangesAsync(Ct));
    }

    [Fact]
    public async Task LongTermGoals_ShouldRefuseInTheDatabase_WhenAKindIsPairedWithAnotherMeasure()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        db.LongTermGoals.Add(new LongTermGoal { Id = Guid.NewGuid(), UserId = member.Id, Kind = "faster", Measure = "fitness", CreatedAt = Now });

        await Assert.ThrowsAsync<DbUpdateException>(() => db.SaveChangesAsync(Ct));
    }

    [Fact]
    public async Task LongTermGoals_ShouldChangeAndRemoveTheTarget_WhenTheOwnerAsks()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        await AddRideAsync(api, member.Id, 30, 80, 262);
        var goal = await (await AddAsync(member.Client, "faster", 300)).Content.ReadFromJsonAsync<LongTermGoalResponse>(Ct);

        var changed = await member.Client.PutAsJsonAsync($"/api/v1/training/long-term-goals/{goal!.Id}", new { Target = 280 }, Ct);
        var cleared = await member.Client.PutAsJsonAsync($"/api/v1/training/long-term-goals/{goal.Id}", new { Target = (double?)null }, Ct);
        var tooHigh = await member.Client.PutAsJsonAsync($"/api/v1/training/long-term-goals/{goal.Id}", new { Target = 9_000 }, Ct);

        Assert.Equal(280, (await changed.Content.ReadFromJsonAsync<LongTermGoalResponse>(Ct))!.TargetValue);
        var withoutTarget = (await cleared.Content.ReadFromJsonAsync<LongTermGoalResponse>(Ct))!;
        Assert.Null(withoutTarget.TargetValue);
        Assert.Equal(262, withoutTarget.StartValue);
        Assert.Equal(HttpStatusCode.BadRequest, tooHigh.StatusCode);

        Assert.Equal(HttpStatusCode.NoContent, (await member.Client.DeleteAsync($"/api/v1/training/long-term-goals/{goal.Id}", Ct)).StatusCode);
        Assert.Empty(await ListAsync(member.Client));
    }

    [Fact]
    public async Task LongTermGoals_ShouldNotBeReadOrChanged_WhenAnotherMemberAsks()
    {
        await using var api = await StartAsync();
        var owner = await api.NewMemberAsync("Owner");
        var other = await api.NewMemberAsync("Other");
        var goal = await (await AddAsync(owner.Client, "endurance", 120_000)).Content.ReadFromJsonAsync<LongTermGoalResponse>(Ct);

        var change = await other.Client.PutAsJsonAsync($"/api/v1/training/long-term-goals/{goal!.Id}", new { Target = 1_000 }, Ct);
        var remove = await other.Client.DeleteAsync($"/api/v1/training/long-term-goals/{goal.Id}", Ct);

        Assert.Empty(await ListAsync(other.Client));
        Assert.Equal(HttpStatusCode.NotFound, change.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, remove.StatusCode);
        Assert.Equal(120_000, Assert.Single(await ListAsync(owner.Client)).TargetValue);
    }
}
