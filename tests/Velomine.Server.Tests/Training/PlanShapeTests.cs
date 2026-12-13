using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Training;

namespace Velomine.Server.Tests.Training;

/// <summary>
/// Which goal the plan follows and the shape of each session (docs/training-models.md, G4 and W7). The pure rules are
/// tested on their own against worked values; the endpoint tests prove the week says what it is built for.
/// </summary>
public sealed class PlanShapeTests(PostgresFixture postgres)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    /// <summary>Saturday 12 December 2026 at noon UTC: week 7 of 12 of Granfondo Bergamo (17 Jan 2027) prepared from 25 Oct.</summary>
    private static readonly DateTimeOffset Now = new(2026, 12, 12, 12, 0, 0, TimeSpan.Zero);

    private static readonly DateOnly Granfondo = new(2027, 1, 17);

    private static readonly DateOnly Prepared = new(2026, 10, 25);

    private Task<TestApi> StartAsync() => TestApi.StartAsync(postgres, b =>
    {
        b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false");
        b.ConfigureTestServices(s => s.AddSingleton<TimeProvider>(new FixedTime(Now)));
    });

    private static async Task<TestMember> NewMemberAsync(TestApi api, int? ftpW = null)
    {
        var member = await api.NewMemberAsync("Test Rider");
        (await member.Client.PutAsJsonAsync("/api/v1/accounts/me/profile",
            new UpdateProfileRequest("Test Rider", null, null, null, "UTC", "monday"), Ct)).EnsureSuccessStatusCode();
        if (ftpW is { } ftp)
            (await member.Client.PutAsJsonAsync("/api/v1/accounts/me/ftp", new SetFtpRequest(ftp), Ct)).EnsureSuccessStatusCode();
        return member;
    }

    /// <summary>Saturday and Sunday are the riding days, so the week left from today is the long ride on Sunday and one more day.</summary>
    private static Task<HttpResponseMessage> SaveAsync(HttpClient client, string? goal = null) =>
        client.PutAsJsonAsync("/api/v1/training/plan",
            new SaveTrainingPlanRequest(goal, ["saturday", "sunday"], 6, "sunday", true, 180, 1988, null), Ct);

    private static async Task<TrainingWeeksResponse> WeekAsync(HttpClient client) =>
        (await client.GetFromJsonAsync<TrainingWeeksResponse>("/api/v1/training/week", Ct))!;

    private static async Task<TrainingPlanResponse> PlanAsync(HttpClient client) =>
        (await client.GetFromJsonAsync<TrainingPlanResponse>("/api/v1/training/plan", Ct))!;

    private static async Task PrepareGranfondoAsync(TestApi api, HttpClient client, double? distanceM = 122_000, double? climbingM = 2_140)
    {
        var response = await client.PostAsJsonAsync("/api/v1/training/events", new
        {
            Name = "Granfondo Bergamo",
            Date = Granfondo.ToString("yyyy-MM-dd"),
            Kind = "sportive",
            Prepare = true,
            DistanceM = distanceM,
            ElevationGainM = climbingM,
        }, Ct);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var id = (await response.Content.ReadFromJsonAsync<EventResponse>(Ct))!.Id;
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        await db.Events.Where(e => e.Id == id).ExecuteUpdateAsync(e => e.SetProperty(x => x.PrepareStartedOn, Prepared), Ct);
    }

    /// <summary>One ready ride in the last 90 days: 100 km in 4 hours is 25 km/h, and the climbing the rider's own.</summary>
    private static async Task AddRideAsync(TestApi api, Guid userId, double distanceM = 100_000, double movingS = 14_400, double? climbingM = 500)
    {
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        db.Rides.Add(new Ride
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            Status = RideStatus.Ready,
            StartTime = Now.AddDays(-10),
            DistanceM = distanceM,
            MovingS = movingS,
            ElevationGainM = climbingM,
        });
        await db.SaveChangesAsync(Ct);
    }

    private static Task<HttpResponseMessage> AddGoalAsync(HttpClient client, string kind, double? target = null) =>
        client.PostAsJsonAsync("/api/v1/training/long-term-goals", new { Kind = kind, Target = target }, Ct);

    // G4: the derived goal.

    [Fact]
    public void Derive_ShouldFollowTheEvent_WhenAnEventSteersThePlanWhateverTheGoals()
    {
        Assert.Equal("event", PlanGoal.Derive(true, ["faster", "fitter", "endurance"], "keep"));
    }

    [Fact]
    public void Derive_ShouldPreferFasterToFitterToEndurance_WhenSeveralGoalsAreKept()
    {
        Assert.Equal("faster", PlanGoal.Derive(false, ["endurance", "fitter", "faster"], null));
        Assert.Equal("fitter", PlanGoal.Derive(false, ["endurance", "fitter"], null));
        Assert.Equal("aerobic", PlanGoal.Derive(false, ["endurance"], null));
    }

    [Fact]
    public void Derive_ShouldKeepTheChosenGoalOrKeep_WhenNothingIsKept()
    {
        Assert.Equal("faster", PlanGoal.Derive(false, [], "faster"));
        Assert.Equal("keep", PlanGoal.Derive(false, [], null));
    }

    // W7: the shape, against worked values.

    [Fact]
    public void About_ShouldRoundTheLongRideTo80Km_WhenTheRiderAverages25KmH()
    {
        // 25 km/h = 6.944 m/s; 195 min = 11 700 s; 11 700 × 6.944 = 81 250 m, which is 16.25 steps of 5 km: 16 = 80 km.
        // Climbing at Granfondo Bergamo's 2 140 m over 122 km: 81 250 × 0.017541 = 1 425.2 m, 28.5 steps of 50 m: 29 = 1 450 m.
        var (distance, climbing) = SessionShape.About(195, 25 / 3.6, 2_140.0 / 122_000, null);

        Assert.Equal(80_000, distance);
        Assert.Equal(1_450, climbing);
    }

    [Fact]
    public void About_ShouldNeverAskForMoreThanTheEnduranceTarget_WhenThereIsNoEvent()
    {
        // The same 81 250 m is capped at the 60 km target: 60 000 m, and 60 000 × 0.0175 = 1 050 m.
        var (distance, climbing) = SessionShape.About(195, 25 / 3.6, 0.0175, 60_000);

        Assert.Equal(60_000, distance);
        Assert.Equal(1_050, climbing);
    }

    [Fact]
    public void About_ShouldGiveNothing_WhenThereIsNoRideToReadASpeedFrom()
    {
        Assert.Equal((null, null), SessionShape.About(195, null, 0.0175, null));
    }

    [Fact]
    public void Effort_ShouldGiveTheWattRange_WhenTheFtpIsKnown()
    {
        // R03 at 195 minutes: warm-up 10, then 185 minutes shared 90:20, so 151 and 34. The longest main block is the
        // first, 56–75 % of 255 W: 142.8 and 191.25, so 143–191 W.
        var targets = SessionTargets.For(Recipes.ByCode("R03"), 195, 255, new HeartRate(170, HeartRateSources.Manual), true);

        var effort = SessionShape.Effort(targets.Blocks, true);

        Assert.Equal((143, 191), (effort.WattsLow, effort.WattsHigh));
        Assert.Null(effort.HeartRateLow);
        Assert.Null(effort.Words);
    }

    [Fact]
    public void Effort_ShouldGiveTheHeartRateRange_WhenThereIsOnlyAStrap()
    {
        // No FTP: R03's main set is 81–89 % of the 170 bpm threshold: 137.7 and 151.3, so 138–151 bpm.
        var targets = SessionTargets.For(Recipes.ByCode("R03"), 195, null, new HeartRate(170, HeartRateSources.Manual), false);

        var effort = SessionShape.Effort(targets.Blocks, true);

        Assert.Null(effort.WattsLow);
        Assert.Equal((138, 151), (effort.HeartRateLow, effort.HeartRateHigh));
        Assert.Null(effort.Words);
    }

    [Fact]
    public void Effort_ShouldGiveAnEffortCode_WhenThereIsNeitherPowerNorHeartRate()
    {
        // Feel 3–4 (middle 3.5) is easy, 5–6 (5.5) steady, 6–7 (6.5) hard and 8–9 (8.5) very hard.
        string Words(string recipe) => SessionShape.Effort(
            SessionTargets.For(Recipes.ByCode(recipe), 75, null, null, false).Blocks, false).Words!;

        Assert.Equal("easy", Words("R02"));
        Assert.Equal("steady", Words("R05"));
        Assert.Equal("hard", Words("R06"));
        Assert.Equal("very_hard", Words("R08"));
        Assert.Equal("very_easy", SessionShape.Words(1.5));
    }

    [Fact]
    public void Effort_ShouldGiveAnEffortCode_WhenThereIsAStrapButTheEffortHasNoHeartRate()
    {
        // R10's one-minute efforts have no heart-rate band, so a strap cannot help: feel 9 is very hard.
        var targets = SessionTargets.For(Recipes.ByCode("R10"), 60, null, new HeartRate(170, HeartRateSources.Manual), false);

        Assert.Equal("very_hard", SessionShape.Effort(targets.Blocks, true).Words);
    }

    [Fact]
    public void Flat_ShouldBuildThreeTwelveMinuteRepeats_WhenTheClimbingSessionIsSeventyMinutes()
    {
        // (70 − 35) / 3 = 11.67, so 12 minutes. FTP 255 W: 80 % is 204 W; 90 % is 229.5, which rounds to the even 230.
        var flat = SessionShape.Flat("R07", 70, 255, 170, true)!;

        Assert.Equal((3, 12, 204, 230), (flat.Reps, flat.Minutes, flat.WattsLow, flat.WattsHigh));
        Assert.Null(flat.HeartRateLow);
    }

    [Fact]
    public void Flat_ShouldUseTheThresholdOrAnEffortCode_WhenThereAreNoWatts()
    {
        // 90 % and 94 % of a 170 bpm threshold: 153 and 159.8, so 153–160 bpm. A session of 120 minutes is 85 / 3 = 28
        // minutes, held to the 20 a climb effort lasts.
        var strap = SessionShape.Flat("R07", 120, null, 170, true)!;
        var neither = SessionShape.Flat("R07", 70, null, null, false)!;

        Assert.Equal((3, 20, 153, 160), (strap.Reps, strap.Minutes, strap.HeartRateLow, strap.HeartRateHigh));
        Assert.Equal("steady", neither.Words);
        Assert.Null(SessionShape.Flat("R03", 195, 255, 170, true));
    }

    // The endpoints.

    [Fact]
    public async Task SaveTrainingPlan_ShouldBuildTheWeekForTheEvent_WhenNoGoalIsSentAndAnEventIsPrepared()
    {
        await using var api = await StartAsync();
        var member = await NewMemberAsync(api);
        await PrepareGranfondoAsync(api, member.Client);
        // No "goal" in the body at all, as the new app sends it.
        var saved = await member.Client.PutAsJsonAsync("/api/v1/training/plan", new
        {
            Days = new[] { "saturday", "sunday" },
            HoursPerWeek = 6,
            LongRideDay = "sunday",
            MaxHeartRateKnown = true,
            MaxHeartRate = 180,
            BirthYear = 1988,
        }, Ct);
        Assert.Equal(HttpStatusCode.OK, saved.StatusCode);

        var week = (await WeekAsync(member.Client)).Weeks[0];

        Assert.Equal("event", (await PlanAsync(member.Client)).Goal);
        Assert.Equal("event", week.BuiltFor!.Goal);
        Assert.Equal("Granfondo Bergamo", week.BuiltFor.EventName);
        // 25 Oct to 12 Dec is 48 days: 48 / 7 = 6, plus 1 = week 7 of 12.
        Assert.Equal((7, 12), (week.BuiltFor.EventWeek, week.BuiltFor.EventWeeks));
    }

    [Fact]
    public async Task SaveTrainingPlan_ShouldFollowTheLongTermGoals_WhenNoEventSteersAndNoGoalIsSent()
    {
        await using var api = await StartAsync();
        var member = await NewMemberAsync(api);
        await AddGoalAsync(member.Client, "endurance", 120_000);
        await AddGoalAsync(member.Client, "fitter", 40);

        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();
        var week = (await WeekAsync(member.Client)).Weeks[0];

        Assert.Equal("fitter", (await PlanAsync(member.Client)).Goal);
        Assert.Equal("fitter", week.BuiltFor!.Goal);
        Assert.Equal(["fitter", "endurance"], week.BuiltFor.GoalKinds);
        Assert.Null(week.BuiltFor.EventName);
    }

    [Fact]
    public async Task SaveTrainingPlan_ShouldHonourTheGoalAnOlderAppSends_UntilAGoalOverridesItForGood()
    {
        await using var api = await StartAsync();
        var member = await NewMemberAsync(api);

        (await SaveAsync(member.Client, TrainingGoals.Faster)).EnsureSuccessStatusCode();
        Assert.Equal("faster", (await PlanAsync(member.Client)).Goal);
        // A setup that sends no goal never changes the stored one.
        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();
        Assert.Equal("faster", (await PlanAsync(member.Client)).Goal);

        // A long-term goal overrides the choice; removing it afterwards gives keep and not the old choice.
        var goal = await (await AddGoalAsync(member.Client, "fitter", 40)).Content.ReadFromJsonAsync<LongTermGoalResponse>(Ct);
        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();
        Assert.Equal("fitter", (await PlanAsync(member.Client)).Goal);
        (await member.Client.DeleteAsync($"/api/v1/training/long-term-goals/{goal!.Id}", Ct)).EnsureSuccessStatusCode();
        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();
        Assert.Equal("keep", (await PlanAsync(member.Client)).Goal);
    }

    [Fact]
    public async Task SaveTrainingPlan_ShouldStartOnKeepAndRefuseAnUnknownGoal_WhenTheSetupSendsNoneOrANonsenseOne()
    {
        await using var api = await StartAsync();
        var member = await NewMemberAsync(api);

        Assert.Equal(HttpStatusCode.BadRequest, (await SaveAsync(member.Client, "nonsense")).StatusCode);
        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();

        Assert.Equal("keep", (await PlanAsync(member.Client)).Goal);
    }

    [Fact]
    public async Task GetTrainingWeek_ShouldShapeTheLongRideFromTheEventAndTheUsualPace_WhenAnEventSteers()
    {
        await using var api = await StartAsync();
        var member = await NewMemberAsync(api);
        // 100 km in 4 hours: 25 km/h, and a ride of at least half the event's 122 km.
        await AddRideAsync(api, member.Id);
        await PrepareGranfondoAsync(api, member.Client);
        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();

        var sessions = (await WeekAsync(member.Client)).Weeks[0].Sessions;
        var sunday = Assert.Single(sessions, s => s.LocalDate == new DateOnly(2026, 12, 13));

        // Saturday and Sunday are all the days left, so the two days hold the 6 hours: the long ride has two shares of
        // three, 240 minutes. 240 min at 25 km/h is 100 km; the event's 2 140 m over 122 km is 17.54 m a km, so 1 754 m,
        // 35.1 steps of 50 m: 35 = 1 750 m.
        Assert.Equal(240, sunday.Minutes);
        Assert.Equal(100_000, sunday.AboutDistanceM);
        Assert.Equal(1_750, sunday.AboutClimbingM);
        var saturday = Assert.Single(sessions, s => s.LocalDate == new DateOnly(2026, 12, 12));
        Assert.Null(saturday.AboutDistanceM);
        Assert.Null(saturday.AboutClimbingM);
    }

    [Fact]
    public async Task GetTrainingWeek_ShouldUseTheRidersOwnClimbingRatio_WhenNoEventSteers()
    {
        await using var api = await StartAsync();
        var member = await NewMemberAsync(api);
        // 500 m over 100 km is 5 m a km: 100 km of long ride carries 500 m.
        await AddRideAsync(api, member.Id);
        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();

        var sunday = Assert.Single((await WeekAsync(member.Client)).Weeks[0].Sessions, s => s.LocalDate == new DateOnly(2026, 12, 13));

        Assert.Equal(100_000, sunday.AboutDistanceM);
        Assert.Equal(500, sunday.AboutClimbingM);
    }

    [Fact]
    public async Task GetTrainingWeek_ShouldNeverAskForMoreThanTheEnduranceTarget_WhenNoEventSteers()
    {
        await using var api = await StartAsync();
        var member = await NewMemberAsync(api);
        await AddRideAsync(api, member.Id);
        await AddGoalAsync(member.Client, "endurance", 80_000);
        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();

        var sunday = Assert.Single((await WeekAsync(member.Client)).Weeks[0].Sessions, s => s.LocalDate == new DateOnly(2026, 12, 13));

        // 100 km at the pace, held to the 80 km target; the rider's 5 m a km makes 400 m.
        Assert.Equal(80_000, sunday.AboutDistanceM);
        Assert.Equal(400, sunday.AboutClimbingM);
    }

    [Fact]
    public async Task GetTrainingWeek_ShouldStillGiveTheWeekAndAnEffortCode_WhenNothingIsKnownAboutTheRider()
    {
        await using var api = await StartAsync();
        var member = await NewMemberAsync(api);
        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();

        var response = await WeekAsync(member.Client);
        var week = response.Weeks[0];

        Assert.NotEmpty(week.Sessions);
        Assert.All(week.Sessions, s => Assert.Null(s.AboutDistanceM));
        // The saved maximum is a number the rider typed, so heart rate is a strap's: the gentle block has no heart-rate
        // band, so the long ride falls to an effort code.
        Assert.All(week.Sessions, s => Assert.NotNull(s.Effort!.Words));
        Assert.Equal(("missing", null), (response.Used!.Ftp.Source, response.Used.Ftp.Value));
        Assert.Equal("missing", response.Used.WeightKg.Source);
    }

    [Fact]
    public async Task GetTrainingWeek_ShouldSayWhereEachNumberCameFrom_WhenTheRiderSetSomeAndVelomineEstimatedTheRest()
    {
        await using var api = await StartAsync();
        var member = await NewMemberAsync(api, ftpW: 255);
        // Typed maximum 180 bpm; no threshold typed, so H2's 89 % is used: 160.2, 160 bpm, estimated.
        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();

        var used = (await WeekAsync(member.Client)).Used!;

        Assert.Equal((255d, "set"), (used.Ftp.Value, used.Ftp.Source));
        Assert.Equal((180d, "set"), (used.MaxHeartRate.Value, used.MaxHeartRate.Source));
        Assert.Equal((160d, "estimated"), (used.ThresholdHeartRate.Value, used.ThresholdHeartRate.Source));
        Assert.Equal("missing", used.WeightKg.Source);
    }

    [Fact]
    public async Task GetTrainingWeek_ShouldNotTellTheRiderZeroClimbing_WhenNoRideHasClimbingAndNoEventSteers()
    {
        await using var api = await StartAsync();
        var member = await NewMemberAsync(api);
        await AddRideAsync(api, member.Id, climbingM: null);
        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();

        var sunday = Assert.Single((await WeekAsync(member.Client)).Weeks[0].Sessions, s => s.LocalDate == new DateOnly(2026, 12, 13));

        Assert.Equal(100_000, sunday.AboutDistanceM);
        Assert.Null(sunday.AboutClimbingM);
    }

    private static Guid[] PlannedIds(TrainingWeeksResponse week) =>
        [.. week.Weeks[0].Sessions.Where(s => s.State == "planned").Select(s => s.Id).Order()];

    [Fact]
    public async Task AddLongTermGoal_ShouldBuildTheWeekAgain_WhenItChangesTheGoalOfAPlanThatIsOn()
    {
        await using var api = await StartAsync();
        var member = await NewMemberAsync(api);
        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();
        var before = await WeekAsync(member.Client);
        Assert.Equal("keep", before.Weeks[0].BuiltFor!.Goal);

        (await AddGoalAsync(member.Client, "faster", 300)).EnsureSuccessStatusCode();
        var after = await WeekAsync(member.Client);

        // The planner writes new rows, so a session that was planned again has a new id: Saturday and Sunday both.
        Assert.Equal("faster", after.Weeks[0].BuiltFor!.Goal);
        Assert.Equal("faster", (await PlanAsync(member.Client)).Goal);
        Assert.Equal(2, PlannedIds(after).Length);
        Assert.Empty(PlannedIds(before).Intersect(PlannedIds(after)));
    }

    [Fact]
    public async Task UpdateEvent_ShouldLeaveTheWeekAlone_WhenOnlyANoteChanges_AndBuildItAgain_WhenPrepareIsSwitchedOn()
    {
        await using var api = await StartAsync();
        var member = await NewMemberAsync(api);
        (await AddGoalAsync(member.Client, "faster", 300)).EnsureSuccessStatusCode();
        (await SaveAsync(member.Client)).EnsureSuccessStatusCode();
        var planned = PlannedIds(await WeekAsync(member.Client));
        var created = await member.Client.PostAsJsonAsync("/api/v1/training/events",
            new { Name = "Granfondo Bergamo", Date = Granfondo.ToString("yyyy-MM-dd"), Kind = "sportive" }, Ct);
        var id = (await created.Content.ReadFromJsonAsync<EventResponse>(Ct))!.Id;
        // An unprepared event steers nothing: the goal stays faster and the week is not touched.
        Assert.Equal(planned, PlannedIds(await WeekAsync(member.Client)));

        var noted = await member.Client.PutAsJsonAsync($"/api/v1/training/events/{id}",
            new { Name = "Granfondo Bergamo", Date = Granfondo.ToString("yyyy-MM-dd"), Kind = "sportive", Notes = "Bring a jacket" }, Ct);
        noted.EnsureSuccessStatusCode();
        Assert.Equal(planned, PlannedIds(await WeekAsync(member.Client)));

        var prepared = await member.Client.PutAsJsonAsync($"/api/v1/training/events/{id}",
            new { Name = "Granfondo Bergamo", Date = Granfondo.ToString("yyyy-MM-dd"), Kind = "sportive", Prepare = true }, Ct);
        prepared.EnsureSuccessStatusCode();
        var after = await WeekAsync(member.Client);
        Assert.Equal("event", after.Weeks[0].BuiltFor!.Goal);
        Assert.Empty(planned.Intersect(PlannedIds(after)));

        // Deleting the event that steered goes back to the goal the rider keeps, and builds the week again.
        (await member.Client.DeleteAsync($"/api/v1/training/events/{id}", Ct)).EnsureSuccessStatusCode();
        Assert.Equal("faster", (await WeekAsync(member.Client)).Weeks[0].BuiltFor!.Goal);
    }
}
