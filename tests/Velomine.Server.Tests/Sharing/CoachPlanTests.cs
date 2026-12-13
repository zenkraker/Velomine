using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Analytics;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Clubs;
using Velomine.Server.Features.Coach;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Sharing;
using Velomine.Server.Features.Training;

namespace Velomine.Server.Tests.Sharing;

/// <summary>
/// The coach's read of a rider's auto plan: a rides grant for the coaches audience and nothing else, the illness reason
/// only with the wellbeing grant, no score, and every look written down for the rider to read.
/// </summary>
public sealed class CoachPlanTests(PostgresFixture postgres)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    /// <summary>Tuesday 24 November 2026 at midday UTC, in a week that starts on Monday.</summary>
    private static readonly DateTimeOffset Now = new(2026, 11, 24, 12, 0, 0, TimeSpan.Zero);

    private static readonly DateOnly Monday = new(2026, 11, 23);
    private static readonly DateOnly Today = Monday.AddDays(1);
    private static readonly DateOnly Thursday = Monday.AddDays(3);
    private static readonly DateOnly Friday = Monday.AddDays(4);
    private static readonly DateOnly Saturday = Monday.AddDays(5);

    private Task<TestApi> StartAsync() => TestApi.StartAsync(postgres, b =>
    {
        b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false");
        b.ConfigureTestServices(s => s.AddSingleton<TimeProvider>(new FakeTime { Now = Now }));
    });

    private static async Task<TestMember> NewRiderAsync(TestApi api, string name = "Test Rider")
    {
        var member = await api.NewMemberAsync(name);
        (await member.Client.PutAsJsonAsync("/api/v1/accounts/me/profile",
            new UpdateProfileRequest(name, null, null, null, "UTC", "monday"), Ct)).EnsureSuccessStatusCode();
        return member;
    }

    private static async Task ShareRidesAsync(TestMember rider) =>
        (await rider.Client.PutAsJsonAsync("/api/v1/sharing",
            new UpdateSharingRequest
            {
                Rides = Audiences.Coaches,
                Analytics = "none",
                Routes = "none",
                Wellbeing = "none",
            }, Ct)).EnsureSuccessStatusCode();

    /// <summary>
    /// This week as the planner would leave it on Tuesday: today ridden, Thursday planned, Friday skipped because tired,
    /// Saturday skipped because ill.
    /// </summary>
    private static async Task PlanWeekAsync(TestApi api, Guid userId, bool on = true)
    {
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        db.TrainingPlans.Add(new TrainingPlan
        {
            UserId = userId,
            Goal = TrainingGoals.Fitter,
            Days = [1, 3, 4, 5],
            HoursPerWeek = 6,
            LongRideDay = null,
            LastPlannedFor = Today,
            IsOn = on,
            UpdatedAt = Now,
        });

        var ride = new Ride
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            Status = RideStatus.Ready,
            StartTime = new DateTimeOffset(Today.ToDateTime(new TimeOnly(9, 0)), TimeSpan.Zero),
            UtcOffsetMinutes = 0,
            MovingS = 3900,
            DistanceM = 30_000,
            ElevationGainM = 250,
            Tss = 100,
        };
        db.Rides.Add(ride);

        void Session(DateOnly date, int minutes, string state, Guid? rideId = null, string? reason = null) =>
            db.TrainingSessions.Add(new TrainingSession
            {
                Id = Guid.NewGuid(),
                UserId = userId,
                LocalDate = date,
                Recipe = "R02",
                Minutes = minutes,
                BlockPercents = [70],
                State = state,
                SkipReason = reason,
                RideId = rideId,
                CreatedAt = Now,
            });

        Session(Today, 75, TrainingSessionStates.Done, ride.Id);
        Session(Thursday, 90, TrainingSessionStates.Planned);
        Session(Friday, 60, TrainingSessionStates.Skipped, reason: TrainingSkipReasons.Tired);
        Session(Saturday, 60, TrainingSessionStates.Skipped, reason: TrainingSkipReasons.Ill);
        await db.SaveChangesAsync(Ct);
    }

    private static async Task SeedAsync(TestApi api, Func<VelomineDbContext, Task> seed)
    {
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        await seed(db);
        await db.SaveChangesAsync(Ct);
    }

    /// <summary>A club with its owner, a rider in it and the path to the rider's plan.</summary>
    private static async Task<(AdminClubResponse Club, TestMember Owner, TestMember Rider)> ClubAsync(TestApi api)
    {
        var owner = await NewRiderAsync(api, "Coach Rina");
        var club = await TestClubs.CreateAsync(api, owner);
        var rider = await NewRiderAsync(api, "Rider Luca");
        await TestClubs.JoinAsync(rider, club);
        return (club, owner, rider);
    }

    private static string PlanPath(AdminClubResponse club, TestMember rider) =>
        $"/api/v1/clubs/{club.Id}/athletes/{rider.Id}/plan";

    [Fact]
    public async Task CoachPlan_ShouldShowTheGoalAndTheWeek_WhenRidesAreSharedWithCoaches()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        await ShareRidesAsync(rider);

        var plan = await coach.Client.GetFromJsonAsync<CoachPlanResponse>(PlanPath(club, rider), Ct);

        Assert.NotNull(plan);
        Assert.Equal(TrainingGoals.Fitter, plan.Goal);
        Assert.Equal(6, plan.HoursPerWeek);
        Assert.Equal(Monday, plan.Start);
        Assert.Equal(Monday.AddDays(6), plan.End);
        Assert.Equal([Today, Thursday, Friday, Saturday], plan.Sessions.Select(s => s.LocalDate));

        // Both languages, so the app reads the pair it shows.
        var done = plan.Sessions[0];
        Assert.Equal("done", done.State);
        Assert.Equal("Easy ride", done.EnglishName);
        Assert.Equal("Giro tranquillo", done.ItalianName);
        Assert.Equal(75, done.Minutes);
        Assert.Equal(65, done.RiddenMinutes);
        Assert.Null(plan.Sessions[1].RiddenMinutes);
        Assert.Equal(TrainingSkipReasons.Tired, plan.Sessions[2].SkipReason);

        // The rider's own week carries the same ridden minutes, so the week against the plan reads the same for both.
        var own = await rider.Client.GetFromJsonAsync<TrainingWeeksResponse>("/api/v1/training/week", Ct);
        Assert.Equal(done.RiddenMinutes, Assert.Single(own!.Weeks[0].Sessions, s => s.LocalDate == Today).RiddenMinutes);
    }

    /// <summary>
    /// Today's ride is 30 000 m and 250 m of climbing; it is the only ride of the week and of the month. Worked out:
    /// endurance (30 000 - 15 000) / (60 000 - 15 000) = 33 %, week distance 30 000 / 100 000 = 30 %, month distance
    /// 30 000 / 60 000 = 50 %.
    /// </summary>
    [Fact]
    public async Task CoachPlan_ShouldShowGoalsValuesAndTheRidesNumbers_WhenRidesAreShared()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        await ShareRidesAsync(rider);
        await SeedAsync(api, db =>
        {
            db.LongTermGoals.Add(new LongTermGoal
            {
                Id = Guid.NewGuid(),
                UserId = rider.Id,
                Kind = LongTermGoalKinds.Endurance,
                Measure = LongTermGoalKinds.LongestRideMeasure,
                StartValue = 15_000,
                TargetValue = 60_000,
                CreatedAt = Now,
            });
            db.Set<Goal>().Add(new Goal { Id = Guid.NewGuid(), UserId = rider.Id, Period = Periods.Week, Metric = GoalMetrics.Distance, Target = 100_000, CreatedAt = Now });
            db.Set<Goal>().Add(new Goal { Id = Guid.NewGuid(), UserId = rider.Id, Period = Periods.Month, Metric = GoalMetrics.Distance, Target = 60_000, CreatedAt = Now });
            return Task.CompletedTask;
        });

        var plan = await coach.Client.GetFromJsonAsync<CoachPlanResponse>(PlanPath(club, rider), Ct);

        Assert.True(plan!.PlanOn);
        Assert.Equal(TrainingGoals.Fitter, plan.BuiltFor!.Goal);
        Assert.Equal([LongTermGoalKinds.Endurance], plan.BuiltFor.GoalKinds);
        var goal = Assert.Single(plan.LongTermGoals);
        Assert.Equal(30_000, goal.CurrentValue);
        Assert.Equal(33, goal.Percent);
        Assert.Equal([Periods.Week, Periods.Month], plan.Values.Select(v => v.Period));
        Assert.Equal([30_000d, 30_000d], plan.Values.Select(v => v.Current));
        Assert.Equal([30, 50], plan.Values.Select(v => v.Percent));
        var done = plan.Sessions.Single(s => s.LocalDate == Today);
        Assert.Equal(30_000, done.DistanceM);
        Assert.Equal(250, done.ClimbingM);
        Assert.Null(plan.Sessions.Single(s => s.LocalDate == Thursday).DistanceM);
        Assert.False(done.MadeEasy);
    }

    /// <summary>
    /// The coach reads the share the rider's Events page shows: the sessions of the window that have passed or are done,
    /// from 2 Nov to today. 2 Nov done, 5 Nov skipped and today's ride done are 2 of 3 = 66.7, so 67 %; Thursday and the
    /// weekend are still ahead and are not counted.
    /// </summary>
    [Fact]
    public async Task CoachPlan_ShouldCarryTheEventShareDone_WhenAPreparedEventSteersThePlan()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        await ShareRidesAsync(rider);
        await SeedAsync(api, db =>
        {
            db.Events.Add(new TrainingEvent
            {
                Id = Guid.NewGuid(),
                UserId = rider.Id,
                Name = "Granfondo Bergamo",
                Date = new DateOnly(2027, 1, 17),
                Prepare = true,
                PrepareStartedOn = new DateOnly(2026, 11, 2),
                CreatedAt = Now,
            });
            foreach (var (day, state) in new[] { (new DateOnly(2026, 11, 2), TrainingSessionStates.Done), (new DateOnly(2026, 11, 5), TrainingSessionStates.Skipped) })
                db.TrainingSessions.Add(new TrainingSession
                {
                    Id = Guid.NewGuid(),
                    UserId = rider.Id,
                    LocalDate = day,
                    Recipe = "R02",
                    Minutes = 60,
                    BlockPercents = [70],
                    State = state,
                    CreatedAt = Now,
                });
            return Task.CompletedTask;
        });

        var plan = await coach.Client.GetFromJsonAsync<CoachPlanResponse>(PlanPath(club, rider), Ct);

        Assert.Equal("Granfondo Bergamo", plan!.BuiltFor!.EventName);
        Assert.Equal(67, plan.BuiltFor.EventShareDonePercent);
    }

    [Fact]
    public async Task CoachPlan_ShouldShowGoalsAndNoSessions_WhenTheRiderPlansByHand()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await ShareRidesAsync(rider);
        await SeedAsync(api, db =>
        {
            db.Set<Goal>().Add(new Goal { Id = Guid.NewGuid(), UserId = rider.Id, Period = Periods.Year, Metric = GoalMetrics.Rides, Target = 100, CreatedAt = Now });
            return Task.CompletedTask;
        });

        var plan = await coach.Client.GetFromJsonAsync<CoachPlanResponse>(PlanPath(club, rider), Ct);

        Assert.False(plan!.PlanOn);
        Assert.Empty(plan.Sessions);
        Assert.Null(plan.BuiltFor);
        Assert.Equal(0, plan.HoursPerWeek);
        Assert.Equal(Periods.Year, Assert.Single(plan.Values).Period);
    }

    [Fact]
    public async Task CoachPlan_ShouldLeaveTheRidersGoalAlone_WhenItHasNoStartValue()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id, on: false);
        await ShareRidesAsync(rider);
        var goalId = Guid.NewGuid();
        await SeedAsync(api, db =>
        {
            db.LongTermGoals.Add(new LongTermGoal
            {
                Id = goalId,
                UserId = rider.Id,
                Kind = LongTermGoalKinds.Endurance,
                Measure = LongTermGoalKinds.LongestRideMeasure,
                TargetValue = 60_000,
                CreatedAt = Now,
            });
            return Task.CompletedTask;
        });

        var plan = await coach.Client.GetFromJsonAsync<CoachPlanResponse>(PlanPath(club, rider), Ct);

        // The read starts the goal at today's value (0 %), and the rider's own row stays without one.
        Assert.Equal(0, Assert.Single(plan!.LongTermGoals).Percent);
        await SeedAsync(api, async db =>
            Assert.Null((await db.LongTermGoals.AsNoTracking().SingleAsync(g => g.Id == goalId, Ct)).StartValue));
    }

    private static async Task MakeThursdayEasyAsync(TestApi api, Guid riderId) =>
        await SeedAsync(api, async db =>
        {
            var session = await db.TrainingSessions.SingleAsync(s => s.UserId == riderId && s.LocalDate == Thursday, Ct);
            session.State = TrainingSessionStates.Easy;
            session.EasyReason = TrainingEasyReasons.Tired;
        });

    [Fact]
    public async Task CoachPlan_ShouldSayMadeEasyWithoutTheReason_WhenWellbeingIsNotShared()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        await MakeThursdayEasyAsync(api, rider.Id);
        await ShareRidesAsync(rider);

        var plan = await coach.Client.GetFromJsonAsync<CoachPlanResponse>(PlanPath(club, rider), Ct);

        var easy = plan!.Sessions.Single(s => s.LocalDate == Thursday);
        Assert.True(easy.MadeEasy);
        Assert.Null(easy.EasyReason);
    }

    [Fact]
    public async Task CoachPlan_ShouldShowTheEasyReason_WhenWellbeingIsShared()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        await MakeThursdayEasyAsync(api, rider.Id);
        (await rider.Client.PutAsJsonAsync("/api/v1/sharing",
            new UpdateSharingRequest
            {
                Rides = Audiences.Coaches,
                Analytics = "none",
                Routes = "none",
                Wellbeing = Audiences.Coaches,
            }, Ct)).EnsureSuccessStatusCode();

        var plan = await coach.Client.GetFromJsonAsync<CoachPlanResponse>(PlanPath(club, rider), Ct);

        var easy = plan!.Sessions.Single(s => s.LocalDate == Thursday);
        Assert.True(easy.MadeEasy);
        Assert.Equal(TrainingEasyReasons.Tired, easy.EasyReason);
    }

    [Fact]
    public async Task CoachPlan_ShouldRecordTheLookAsAPlan_WhenACoachReadsIt()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        await ShareRidesAsync(rider);

        Assert.Equal(HttpStatusCode.OK, (await coach.Client.GetAsync(PlanPath(club, rider), Ct)).StatusCode);

        var views = await rider.Client.GetFromJsonAsync<ShareViewsResponse>("/api/v1/sharing/views", Ct);
        Assert.Contains(views!.Views, v => v.What == ViewKinds.Plan && v.ViewerName == "Coach Rina");
    }

    [Fact]
    public async Task CoachPlan_ShouldHideTheIllnessReason_WhenWellbeingIsNotShared()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        await ShareRidesAsync(rider);

        var plan = await coach.Client.GetFromJsonAsync<CoachPlanResponse>(PlanPath(club, rider), Ct);

        // "Ill or injured" is health data: without its grant the coach reads "Skipped" and nothing more.
        var ill = plan!.Sessions.Single(s => s.LocalDate == Saturday);
        Assert.Equal(TrainingSessionStates.Skipped, ill.State);
        Assert.Null(ill.SkipReason);
        // The other reasons follow the rides grant.
        Assert.Equal(TrainingSkipReasons.Tired, plan.Sessions.Single(s => s.LocalDate == Friday).SkipReason);
    }

    [Fact]
    public async Task CoachPlan_ShouldShowTheIllnessReason_WhenWellbeingIsShared()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        (await rider.Client.PutAsJsonAsync("/api/v1/sharing",
            new UpdateSharingRequest
            {
                Rides = Audiences.Coaches,
                Analytics = "none",
                Routes = "none",
                Wellbeing = Audiences.Coaches,
            }, Ct)).EnsureSuccessStatusCode();

        var plan = await coach.Client.GetFromJsonAsync<CoachPlanResponse>(PlanPath(club, rider), Ct);

        Assert.Equal(TrainingSkipReasons.Ill,
            plan!.Sessions.Single(s => s.LocalDate == Saturday).SkipReason);
    }

    [Fact]
    public async Task CoachPlan_ShouldCarryNoScoreAndNoCheckIn_WhenASessionIsDone()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        await ShareRidesAsync(rider);

        var raw = await coach.Client.GetStringAsync(PlanPath(club, rider), Ct);

        // The 0–100 session score and every check-in answer stay with the rider; the card cannot leak what the
        // endpoint never reads.
        Assert.DoesNotContain("score", raw, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("checkIn", raw, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("readiness", raw, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("easy:", raw, StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public async Task CoachPlan_ShouldGiveNothing_WhenOnlyTheClubAudienceIsGranted()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            db.ShareGrants.Add(new ShareGrant
            {
                Id = Guid.NewGuid(),
                MemberId = rider.Id,
                ClubId = club.Id,
                DataType = DataTypes.Rides,
                Audience = Audiences.Club,
                UpdatedAt = Now,
            });
            await db.SaveChangesAsync(Ct);
        }

        Assert.Equal(HttpStatusCode.NotFound, (await coach.Client.GetAsync(PlanPath(club, rider), Ct)).StatusCode);
    }

    [Fact]
    public async Task CoachPlan_ShouldBeGone_WhenTheGrantIsWithdrawn()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        await ShareRidesAsync(rider);
        Assert.Equal(HttpStatusCode.OK, (await coach.Client.GetAsync(PlanPath(club, rider), Ct)).StatusCode);

        (await rider.Client.PutAsJsonAsync("/api/v1/sharing",
            new UpdateSharingRequest
            {
                Rides = "none",
                Analytics = "none",
                Routes = "none",
                Wellbeing = "none",
            }, Ct)).EnsureSuccessStatusCode();

        Assert.Equal(HttpStatusCode.NotFound, (await coach.Client.GetAsync(PlanPath(club, rider), Ct)).StatusCode);
    }

    [Fact]
    public async Task CoachPlan_ShouldGiveNothing_WhenTheViewerIsAPlainMemberOfTheClub()
    {
        await using var api = await StartAsync();
        var (club, _, rider) = await ClubAsync(api);
        var member = await NewRiderAsync(api, "Just A Member");
        await TestClubs.JoinAsync(member, club);
        await PlanWeekAsync(api, rider.Id);
        await ShareRidesAsync(rider);

        Assert.Equal(HttpStatusCode.NotFound, (await member.Client.GetAsync(PlanPath(club, rider), Ct)).StatusCode);
    }

    [Fact]
    public async Task CoachPlan_ShouldGiveNothing_WhenTheClubOwnerHasNoGrant()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        // Nothing shared: the club's role gives its owner nothing of the rider's plan.
        var sharing = await rider.Client.GetFromJsonAsync<SharingResponse>("/api/v1/sharing", Ct);
        Assert.Equal("none", sharing!.Rides);

        Assert.Equal(HttpStatusCode.NotFound, (await coach.Client.GetAsync(PlanPath(club, rider), Ct)).StatusCode);
    }

    [Fact]
    public async Task CoachPlan_ShouldGiveNothing_WhenAutoTrainingIsOff()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id, on: false);
        await ShareRidesAsync(rider);

        Assert.Equal(HttpStatusCode.NotFound, (await coach.Client.GetAsync(PlanPath(club, rider), Ct)).StatusCode);
    }

    [Fact]
    public async Task CoachPlan_ShouldStayTheRiders_WhenTheCoachSavesAPlanOfTheirOwn()
    {
        await using var api = await StartAsync();
        var (club, coach, rider) = await ClubAsync(api);
        await PlanWeekAsync(api, rider.Id);
        await ShareRidesAsync(rider);

        // No write endpoint takes an athlete: the coach's save is their own plan and leaves the rider's alone.
        (await coach.Client.PutAsJsonAsync("/api/v1/training/plan",
            new SaveTrainingPlanRequest(
                TrainingGoals.Faster, ["monday", "wednesday"], 4, null, true, 190, 1985, null), Ct))
            .EnsureSuccessStatusCode();

        var plan = await coach.Client.GetFromJsonAsync<CoachPlanResponse>(PlanPath(club, rider), Ct);
        Assert.Equal(TrainingGoals.Fitter, plan!.Goal);
        Assert.Equal(6, plan.HoursPerWeek);
        Assert.Equal(4, plan.Sessions.Length);
    }

    [Fact]
    public async Task ClubData_ShouldNotBeVisible_WhenRequestComesFromAnotherClub()
    {
        await using var api = await StartAsync();
        var first = await NewRiderAsync(api, "First Owner");
        var firstClub = await TestClubs.CreateAsync(api, first);
        var rider = await NewRiderAsync(api, "Rider Luca");
        await TestClubs.JoinAsync(rider, firstClub);
        await PlanWeekAsync(api, rider.Id);
        await ShareRidesAsync(rider);

        // The other club's owner knows both ids; neither club is his.
        var second = await NewRiderAsync(api, "Second Owner");
        await TestClubs.CreateAsync(api, second);
        var path = PlanPath(firstClub, rider);
        Assert.Equal(HttpStatusCode.NotFound, (await second.Client.GetAsync(path, Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound,
            (await second.Client.GetAsync($"/api/v1/clubs/{firstClub.Id}/athletes/{rider.Id}", Ct)).StatusCode);

        // The rider's own club still reads it, so the answer is about the viewer and not a broken endpoint.
        Assert.Equal(HttpStatusCode.OK, (await first.Client.GetAsync(path, Ct)).StatusCode);
    }

    [Fact]
    public async Task CoachPlan_ShouldIgnoreAGrantOfAnotherClub_WhenTheRiderHasOne()
    {
        await using var api = await StartAsync();
        var coach = await NewRiderAsync(api, "Coach Rina");
        var club = await TestClubs.CreateAsync(api, coach);
        var rider = await NewRiderAsync(api, "Rider Luca");
        await TestClubs.JoinAsync(rider, club);
        await PlanWeekAsync(api, rider.Id);

        // One account belongs to one club (`clubs.memberships` has one row per account, and leaving deletes the
        // grants), so a reader never holds two memberships to tell apart. What the grant's own club defends against is
        // a row left pointing at a club the rider is no longer in — inserted here the way a membership removed without
        // its grants would leave it.
        var other = await NewRiderAsync(api, "Other Owner");
        var otherClub = await TestClubs.CreateAsync(api, other);
        var grant = new ShareGrant
        {
            Id = Guid.NewGuid(),
            MemberId = rider.Id,
            ClubId = otherClub.Id,
            DataType = DataTypes.Rides,
            Audience = Audiences.Coaches,
            UpdatedAt = Now,
        };
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            db.ShareGrants.Add(grant);
            await db.SaveChangesAsync(Ct);
        }

        Assert.Equal(HttpStatusCode.NotFound, (await coach.Client.GetAsync(PlanPath(club, rider), Ct)).StatusCode);

        // The same row pointing at the rider's own club reads: the club on the grant is the only difference.
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            var stored = await db.ShareGrants.FirstAsync(g => g.Id == grant.Id, Ct);
            stored.ClubId = club.Id;
            await db.SaveChangesAsync(Ct);
        }

        Assert.Equal(HttpStatusCode.OK, (await coach.Client.GetAsync(PlanPath(club, rider), Ct)).StatusCode);
    }
}
