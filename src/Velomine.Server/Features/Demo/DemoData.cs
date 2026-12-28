using System.Globalization;
using System.IO.Compression;
using System.Reflection;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Analytics;
using Velomine.Server.Features.Clubs;
using Velomine.Server.Features.Notifications;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Rides.Ingestion;
using Velomine.Server.Features.Routes;
using Velomine.Server.Features.Sharing;
using Velomine.Server.Features.Training;
using Velomine.Server.Features.Wellbeing;

namespace Velomine.Server.Features.Demo;

public sealed record DemoAccount(string Email, string DisplayName, string ClubRole);

/// <summary>
/// The demo's accounts, club and example data. A reset deletes them with everything their visitors added and makes
/// them again, so the rides are always recent and nobody finds what the last visitor left behind.
/// </summary>
public sealed class DemoData(
    VelomineDbContext db,
    UserManager<User> users,
    AccountDeletion deletion,
    RideFileStore files,
    RideReparseService reparse,
    SetHeartRateValue setHeartRate,
    TimeProvider time)
{
    /// <summary>Public on purpose: the presentation site prints it.</summary>
    public const string Password = "Velomine-demo-1";

    public const string ClubName = "Velo Club Demo";

    public const string SeedResource = "Velomine.Server.Features.Demo.demo-seed.sql";

    public static readonly IReadOnlyList<DemoAccount> Accounts =
    [
        new("demo-admin@velomine.eu", "Giulia Rossi", ClubRoles.Owner),
        new("demo-coach@velomine.eu", "Marco Bianchi", ClubRoles.Coach),
        new("demo-rider@velomine.eu", "Luca Ferri", ClubRoles.Member),
        // No power meter, a heart-rate strap: the effort score comes from heart rate.
        new("demo-heart-rate@velomine.eu", "Sara Conti", ClubRoles.Member),
        // No power meter and no strap: the watts are estimated from speed, slope and weight, and the load is the feel score.
        new("demo-no-sensors@velomine.eu", "Davide Serra", ClubRoles.Member),
    ];

    /// <summary>When the demo data was last made: the demo club is made again by every reset.</summary>
    public Task<DateTimeOffset?> LastResetAsync(CancellationToken ct) =>
        db.Clubs.AsNoTracking().OrderBy(c => c.CreatedAt).Select(c => (DateTimeOffset?)c.CreatedAt).FirstOrDefaultAsync(ct);

    /// <summary>Deletes the demo's club, accounts and everything they own, then makes them again with fresh example data.</summary>
    public async Task ResetAsync(CancellationToken ct)
    {
        // The club first: the only owner of a club with other members cannot be deleted.
        await db.Clubs.ExecuteDeleteAsync(ct);
        var adminIds = (await users.GetUsersInRoleAsync(Roles.Admin)).Select(a => a.Id).ToList();
        foreach (var id in await db.Users.Where(u => !adminIds.Contains(u.Id)).Select(u => u.Id).ToListAsync(ct))
            await deletion.DeleteAsync(id, ct);
        db.ChangeTracker.Clear();

        var now = time.GetUtcNow();
        var club = new Club
        {
            Id = Guid.NewGuid(),
            Name = ClubName,
            JoinCode = await JoinCodes.UniqueAsync(db, ct),
            CreatedAt = now,
        };
        for (var i = 0; i < Accounts.Count; i++)
        {
            var account = Accounts[i];
            var user = new User
            {
                UserName = account.Email,
                Email = account.Email,
                EmailConfirmed = true,
                DisplayName = account.DisplayName,
                IsApproved = true,
                CreatedAt = now,
                // The demo shares its accounts, so they start on the full layout every night.
                RiderMode = RiderModes.Training,
            };
            var created = await users.CreateAsync(user, Password);
            if (!created.Succeeded)
                throw new InvalidOperationException("Could not create a demo account: " + string.Join("; ", created.Errors.Select(e => e.Description)));
            await users.AddToRoleAsync(user, Roles.Member);
            if (i == 0) club.CreatedBy = user.Id;
            club.Memberships.Add(new ClubMembership
            {
                Id = Guid.NewGuid(),
                UserId = user.Id,
                Role = account.ClubRole,
                JoinedAt = now.AddSeconds(i), // the seed numbers the members in the order they joined
            });
        }

        db.Clubs.Add(club);
        await db.SaveChangesAsync(ct);
        await SeedAsync(ct);
        // The script has just written the profiles in the database, and the tracked accounts predate it.
        db.ChangeTracker.Clear();
        // Measured as saving a route does: without a profile a route is not in the search.
        foreach (var route in await db.Routes.Include(r => r.Line).ToListAsync(ct))
            await RouteProfiles.MeasureAsync(db, route, time, ct);
        await SeedRideFeelAsync(await SeedRidesAsync(ct), ct);
        await SeedTrainingAsync(ct);
    }

    /// <summary>Runs the bundled script, which fills the demo club with profiles, bikes and everything but the rides.</summary>
    private async Task SeedAsync(CancellationToken ct)
    {
        await using var resource = Assembly.GetExecutingAssembly().GetManifestResourceStream(SeedResource)
            ?? throw new InvalidOperationException("The demo seed is missing from the build.");
        using var reader = new StreamReader(resource);
        var sql = await reader.ReadToEndAsync(ct);

        var connection = db.Database.GetDbConnection();
        await db.Database.OpenConnectionAsync(ct);
        try
        {
            // One transaction: the script's working tables are dropped at commit, and a failure leaves no half demo.
            await using var transaction = await connection.BeginTransactionAsync(ct);
            // The script reads the server's clock from here, so its days are the ones the rides are moved to.
            await using (var clock = connection.CreateCommand())
            {
                clock.Transaction = transaction;
                clock.CommandText = "SELECT set_config('velomine.now', @now, true)";
                var now = clock.CreateParameter();
                now.ParameterName = "now";
                now.Value = time.GetUtcNow().ToString("O", CultureInfo.InvariantCulture);
                clock.Parameters.Add(now);
                await clock.ExecuteNonQueryAsync(ct);
            }

            await using var command = connection.CreateCommand();
            command.Transaction = transaction;
            command.CommandText = sql;
            command.CommandTimeout = 600;
            await command.ExecuteNonQueryAsync(ct);
            await transaction.CommitAsync(ct);
        }
        finally
        {
            await db.Database.CloseConnectionAsync();
        }
    }

    /// <summary>
    /// The demo rider's auto training, on with a week in progress. A session is stored as the recipe and the day's
    /// minutes, exactly as the planner stores one: its block percentages are <see cref="SessionPlan"/>'s, its planned
    /// effort is worked out from those when the week is read, and a done session's score is
    /// <see cref="SessionScore"/>'s from the ride recorded on its day. Nothing here is a second copy of a
    /// number the code produces.
    /// </summary>
    private async Task SeedTrainingAsync(CancellationToken ct)
    {
        var rider = await db.Users.AsNoTracking().FirstAsync(u => u.Email == Accounts[2].Email, ct);
        var clock = MemberClock.For(rider.TimeZone, rider.FirstDayOfWeek, time);
        var today = clock.Today;
        // The goal is the one the rider's own rides suggest, so the reason the Training page shows is that goal's.
        var goal = TrainingGoalSuggestion.For(await TrainingGoalSuggestion.ReadAsync(db, rider.Id, clock, null, ct)).Goal;
        var week = DemoTrainingWeek.For(today, clock.FirstDayOfWeek, goal);

        var rides = await db.Rides.AsNoTracking()
            .Where(r => r.UserId == rider.Id && r.StartTime != null)
            .Select(r => new { r.Id, r.StartTime, r.UtcOffsetMinutes })
            .ToListAsync(ct);
        var rideOn = rides
            .GroupBy(r => clock.LocalDateOf(r.StartTime!.Value, r.UtcOffsetMinutes))
            .ToDictionary(group => group.Key, group => group.OrderByDescending(r => r.StartTime).First().Id);

        db.TrainingPlans.Add(new TrainingPlan
        {
            UserId = rider.Id,
            Goal = goal,
            Days = week.Days,
            HoursPerWeek = week.HoursPerWeek,
            LongRideDay = week.LongRideDay,
            // The seeded week is what the next visitor finds: the sweep plans again on the first local midnight after it,
            // and the 07:00 reminder is still to come.
            LastPlannedFor = today,
            IsOn = true,
            UpdatedAt = time.GetUtcNow(),
        });

        foreach (var day in week.Sessions)
        {
            var (recipe, blocks) = SessionPlan.For(Recipes.ByCode(day.Recipe), day.Minutes);
            var ridden = rideOn.TryGetValue(day.LocalDate, out var rideId);
            var past = day.LocalDate < today;
            db.TrainingSessions.Add(new TrainingSession
            {
                Id = Guid.NewGuid(),
                UserId = rider.Id,
                LocalDate = day.LocalDate,
                Recipe = recipe.Code,
                Minutes = day.Minutes,
                BlockPercents = SessionPlan.Percents(blocks),
                State = !past ? TrainingSessionStates.Planned
                    : !ridden ? TrainingSessionStates.Skipped
                    : TrainingSessionStates.Done,
                SkipReason = past && !ridden ? TrainingSkipReasons.Ill : null,
                RideId = past && ridden ? rideId : null,
                CreatedAt = time.GetUtcNow(),
            });
        }

        await db.SaveChangesAsync(ct);
    }

    /// <summary>
    /// The members' rides, from <see cref="DemoRides"/>, stored the way an upload is: the original file as a gzipped
    /// TCX, and a row that says only whose ride it is, when, and on which bike. Every number on it then comes from
    /// reading that file with the current formulas (<see cref="RideReparseService"/>, the same reader a parser change
    /// runs), so nothing here can disagree with what an upload of the same file would show. The strap's rides teach the
    /// member's heart-rate numbers as uploads do, and every ride is read with what they add up to. Returns how hard each
    /// ride felt, for <see cref="SeedRideFeelAsync"/>.
    /// </summary>
    private async Task<Dictionary<Guid, int>> SeedRidesAsync(CancellationToken ct)
    {
        var felt = new Dictionary<Guid, int>();
        for (var i = 0; i < Accounts.Count; i++)
        {
            var member = i + 1;
            var user = await db.Users.FirstAsync(u => u.Email == Accounts[i].Email, ct);
            var bikes = await db.Bikes.AsNoTracking().Where(b => b.UserId == user.Id).ToListAsync(ct);
            var clock = MemberClock.For(user.TimeZone, user.FirstDayOfWeek, time);
            var ridden = new List<(Ride Ride, DemoRide Plan)>();
            foreach (var plan in DemoRides.For(member, clock))
            {
                // Members 4 and 5 ride without a power meter, 5 without a strap or a cadence sensor either. Home is
                // where the script puts the first two members' privacy zones.
                var recording = DemoRides.Record(plan, powerMeter: member <= 3, strap: member <= 4, 41.995 + member * 0.002, 2.800);
                using var buffer = new MemoryStream();
                await using (var gzip = new GZipStream(buffer, CompressionLevel.Fastest, leaveOpen: true))
                    DemoRides.WriteTcx(gzip, plan.Start, recording);
                buffer.Position = 0;
                var sha = await files.SaveAsync(buffer, ct);
                var ride = new Ride
                {
                    Id = Guid.CreateVersion7(),
                    UserId = user.Id,
                    Status = RideStatus.Ready,
                    FileSha256 = sha,
                    FileName = $"{plan.Start.ToOffset(TimeSpan.FromMinutes(plan.UtcOffsetMinutes)):yyyy-MM-dd-HH-mm-ss}.tcx.gz",
                    DedupKey = $"file:{sha}:{plan.Start.ToUnixTimeSeconds()}",
                    UploadedAt = plan.Start.AddSeconds(recording.Samples[^1].T + 119),
                    StartTime = plan.Start,
                    UtcOffsetMinutes = plan.UtcOffsetMinutes,
                    Device = member % 2 == 1 ? "Garmin Edge 840" : "Wahoo ELEMNT ROAM",
                    Discipline = plan.Discipline,
                    Assist = Assists.None,
                    Environment = plan.Environment,
                    Description = plan.Environment == Rides.Environments.Indoor
                        ? "A real ride from GoldenCheetah OpenData (CC0), moved to a recent day."
                        : "A real ride from GoldenCheetah OpenData (CC0), moved to a recent day. The data is real; the route on the map is a mock-up, because the published data has no positions.",
                    BikeId = bikes.FirstOrDefault(b => b.Kind == plan.BikeKind)?.Id,
                    Quiet = true, // no notification for each heart-rate number the ride moves
                };
                db.Rides.Add(ride);
                ridden.Add((ride, plan));
                (ride.HeartRateNote, ride.HeartRateThresholdNote) = await HeartRateDetection.AddAsync(
                    db, time, clock, user, ride, recording.Samples, [], setHeartRate, ct);
                ride.HeartRateNote ??= ride.HeartRateThresholdNote;
                await db.SaveChangesAsync(ct); // the next change of a number is ordered after this one
            }

            var (max, threshold) = HeartRates.For(user, time);
            foreach (var (ride, plan) in ridden)
            {
                ride.StampRead(user.FtpW, max?.Bpm, threshold?.Bpm);
                ride.ParserVersion = 0; // not read yet: the reader below reads it
                felt[ride.Id] = Rpe(plan.Samples, max?.Bpm ?? 185);
            }

            await db.SaveChangesAsync(ct);
        }

        await reparse.RunAsync(ct);
        return felt;
    }

    /// <summary>
    /// How hard a ride felt, from the rider's real average heart rate as a share of their maximum (the strap was there
    /// even when the member's demo profile has none), or 5 when the ride had no heart rate.
    /// </summary>
    private static int Rpe(IReadOnlyList<Sample> samples, int maxHeartRate) =>
        (samples.Select(s => s.HeartRate).OfType<short>().Select(bpm => (double)bpm).DefaultIfEmpty(double.NaN).Average() / maxHeartRate) switch
        {
            double.NaN => 5,
            < 0.65 => 3,
            < 0.72 => 4,
            < 0.78 => 5,
            < 0.84 => 7,
            _ => 8,
        };

    /// <summary>
    /// What the members said about their newest rides, and the "ride ready" notifications of the two newest, the newer
    /// one unread, and the club owner's look at each athlete's newest ride. The RPE follows the ride's heart rate, so the coach view and readiness get believable ones.
    /// </summary>
    private async Task SeedRideFeelAsync(Dictionary<Guid, int> felt, CancellationToken ct)
    {
        var rides = await db.Rides.AsNoTracking()
            .Where(r => r.StartTime != null)
            .Select(r => new { r.Id, r.UserId, r.UtcOffsetMinutes, r.UploadedAt, StartTime = r.StartTime!.Value })
            .ToListAsync(ct);
        var club = await db.Clubs.AsNoTracking().SingleAsync(ct);
        foreach (var mine in rides.GroupBy(r => r.UserId))
        {
            var newest = mine.OrderByDescending(r => r.StartTime).Take(3).ToList();
            for (var n = 0; n < newest.Count; n++)
            {
                var ride = newest[n];
                db.RideFeels.Add(new RideFeel
                {
                    RideId = ride.Id,
                    Rpe = felt[ride.Id],
                    Notes = n == 0 ? "Legs felt good." : null,
                    UpdatedAt = ride.StartTime.AddHours(3),
                });
                if (n == 0 && ride.UserId != club.CreatedBy)
                    db.ShareViews.Add(new ShareView
                    {
                        Id = Guid.NewGuid(),
                        MemberId = ride.UserId,
                        ClubId = club.Id,
                        ViewerId = club.CreatedBy,
                        ViewerName = Accounts[0].DisplayName,
                        What = "ride",
                        RideId = ride.Id,
                        At = ride.UploadedAt.AddHours(1),
                    });
                if (n < 2)
                    db.Notifications.Add(new Notification
                    {
                        Id = Guid.NewGuid(),
                        UserId = ride.UserId,
                        Type = NotificationTypes.RideReady,
                        Subject = Notify.ReadySubject(null, ride.StartTime, ride.UtcOffsetMinutes),
                        RideId = ride.Id,
                        CreatedAt = ride.UploadedAt,
                        ReadAt = n == 1 ? ride.UploadedAt.AddHours(1) : null,
                    });
            }
        }

        await db.SaveChangesAsync(ct);
    }
}
