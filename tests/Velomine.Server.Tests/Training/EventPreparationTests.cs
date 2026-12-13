using System.IO.Compression;
using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Analytics;
using Velomine.Server.Features.Routes;
using Velomine.Server.Features.Training;
using Velomine.Server.Tests.Routes;
using static Velomine.Server.Tests.Rides.TestRideFiles;

namespace Velomine.Server.Tests.Training;

/// <summary>
/// Preparing for an event and attaching its route (docs/training-models.md, G3): the window and the week, the share
/// done, which event steers, the route's numbers and the expected time. Dates are the Granfondo Bergamo example:
/// 17 Jan 2027, prepared from Sun 25 Oct 2026 (84 days, 12 weeks), week 7 on Sat 12 Dec.
/// </summary>
public sealed class EventPreparationTests(PostgresFixture postgres)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private static readonly DateOnly Granfondo = new(2027, 1, 17);

    private static readonly DateOnly Prepared = new(2026, 10, 25);

    private static readonly DateOnly TwelfthOfDecember = new(2026, 12, 12);

    private static DateTimeOffset NoonOf(DateOnly day) => new(day.ToDateTime(new TimeOnly(12, 0)), TimeSpan.Zero);

    /// <summary>
    /// The server's clock stands still at noon of <paramref name="today"/>: a token would not outlive moving it. A
    /// test that needs an event switched on earlier sets the day with <see cref="SwitchedOnAsync"/>.
    /// </summary>
    private Task<TestApi> StartAsync(DateOnly today) => StartAsync(NoonOf(today));

    private Task<TestApi> StartAsync(DateTimeOffset now) => TestApi.StartAsync(postgres, b =>
    {
        b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false");
        b.ConfigureTestServices(s => s.AddSingleton<TimeProvider>(new FixedTime(now)));
    });

    private static async Task SwitchedOnAsync(TestApi api, Guid eventId, DateOnly day)
    {
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        await db.Events.Where(e => e.Id == eventId).ExecuteUpdateAsync(e => e.SetProperty(x => x.PrepareStartedOn, day), Ct);
    }

    /// <summary>A member whose zone is UTC, so the fixed instant's date is the local date.</summary>
    private static async Task<TestMember> NewMemberAsync(TestApi api, string name = "Test Rider")
    {
        var member = await api.NewMemberAsync(name);
        (await member.Client.PutAsJsonAsync("/api/v1/accounts/me/profile",
            new UpdateProfileRequest(name, null, null, null, "UTC", "monday"), Ct)).EnsureSuccessStatusCode();
        return member;
    }

    private static async Task<EventResponse> AddAsync(
        HttpClient client, string name, DateOnly date, bool prepare = false, Guid? routeId = null,
        double? distanceM = null, double? expectedTimeS = null)
    {
        var response = await client.PostAsJsonAsync("/api/v1/training/events", new
        {
            Name = name,
            Date = date.ToString("yyyy-MM-dd"),
            Kind = "sportive",
            Prepare = prepare,
            RouteId = routeId,
            DistanceM = distanceM,
            ExpectedTimeS = expectedTimeS,
        }, Ct);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<EventResponse>(Ct))!;
    }

    private static async Task<EventResponse[]> ListAsync(HttpClient client) =>
        (await client.GetFromJsonAsync<ListEventsResponse>("/api/v1/training/events", Ct))!.Events;

    /// <summary>1.2 km north that climbs 6 m every 111 m (5.4 %) all the way: one steady climb from end to end.</summary>
    private static CreateRouteRequest ClimbRequest(string audience = "only_me") => new()
    {
        Name = "Passo",
        Surface = "road",
        Audience = audience,
        Latitude = [.. Enumerable.Range(0, 12).Select(i => 46.0 + i * 0.001)],
        Longitude = [.. Enumerable.Range(0, 12).Select(i => 11.0 + i * 0.0001)],
        Elevation = [.. Enumerable.Range(0, 12).Select(i => 300.0 + 6 * i)],
    };

    private static async Task AddSessionsAsync(TestApi api, Guid userId, params (DateOnly Day, string State)[] sessions)
    {
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        foreach (var (day, state) in sessions)
            db.TrainingSessions.Add(new TrainingSession
            {
                Id = Guid.NewGuid(),
                UserId = userId,
                LocalDate = day,
                Recipe = "R05",
                Minutes = 60,
                BlockPercents = [88],
                State = state,
                CreatedAt = DateTimeOffset.UtcNow,
            });
        await db.SaveChangesAsync(Ct);
    }

    // The window and the week. 17 Jan 2027 minus 84 days is Sun 25 Oct 2026.

    [Fact]
    public void WindowOf_ShouldBeWeekSevenOfTwelve_WhenGranfondoBergamoIsPreparedFromTwentyFifthOctober()
    {
        // 25 Oct to 17 Jan is 84 days = 12 weeks. 25 Oct to 12 Dec is 48 days: 48 / 7 = 6, plus 1 = week 7.
        var window = EventPreparation.WindowOf(Granfondo, Prepared, TwelfthOfDecember);

        Assert.Equal(new EventPreparation.Window(Prepared, 12, 7), window);
    }

    [Fact]
    public void WindowOf_ShouldStartAtTwelveWeeks_WhenItWasSwitchedOnEarlier()
    {
        // Switched on 1 Sep: 12 weeks before 17 Jan is still 25 Oct. On 2 Sep it has not started, so there is no week.
        var window = EventPreparation.WindowOf(Granfondo, new DateOnly(2026, 9, 1), new DateOnly(2026, 9, 2));

        Assert.Equal(new EventPreparation.Window(Prepared, 12, null), window);
    }

    [Fact]
    public void WindowOf_ShouldStartToday_WhenTheEventIsSixWeeksAway()
    {
        // Switched on Sun 6 Dec: 6 Dec to 17 Jan is 42 days = 6 weeks, and the first day is week 1.
        var today = new DateOnly(2026, 12, 6);

        Assert.Equal(new EventPreparation.Window(today, 6, 1), EventPreparation.WindowOf(Granfondo, today, today));
    }

    [Fact]
    public void WindowOf_ShouldRoundTheWeeksUp_WhenTheDaysDoNotDivideBySeven()
    {
        // Switched on 8 Dec: 23 days left in December plus 17 in January is 40 days; 40 / 7 = 5.7, so 6 weeks.
        var today = new DateOnly(2026, 12, 8);

        Assert.Equal(6, EventPreparation.WindowOf(Granfondo, today, today)!.Weeks);
    }

    [Fact]
    public void WindowOf_ShouldHoldTheLastWeek_WhenItIsTheDayOfTheEventAndNothingAfterIt()
    {
        // The event day is still week 12; the day after has no current week.
        Assert.Equal(12, EventPreparation.WindowOf(Granfondo, Prepared, Granfondo)!.Week);
        Assert.Null(EventPreparation.WindowOf(Granfondo, Prepared, Granfondo.AddDays(1))!.Week);
    }

    [Fact]
    public void WindowOf_ShouldBeNull_WhenTheEventIsOnTheDayItWasSwitchedOn()
    {
        Assert.Null(EventPreparation.WindowOf(Granfondo, Granfondo, Granfondo));
    }

    // The share done.

    [Fact]
    public void Percent_ShouldReadSixtyFourPercent_WhenSevenOfElevenSessionsAreDone()
    {
        // 7 / 11 = 63.6, shown as 64. Halves go up: 1 of 8 is 12.5, shown as 13. Nothing counted has no share.
        Assert.Equal(64, EventPreparation.Percent(7, 11));
        Assert.Equal(13, EventPreparation.Percent(1, 8));
        Assert.Null(EventPreparation.Percent(0, 0));
    }

    [Fact]
    public void SessionShare_ShouldCountPastSessionsAndDoneOnes_WhenTodayIsStillOpen()
    {
        var today = new DateOnly(2026, 12, 12);
        (DateOnly, string)[] sessions =
        [
            (today.AddDays(-4), "done"), (today.AddDays(-3), "easy"), (today.AddDays(-2), "skipped"),
            (today.AddDays(-1), "missed"), (today, "done"),
            // Today's session is still ahead: it is neither done nor over, so it is not counted.
            (today, "planned"),
        ];

        // Counted: the four past days and today's done one = 5. Done or easy: 3.
        Assert.Equal((3, 5), EventPreparation.SessionShare(sessions, today));
    }

    [Fact]
    public void WeeksMet_ShouldCountEndedWeeksOnly_WhenEveryWeeklyValueMustBeMet()
    {
        // Weeks of 25 Oct: week 1 is 25 to 31 Oct, week 2 is 1 to 7 Nov. On 8 Nov two have ended, the third has not.
        // A weekly 100 km: 100 km in week 1 meets it, 80 km in week 2 does not, so 1 of 2 and 50 %.
        var window = EventPreparation.WindowOf(Granfondo, Prepared, new DateOnly(2026, 11, 8))!;
        var goal = new Goal { Period = Periods.Week, Metric = GoalMetrics.Distance, Target = 100_000 };
        RideDay[] rides =
        [
            new(new DateOnly(2026, 10, 27), 60_000, 7_200, 0), new(new DateOnly(2026, 10, 30), 40_000, 4_800, 0),
            new(new DateOnly(2026, 11, 3), 80_000, 9_600, 0), new(new DateOnly(2026, 11, 8), 150_000, 18_000, 0),
        ];

        var (met, ended) = EventPreparation.WeeksMet(window, Granfondo, new DateOnly(2026, 11, 8), [goal], rides);

        Assert.Equal((1, 2), (met, ended));
        Assert.Equal(50, EventPreparation.Percent(met, ended));
    }

    // The expected time.

    [Fact]
    public void UsualSpeedMs_ShouldUseRidesOfHalfTheDistance_WhenThereAreSomeInTheLastNinetyDays()
    {
        // A 100 km event: only recent rides of 50 km or more count. 120 km in 18 000 s and 60 km in 7 200 s:
        // 180 000 m / 25 200 s = 7.142857 m/s. The 20 km ride is too short, and the all-time totals are not used.
        var speed = EventPreparation.UsualSpeedMs(
            100_000, [(120_000, 18_000), (60_000, 7_200), (20_000, 3_600)], (500_000, 72_000));

        Assert.Equal(180_000.0 / 25_200, speed!.Value, 6);
    }

    [Fact]
    public void UsualSpeedMs_ShouldFallBackToAllRides_WhenNoRecentRideIsLongEnough()
    {
        // 500 000 m / 72 000 s = 6.944444 m/s.
        var speed = EventPreparation.UsualSpeedMs(100_000, [(20_000, 3_600)], (500_000, 72_000));

        Assert.Equal(500_000.0 / 72_000, speed!.Value, 6);
        Assert.Null(EventPreparation.UsualSpeedMs(100_000, [], (0, 0)));
    }

    // The endpoints.

    [Fact]
    public async Task ListEvents_ShouldShowWeekSevenOfTwelveAndSixtyFourPercent_WhenGranfondoBergamoIsPreparedWithAutoTraining()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var member = await NewMemberAsync(api);
        await SwitchedOnAsync(api, (await AddAsync(member.Client, "Granfondo Bergamo", Granfondo, prepare: true)).Id, Prepared);
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            db.TrainingPlans.Add(new TrainingPlan { UserId = member.Id, Goal = "fitter", Days = [1, 3, 6], HoursPerWeek = 5, IsOn = true, UpdatedAt = NoonOf(TwelfthOfDecember) });
            await db.SaveChangesAsync(Ct);
        }

        // Eleven sessions have passed: seven done or easy, two skipped, two missed = 7 / 11 = 63.6, so 64 %. The one
        // today is still ahead and the one tomorrow has not come; neither is counted.
        var days = Enumerable.Range(1, 11).Select(i => TwelfthOfDecember.AddDays(-i * 3)).ToArray();
        await AddSessionsAsync(api, member.Id,
            [.. days.Select((d, i) => (d, i < 5 ? "done" : i < 7 ? "easy" : i < 9 ? "skipped" : "missed")),
             (TwelfthOfDecember, "planned"), (TwelfthOfDecember.AddDays(1), "planned")]);

        var granfondo = Assert.Single(await ListAsync(member.Client));

        Assert.True(granfondo.Prepare);
        Assert.Equal(Prepared, granfondo.PreparationStart);
        Assert.Equal(12, granfondo.PreparationWeeks);
        Assert.Equal(7, granfondo.PreparationWeek);
        Assert.Equal(64, granfondo.ShareDonePercent);
        Assert.Equal("auto", granfondo.ShareDoneSource);
        Assert.True(granfondo.SteersPlan);
    }

    [Fact]
    public async Task ListEvents_ShouldShareHalfTheWeeks_WhenManualWeeklyValueWasMetInOneOfTwoEndedWeeks()
    {
        await using var api = await StartAsync(new DateOnly(2026, 11, 8));
        var member = await NewMemberAsync(api);
        await SwitchedOnAsync(api, (await AddAsync(member.Client, "Granfondo Bergamo", Granfondo, prepare: true)).Id, Prepared);
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            db.Goals.Add(new Goal { Id = Guid.NewGuid(), UserId = member.Id, Period = Periods.Week, Metric = GoalMetrics.Rides, Target = 1, CreatedAt = NoonOf(new DateOnly(2026, 11, 8)) });
            await db.SaveChangesAsync(Ct);
        }

        // One ride on 27 Oct, none in the week of 1 Nov: of the two ended weeks one met "1 ride a week" = 50 %.
        await TestApi.UploadAndWaitAsync(member.Client, Fit(new FitSession(new DateTime(2026, 10, 27, 8, 0, 0, DateTimeKind.Utc), 600)));

        var granfondo = Assert.Single(await ListAsync(member.Client));

        Assert.Equal(3, granfondo.PreparationWeek);
        Assert.Equal(50, granfondo.ShareDonePercent);
        Assert.Equal("manual", granfondo.ShareDoneSource);
    }

    [Fact]
    public async Task ListEvents_ShouldLetOnlyTheNearestPreparedEventSteer_WhenThereAreTwoAndAnUnpreparedOne()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var member = await NewMemberAsync(api);
        await AddAsync(member.Client, "Lake Iseo club tour", new DateOnly(2027, 2, 7), prepare: true);
        await AddAsync(member.Client, "Granfondo Bergamo", Granfondo, prepare: true);
        await AddAsync(member.Client, "Local race", new DateOnly(2026, 12, 20));
        await AddAsync(member.Client, "Last month's race", new DateOnly(2026, 11, 15));

        var events = (await ListAsync(member.Client)).ToDictionary(e => e.Name);

        Assert.True(events["Granfondo Bergamo"].SteersPlan);
        Assert.False(events["Lake Iseo club tour"].SteersPlan);
        Assert.True(events["Lake Iseo club tour"].Prepare);
        Assert.False(events["Local race"].SteersPlan);
        Assert.False(events["Last month's race"].SteersPlan);
        // Switched on today, 12 Dec: 36 days to 17 Jan = 6 weeks rounded up, starting today ("6 weeks to go").
        Assert.Equal((TwelfthOfDecember, 6, 1), (events["Granfondo Bergamo"].PreparationStart, events["Granfondo Bergamo"].PreparationWeeks, events["Granfondo Bergamo"].PreparationWeek));
        Assert.Null(events["Local race"].PreparationStart);
    }

    [Fact]
    public async Task ListEvents_ShouldLetTheLowestIdSteer_WhenTwoPreparedEventsShareADate()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var member = await NewMemberAsync(api);
        await AddAsync(member.Client, "First on the day", Granfondo, prepare: true);
        await AddAsync(member.Client, "Second on the day", Granfondo, prepare: true);

        var events = await ListAsync(member.Client);

        // The one rule (G3): nearest date, then lowest id, so exactly one of the two steers.
        var steering = Assert.Single(events, e => e.SteersPlan);
        Assert.Equal(events.Min(e => e.Id), steering.Id);
    }

    [Fact]
    public async Task AddEvent_ShouldRefuse_WhenPreparingForAnEventThatHasPassed()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var member = await NewMemberAsync(api);

        var response = await member.Client.PostAsJsonAsync("/api/v1/training/events",
            new { Name = "Gone", Date = "2026-12-12", Kind = "race", Prepare = true }, Ct);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Empty(await ListAsync(member.Client));
    }

    [Fact]
    public async Task UpdateEvent_ShouldKeepTheDayItWasSwitchedOn_WhenAPreparedEventIsSavedAgain()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var member = await NewMemberAsync(api);
        var added = await AddAsync(member.Client, "Granfondo Bergamo", Granfondo, prepare: true);
        await SwitchedOnAsync(api, added.Id, Prepared);

        var saved = await member.Client.PutAsJsonAsync($"/api/v1/training/events/{added.Id}",
            new { Name = "Granfondo Bergamo 2027", Date = "2027-01-17", Kind = "sportive", Prepare = true }, Ct);
        var again = await saved.Content.ReadFromJsonAsync<EventResponse>(Ct);
        var off = await member.Client.PutAsJsonAsync($"/api/v1/training/events/{added.Id}",
            new { Name = "Granfondo Bergamo 2027", Date = "2027-01-17", Kind = "sportive", Prepare = false }, Ct);

        Assert.Equal(Prepared, again!.PreparationStart);
        Assert.Equal(7, again.PreparationWeek);
        var switchedOff = await off.Content.ReadFromJsonAsync<EventResponse>(Ct);
        Assert.False(switchedOff!.Prepare);
        Assert.Null(switchedOff.PreparationStart);
        Assert.False(switchedOff.SteersPlan);
    }

    [Fact]
    public async Task AddEvent_ShouldCopyTheRoutesNumbers_WhenARouteIsAttached()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var member = await NewMemberAsync(api);
        var route = await RoutesTestKit.CreateRouteAsync(member.Client, ClimbRequest());

        // The typed distance is ignored once a route is attached.
        var added = await AddAsync(member.Client, "Granfondo Bergamo", Granfondo, routeId: route.Id, distanceM: 5);

        double? longest;
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            longest = (await db.RouteProfiles.SingleAsync(p => p.RouteId == route.Id, Ct)).LongestClimbM;
        }

        Assert.Equal(route.Id, added.RouteId);
        Assert.Equal(route.DistanceM, added.DistanceM);
        Assert.Equal(route.ClimbingM, added.ElevationGainM);
        // The line climbs from end to end, so its longest steady climb is most of its 1.2 km.
        Assert.InRange(longest!.Value, 1_000, 1_300);
        Assert.Equal(longest, added.LongestClimbM);
    }

    [Fact]
    public async Task UpdateEvent_ShouldKeepPreparationRouteAndTime_WhenTheRequestCarriesOnlyTheOldFields()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var member = await NewMemberAsync(api);
        var route = await RoutesTestKit.CreateRouteAsync(member.Client, ClimbRequest());
        var added = await AddAsync(member.Client, "Granfondo Bergamo", Granfondo, prepare: true, routeId: route.Id, expectedTimeS: 21_600);
        await SwitchedOnAsync(api, added.Id, Prepared);

        // What a phone from before this change sends: no prepare, route, removeRoute or expectedTimeS.
        var saved = await member.Client.PutAsJsonAsync($"/api/v1/training/events/{added.Id}", new
        {
            Name = "Granfondo Bergamo 2027",
            Date = "2027-01-17",
            Kind = "sportive",
            DistanceM = 5.0,
            ElevationGainM = 6.0,
            Notes = "Bring the rain jacket",
        }, Ct);

        var kept = (await saved.Content.ReadFromJsonAsync<EventResponse>(Ct))!;
        Assert.Equal("Granfondo Bergamo 2027", kept.Name);
        Assert.True(kept.Prepare);
        Assert.Equal(Prepared, kept.PreparationStart);
        Assert.Equal(route.Id, kept.RouteId);
        Assert.Equal(added.LongestClimbM, kept.LongestClimbM);
        Assert.NotNull(kept.LongestClimbM);
        // The route's own numbers stay; the old phone's typed ones do not replace them.
        Assert.Equal(route.DistanceM, kept.DistanceM);
        Assert.Equal(21_600, kept.ExpectedTimeS);
        Assert.Equal("typed", kept.ExpectedTimeSource);
    }

    [Fact]
    public async Task UpdateEvent_ShouldDetachTheRouteAndClearTheTime_WhenRemoveRouteAndZeroAreSent()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var member = await NewMemberAsync(api);
        var route = await RoutesTestKit.CreateRouteAsync(member.Client, ClimbRequest());
        var added = await AddAsync(member.Client, "Granfondo Bergamo", Granfondo, routeId: route.Id, expectedTimeS: 21_600);

        var saved = await member.Client.PutAsJsonAsync($"/api/v1/training/events/{added.Id}", new
        {
            Name = "Granfondo Bergamo",
            Date = "2027-01-17",
            Kind = "sportive",
            RemoveRoute = true,
            ExpectedTimeS = 0,
            DistanceM = 122_000.0,
            ElevationGainM = 2_140.0,
        }, Ct);

        var detached = (await saved.Content.ReadFromJsonAsync<EventResponse>(Ct))!;
        Assert.Null(detached.RouteId);
        Assert.Null(detached.LongestClimbM);
        Assert.Equal(122_000, detached.DistanceM);
        Assert.Equal(2_140, detached.ElevationGainM);
        Assert.Null(detached.ExpectedTimeS);
    }

    [Fact]
    public async Task AddEvent_ShouldAnswer404_WhenTheRouteIsAnotherRidersPrivateOne()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var owner = await NewMemberAsync(api, "Ada");
        var other = await NewMemberAsync(api, "Grace");
        var route = await RoutesTestKit.CreateRouteAsync(owner.Client, ClimbRequest());

        var response = await other.Client.PostAsJsonAsync("/api/v1/training/events",
            new { Name = "Granfondo Bergamo", Date = "2027-01-17", Kind = "sportive", RouteId = route.Id }, Ct);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
        Assert.Empty(await ListAsync(other.Client));
    }

    [Fact]
    public async Task AddEvent_ShouldAcceptTheRoute_WhenAnotherRiderSharedItWithEveryone()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var owner = await NewMemberAsync(api, "Ada");
        var other = await NewMemberAsync(api, "Grace");
        var route = await RoutesTestKit.CreateRouteAsync(owner.Client, ClimbRequest("everyone"));

        var added = await AddAsync(other.Client, "Granfondo Bergamo", Granfondo, routeId: route.Id);

        Assert.Equal(route.DistanceM, added.DistanceM);
    }

    [Fact]
    public async Task DeleteRoute_ShouldKeepTheEventsNumbers_WhenItsRouteIsDeleted()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var member = await NewMemberAsync(api);
        var route = await RoutesTestKit.CreateRouteAsync(member.Client, ClimbRequest());
        var added = await AddAsync(member.Client, "Granfondo Bergamo", Granfondo, routeId: route.Id);

        (await member.Client.DeleteAsync($"/api/v1/routes/{route.Id}", Ct)).EnsureSuccessStatusCode();

        var kept = Assert.Single(await ListAsync(member.Client));
        Assert.Null(kept.RouteId);
        Assert.Equal(added.DistanceM, kept.DistanceM);
        Assert.Equal(added.ElevationGainM, kept.ElevationGainM);
        Assert.Equal(added.LongestClimbM, kept.LongestClimbM);
    }

    [Fact]
    public async Task ListEvents_ShouldEstimateTheTimeFromTheUsualSpeed_WhenNoTimeWasTyped()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var member = await NewMemberAsync(api);
        // A 10 minute ride at about 8 m/s (4.8 km) five days ago, so it is one of the recent ones.
        await TestApi.UploadAndWaitAsync(member.Client, Fit(new FitSession(new DateTime(2026, 12, 7, 8, 0, 0, DateTimeKind.Utc), 600)));
        await AddAsync(member.Client, "Typed", Granfondo, distanceM: 4_800, expectedTimeS: 1_000);
        await AddAsync(member.Client, "Estimated", Granfondo, distanceM: 4_800);
        await AddAsync(member.Client, "No distance", Granfondo);

        var events = (await ListAsync(member.Client)).ToDictionary(e => e.Name);

        Assert.Equal((1_000.0, "typed"), (events["Typed"].ExpectedTimeS, events["Typed"].ExpectedTimeSource));
        // 4 800 m at the ride's own 8 m/s is 600 s; the file's distance is measured, so it is approximate.
        Assert.InRange(events["Estimated"].ExpectedTimeS!.Value, 580, 620);
        Assert.Equal("usual_speed", events["Estimated"].ExpectedTimeSource);
        Assert.Null(events["No distance"].ExpectedTimeS);
    }

    /// <summary>
    /// G5. A 5 h event: 0.85 x 5 = 4.25 h, so one ride over 4 h (240 min), and 1.75 x 4 = 7 h a week (420 min). An 8 h 30
    /// event: 0.85 x 8.5 = 7.225, so 7 h (420 min), and 1.75 x 7 = 12.25, so 13 h a week (780 min).
    /// </summary>
    [Theory]
    [InlineData(18_000, 420, 240)]
    [InlineData(30_600, 780, 420)]
    public void Aim_ShouldRoundTheLongRideDownAndTheWeekUp_WhenTheEventHasAnExpectedTime(
        double expectedTimeS, int weeklyMinutes, int longRideMinutes) =>
        Assert.Equal((weeklyMinutes, longRideMinutes), EventPreparation.Aim(expectedTimeS));

    [Theory]
    [InlineData(null)]
    [InlineData(4_000.0)]
    public void Aim_ShouldBeNull_WhenThereIsNoWholeHourToAimAt(double? expectedTimeS) =>
        Assert.Null(EventPreparation.Aim(expectedTimeS));

    [Fact]
    public async Task ListEvents_ShouldCarryTheAim_WhenAPreparedEventHasATimeAndNotOtherwise()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var member = await NewMemberAsync(api);
        await AddAsync(member.Client, "Prepared", Granfondo, prepare: true, expectedTimeS: 18_000);
        await AddAsync(member.Client, "Not prepared", Granfondo, expectedTimeS: 18_000);

        var events = (await ListAsync(member.Client)).ToDictionary(e => e.Name);

        Assert.Equal((420, 240), (events["Prepared"].AimWeeklyMinutes, events["Prepared"].AimLongRideMinutes));
        Assert.Null(events["Not prepared"].AimWeeklyMinutes);
        Assert.Null(events["Not prepared"].AimLongRideMinutes);
    }

    [Fact]
    public async Task ListEvents_ShouldNotEstimateTheTime_WhenTheRiderHasNoRides()
    {
        await using var api = await StartAsync(TwelfthOfDecember);
        var member = await NewMemberAsync(api);
        await AddAsync(member.Client, "Granfondo Bergamo", Granfondo, distanceM: 122_000);

        var granfondo = Assert.Single(await ListAsync(member.Client));

        Assert.Null(granfondo.ExpectedTimeS);
        Assert.Null(granfondo.ExpectedTimeSource);
    }

    [Fact]
    public async Task AccountExport_ShouldContainThePreparationAndTheRoute_WhenAnEventHasThem()
    {
        // The export link is checked against the real clock, so the server's must be near it.
        var now = DateTimeOffset.UtcNow;
        await using var api = await StartAsync(now);
        var member = await NewMemberAsync(api);
        var route = await RoutesTestKit.CreateRouteAsync(member.Client, ClimbRequest());
        await AddAsync(member.Client, "Granfondo Bergamo", DateOnly.FromDateTime(now.UtcDateTime).AddDays(40), prepare: true, routeId: route.Id, expectedTimeS: 21_600);

        var link = (await (await member.Client.PostAsync("/api/v1/accounts/me/export-link", null, Ct))
            .Content.ReadFromJsonAsync<ExportLinkResponse>(Ct))!.Path;
        var download = await api.CreateClient().GetAsync(link, Ct);
        download.EnsureSuccessStatusCode();

        using var zip = new ZipArchive(await download.Content.ReadAsStreamAsync(Ct), ZipArchiveMode.Read);
        using var stream = zip.GetEntry("events.json")!.Open();
        using var document = await JsonDocument.ParseAsync(stream, cancellationToken: Ct);
        var row = Assert.Single(document.RootElement.EnumerateArray());
        Assert.True(row.GetProperty("prepare").GetBoolean());
        Assert.Equal(DateOnly.FromDateTime(now.UtcDateTime).ToString("yyyy-MM-dd"), row.GetProperty("prepareStartedOn").GetString());
        Assert.Equal(route.Id, row.GetProperty("routeId").GetGuid());
        Assert.Equal(21_600, row.GetProperty("expectedTimeS").GetDouble());
        Assert.True(row.GetProperty("longestClimbM").GetDouble() > 1_000);
    }
}
