using System.IO.Compression;
using System.Text;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Analytics;
using Velomine.Server.Features.Bikes;
using Velomine.Server.Features.Clubs;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Rides.Ingestion;
using Velomine.Server.Features.Sharing;
using Velomine.Server.Features.Training;
using Velomine.Server.Features.Routes;

namespace Velomine.Server.Features.Accounts;

/// <summary>
/// Everything a member owns, as one ZIP: their details, bikes and parts, goals, notifications and rides as JSON, and every
/// original ride file exactly as it was uploaded (FIT, GPX or TCX), which also holds all the recorded samples.
/// Nothing that is not the member's own data goes in (no password hash, no security stamp, nobody else's data).
/// </summary>
public sealed class AccountExport(VelomineDbContext db, RideFileStore files)
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web) { WriteIndented = true };

    public async Task WriteAsync(Guid userId, Stream output, TimeProvider time, CancellationToken ct)
    {
        var user = await db.Users.AsNoTracking().FirstAsync(u => u.Id == userId, ct);
        var bikes = await db.Bikes.AsNoTracking().Include(b => b.Components).Where(b => b.UserId == userId).OrderBy(b => b.CreatedAt).ToListAsync(ct);
        var bikeIds = bikes.Select(b => b.Id).ToList();
        var reminders = await db.MaintenanceReminders.AsNoTracking().Where(r => bikeIds.Contains(r.BikeId)).OrderBy(r => r.CreatedAt).ToListAsync(ct);
        var serviceEntries = await db.ServiceEntries.AsNoTracking().Where(e => bikeIds.Contains(e.BikeId)).OrderBy(e => e.Date).ThenBy(e => e.Id).ToListAsync(ct);
        var rides = await db.Rides.AsNoTracking().Where(r => r.UserId == userId).OrderBy(r => r.StartTime).ThenBy(r => r.UploadedAt).ToListAsync(ct);
        var goals = await db.Set<Goal>().AsNoTracking().Where(g => g.UserId == userId).OrderBy(g => g.CreatedAt).ToListAsync(ct);
        var notifications = await db.Notifications.AsNoTracking().Where(n => n.UserId == userId).OrderBy(n => n.CreatedAt).ToListAsync(ct);
        var imports = await db.RideImports.AsNoTracking().Where(i => i.UserId == userId).OrderBy(i => i.CreatedAt).ToListAsync(ct);
        var connections = await db.ServiceConnections.AsNoTracking().Where(c => c.UserId == userId).OrderBy(c => c.ConnectedAt).ToListAsync(ct);
        var checkIns = await db.DailyCheckIns.AsNoTracking()
            .Where(c => c.UserId == userId).OrderBy(c => c.LocalDate).ToListAsync(ct);
        var feels = await (
                from f in db.RideFeels.AsNoTracking()
                join r in db.Rides.AsNoTracking() on f.RideId equals r.Id
                where r.UserId == userId
                orderby r.StartTime
                select new { f.RideId, f.Rpe, f.Notes, f.UpdatedAt })
            .ToListAsync(ct);
        var privacy = await db.PrivacySettings.AsNoTracking().FirstOrDefaultAsync(s => s.UserId == userId, ct);
        var zones = await db.PrivacyZones.AsNoTracking().Where(z => z.UserId == userId).OrderBy(z => z.CreatedAt).ToListAsync(ct);
        var grants = await db.ShareGrants.AsNoTracking().Where(g => g.MemberId == userId).OrderBy(g => g.DataType).ToListAsync(ct);
        var views = await db.ShareViews.AsNoTracking().Where(v => v.MemberId == userId).OrderBy(v => v.At).ToListAsync(ct);
        var templates = await db.BikeTemplates.AsNoTracking().Include(t => t.Parts)
            .Where(t => t.UserId == userId).OrderBy(t => t.CreatedAt).ToListAsync(ct);
        var memberships = await db.ClubMemberships.AsNoTracking().Include(m => m.Club)
            .Where(m => m.UserId == userId).OrderBy(m => m.JoinedAt).ToListAsync(ct);
        var joinRequest = await db.ClubJoinRequests.AsNoTracking().Include(r => r.Club)
            .FirstOrDefaultAsync(r => r.UserId == userId, ct);
        var routes = await db.Routes.AsNoTracking().Include(r => r.Line).Where(r => r.UserId == userId).OrderBy(r => r.CreatedAt).ToListAsync(ct);
        var riderBlocks = await db.RiderBlocks.AsNoTracking().Where(b => b.BlockerId == userId).OrderBy(b => b.CreatedAt)
            .Select(b => new { b.BlockedId, b.Blocked.DisplayName, b.CreatedAt }).ToListAsync(ct);
        var riderReports = await db.RiderReports.AsNoTracking().Where(r => r.ReporterId == userId).OrderBy(r => r.CreatedAt).ToListAsync(ct);
        var routeReports = await db.RouteReports.AsNoTracking().Where(r => r.ReporterId == userId).OrderBy(r => r.CreatedAt).ToListAsync(ct);
        var routePicks = await db.RoutePicks.AsNoTracking().Where(p => p.UserId == userId).OrderBy(p => p.PickedAt).ToListAsync(ct);
        var signUps = await db.RideSignUps.AsNoTracking()
            .Where(s => s.UserId == userId)
            .OrderBy(s => s.CreatedAt)
            .Select(s => new { s.PlannedRide.Title, s.PlannedRide.StartsAt, s.CreatedAt })
            .ToListAsync(ct);
        var licences = await db.SupporterLicences.AsNoTracking()
            .Where(l => l.UserId == userId || db.ClubMemberships.Any(m => m.UserId == userId && m.ClubId == l.ClubId))
            .OrderBy(l => l.ActivatedAt)
            .ToListAsync(ct);
        var ftpHistory = await db.FtpHistory.AsNoTracking()
            .Where(h => h.UserId == userId).OrderBy(h => h.SetAt).ToListAsync(ct);
        var ftpSuggestions = await db.FtpSuggestions.AsNoTracking()
            .Where(s => s.UserId == userId).OrderBy(s => s.CreatedAt).ToListAsync(ct);
        var heartRateSuggestions = await db.HeartRateSuggestions.AsNoTracking()
            .Where(s => s.UserId == userId).OrderBy(s => s.CreatedAt).ToListAsync(ct);
        var heartRateHistory = await db.HeartRateHistory.AsNoTracking()
            .Where(h => h.UserId == userId).OrderBy(h => h.SetAt).ThenBy(h => h.Sequence).ToListAsync(ct);
        var events = await db.Events.AsNoTracking()
            .Where(e => e.UserId == userId).OrderBy(e => e.Date).ThenBy(e => e.Id).ToListAsync(ct);
        var longTermGoals = await db.LongTermGoals.AsNoTracking()
            .Where(g => g.UserId == userId).OrderBy(g => g.CreatedAt).ToListAsync(ct);
        var trainingPlan = await db.TrainingPlans.AsNoTracking().FirstOrDefaultAsync(p => p.UserId == userId, ct);
        var trainingSessions = await db.TrainingSessions.AsNoTracking()
            .Where(s => s.UserId == userId).OrderBy(s => s.LocalDate).ThenBy(s => s.Id).ToListAsync(ct);
        var results = await SessionScore.ForAsync(db, trainingSessions, user, time, ct);

        using var zip = new ZipArchive(output, ZipArchiveMode.Create, leaveOpen: true);

        // Each original file once, named by what it was: two rides read from one file share it.
        var fileNames = new Dictionary<string, string>();
        foreach (var ride in rides)
        {
            if (fileNames.ContainsKey(ride.FileSha256)) continue;
            await using var source = files.OpenRead(ride.FileSha256);
            if (source is null) continue; // lost from disk: the ride's row says so below
            var entryName = $"files/{ride.FileSha256[..12]}-{SafeName(ride.FileName)}";
            var entry = zip.CreateEntry(entryName, CompressionLevel.Optimal);
            await using var target = entry.Open();
            await source.CopyToAsync(target, ct);
            fileNames[ride.FileSha256] = entryName;
        }

        var heartRates = HeartRates.For(user, time);
        await AddJsonAsync(zip, "profile.json", new
        {
            user.Email,
            user.DisplayName,
            user.CreatedAt,
            user.FtpW,
            // The critical power and W′ the rider set; null where the fit from the power curve applies.
            user.CriticalPowerW,
            user.WPrimeJ,
            user.CriticalPowerSetAt,
            user.WeightKg,
            user.BirthYear,
            // Both numbers in use, with where each came from and the ride that measured it, so the export says what
            // the zones used. Written out one by one: a tuple's fields are not serialized at all.
            HeartRate = new { Max = heartRates.Max, Threshold = heartRates.Threshold },
            // The rider's own zone bounds, as fractions of the reference; null where the standard bounds apply.
            ZoneBounds = new
            {
                Power = user.PowerZoneBounds,
                HeartRateMax = user.HeartRateMaxZoneBounds,
                HeartRateThreshold = user.HeartRateThresholdZoneBounds,
            },
            user.Language,
            user.Units,
            user.RiderMode,
            user.TimeZone,
            FirstDayOfWeek = WeekDays.Name(user.FirstDayOfWeek),
            user.EmailNotifications,
            user.EmailAccountNotifications,
            user.EmailTrainingNotifications,
            user.SoloTrialEndsAt,
            TelemetryConsentAt = user.TelemetryConsentAt,
            TelemetryConsentVersion = user.TelemetryConsentVersion,
            user.TelemetryCrash,
            user.TelemetryUsage,
            user.TermsAcceptedAt,
            user.TermsVersion,
            user.HealthConsentAt,
            user.HealthConsentVersion,
        }, ct);
        await AddJsonAsync(zip, "bikes.json", bikes.Select(b => new
        {
            b.Id,
            b.Name,
            b.Brand,
            b.Model,
            b.ModelYear,
            b.BuildSpec,
            b.FrameSize,
            b.Kind,
            b.WheelCircumferenceMm,
            b.WeightKg,
            b.InitialDistanceM,
            b.PurchasedOn,
            b.IsDefault,
            b.IsActive,
            b.CreatedAt,
            Components = b.Components.OrderBy(c => c.InstalledOn).Select(c => new
            {
                c.Id,
                c.Type,
                c.Brand,
                c.Model,
                c.InstalledOn,
                c.RemovedOn,
                c.ExpectedDistanceM,
                c.ExpectedHours,
                c.ExpectedMonths,
            }),
            MaintenanceReminders = reminders.Where(r => r.BikeId == b.Id).Select(r => new
            {
                r.Id,
                r.Name,
                r.IntervalDistanceM,
                r.IntervalHours,
                r.IntervalMonths,
                r.LastDoneOn,
                r.IsPaused,
                r.CreatedAt,
            }),
            ServiceLog = serviceEntries.Where(e => e.BikeId == b.Id).Select(e => new
            {
                e.Id,
                e.Date,
                e.Title,
                e.Notes,
                e.Place,
                e.CostAmount,
                e.CostCurrency,
                e.ComponentId,
                e.ReminderId,
                e.Origin,
            }),
        }), ct);
        await AddJsonAsync(zip, "rides.json", rides.Select(r => new
        {
            Ride = RideResponse.From(r),
            // The threshold the stored heart-rate effort came from, so the export says what it was read with.
            r.LoadThresholdHeartRate,
            // The watts estimated from speed and slope, and the load they gave, which the API does not serve.
            r.EstimatedNormalizedPowerW,
            r.EstimatedTss,
            // Where the original file is in this ZIP; null when the file was not on disk.
            File = fileNames.GetValueOrDefault(r.FileSha256),
            r.FileSha256,
            // The route the activity was started from with "Ride this"; null for any other activity or once it is deleted.
            r.FollowedRouteId,
        }), ct);
        await AddJsonAsync(zip, "goals.json", goals.Select(g => new { g.Id, g.Period, g.Metric, g.Target, g.CreatedAt }), ct);
        await AddJsonAsync(zip, "ftp-history.json", ftpHistory.Select(h => new { h.Watts, h.SetAt, h.Source, h.RideId }), ct);
        await AddJsonAsync(zip, "heart-rate-history.json", heartRateHistory.Select(h => new { h.Kind, h.Bpm, h.SetAt, h.Source, h.RideId }), ct);
        await AddJsonAsync(zip, "ftp-suggestions.json", ftpSuggestions.Select(s => new
        {
            s.RideId,
            s.Watts,
            s.Method,
            s.EffortWatts,
            s.CreatedAt,
            s.Status,
        }), ct);
        await AddJsonAsync(zip, "heart-rate-suggestions.json", heartRateSuggestions.Select(s => new
        {
            s.RideId,
            s.Kind,
            s.Bpm,
            s.CreatedAt,
            s.Status,
        }), ct);
        await AddJsonAsync(zip, "notifications.json", notifications.Select(n => new { n.Id, n.Type, n.Subject, n.CreatedAt, n.ReadAt }), ct);
        await AddJsonAsync(zip, "events.json", events.Select(e => new
        {
            e.Id,
            e.Name,
            Date = e.Date.ToString("yyyy-MM-dd"),
            e.Kind,
            e.DistanceM,
            e.ElevationGainM,
            e.Notes,
            e.RideId,
            e.CreatedAt,
            e.Prepare,
            PrepareStartedOn = e.PrepareStartedOn?.ToString("yyyy-MM-dd"),
            e.RouteId,
            e.LongestClimbM,
            e.ExpectedTimeS,
        }), ct);
        await AddJsonAsync(zip, "long-term-goals.json", longTermGoals.Select(g => new { g.Id, g.Kind, g.Measure, g.StartValue, g.TargetValue, g.CreatedAt }), ct);
        // The session score is computed from the ride that was the session and never stored (docs/training-models.md,
        // L8), so the export works it out here exactly as the app's session page does.
        await AddJsonAsync(zip, "training-plan.json", new
        {
            Plan = trainingPlan is null ? null : new
            {
                Goal = trainingPlan.Goal,
                Days = trainingPlan.Days.Select(d => WeekDays.Name((DayOfWeek)d)),
                trainingPlan.HoursPerWeek,
                LongRideDay = trainingPlan.LongRideDay is { } day ? WeekDays.Name((DayOfWeek)day) : null,
                trainingPlan.LastPlannedFor,
                trainingPlan.GoalSetOn,
                trainingPlan.IsOn,
                // The weeks the planner made lighter, and the ride files the rider said were not the session it asked
                // about, kept so the same file is never asked about twice.
                trainingPlan.LighterWeeks,
                trainingPlan.DeclinedFileHashes,
                trainingPlan.UpdatedAt,
            },
            Sessions = trainingSessions.Select(s => new
            {
                s.Id,
                s.LocalDate,
                s.Recipe,
                s.Minutes,
                s.BlockPercents,
                s.State,
                s.SkipReason,
                s.RideId,
                // The ride the rider is being asked about ("Was this your Thursday strong and steady?").
                s.QuestionRideId,
                // Why the day was made easy, where the hard session went, and the recipe it rode before, so the
                // export says what the plan did as well as what it holds.
                s.EasyReason,
                s.EasyMovedTo,
                s.MovedFrom,
                s.OriginalRecipe,
                Score = results.GetValueOrDefault(s.Id)?.Score,
                s.CreatedAt,
            }),
        }, ct);
        await AddJsonAsync(zip, "imports.json", imports.Select(i => new
        {
            i.Id,
            i.Source,
            i.FileName,
            Status = i.Status.ToString().ToLowerInvariant(),
            i.Total,
            i.Error,
            i.CreatedAt,
            i.FinishedAt,
        }), ct);
        // The tokens stay out: they are keys to the rider's account at the service, not data about the rider.
        await AddJsonAsync(zip, "connections.json", connections.Select(c => new { c.Service, c.ExternalUserId, c.ConnectedAt, c.LastSyncAt }), ct);
        await AddJsonAsync(zip, "wellbeing.json", new
        {
            ConsentAt = user.WellbeingConsentAt,
            ConsentVersion = user.WellbeingConsentVersion,
            CheckIns = checkIns.Select(c => new
            {
                c.Id,
                Date = c.LocalDate.ToString("yyyy-MM-dd"),
                c.Fatigue,
                c.Soreness,
                c.Mood,
                c.Stress,
                c.Motivation,
                c.Sleep,
                c.CreatedAt,
                c.UpdatedAt,
            }),
            RideFeel = feels.Select(f => new { f.RideId, f.Rpe, f.Notes, f.UpdatedAt }),
        }, ct);
        await AddJsonAsync(zip, "privacy.json", new
        {
            HideHeartRate = privacy?.HideHeartRate ?? false,
            HidePower = privacy?.HidePower ?? false,
            HideCadence = privacy?.HideCadence ?? false,
            HideSpeed = privacy?.HideSpeed ?? false,
            HideElevation = privacy?.HideElevation ?? false,
            HideTemperature = privacy?.HideTemperature ?? false,
            TrimStartM = privacy?.TrimStartM ?? 0,
            TrimEndM = privacy?.TrimEndM ?? 0,
            Zones = zones.Select(z => new { z.Name, z.Latitude, z.Longitude, z.RadiusM, z.CreatedAt }),
        }, ct);
        await AddJsonAsync(zip, "sharing.json", grants.Select(g => new { g.ClubId, g.DataType, g.Audience }), ct);
        await AddJsonAsync(zip, "sharingViews.json", views.Select(v => new { v.ClubId, v.ViewerName, v.What, v.At }), ct);
        await AddJsonAsync(zip, "templates.json", templates.Select(t => new
        {
            t.Id,
            t.Name,
            t.CreatedAt,
            Parts = t.Parts.OrderBy(p => p.Type).Select(p => new
            {
                p.Type,
                p.Brand,
                p.Model,
                p.Mpn,
                p.Gtin,
                p.IsCustom,
                p.ExpectedDistanceM,
                p.ExpectedHours,
                p.ExpectedMonths,
            }),
        }), ct);
        await AddJsonAsync(zip, "clubs.json", new
        {
            Memberships = memberships.Select(m => new { m.ClubId, ClubName = m.Club.Name, m.Role, m.JoinedAt }),
            JoinRequest = joinRequest is null
                ? null
                : new { joinRequest.ClubId, ClubName = joinRequest.Club.Name, joinRequest.Note, joinRequest.CreatedAt },
        }, ct);
        await AddJsonAsync(zip, "routes.json", routes.Select(r => new
        {
            r.Id,
            r.Name,
            r.Description,
            r.Surface,
            r.DistanceM,
            r.ClimbingM,
            r.CreatedAt,
            r.Audience,
            SharedWithClub = r.Audience == RouteAudiences.Club,
            File = $"routes/{r.Id.ToString("N")[..12]}-{SafeName(r.Name)}.gpx",
        }), ct);
        foreach (var route in routes.Where(r => r.Line is not null))
        {
            await using var target = zip.CreateEntry($"routes/{route.Id.ToString("N")[..12]}-{SafeName(route.Name)}.gpx", CompressionLevel.Optimal).Open();
            await target.WriteAsync(RouteGeometry.ToGpx(route.Name, route.Description, RouteGeometry.PointsOf(route.Line!)), ct);
        }
        await AddJsonAsync(zip, "route-reports.json", routeReports.Select(r => new { r.RouteId, r.Reason, r.CreatedAt }), ct);
        await AddJsonAsync(zip, "blocked-riders.json", riderBlocks, ct);
        await AddJsonAsync(zip, "rider-reports.json", riderReports.Select(r => new { r.ReportedId, r.Reason, r.CreatedAt }), ct);
        await AddJsonAsync(zip, "next-routes.json", routePicks.Select(p => new { p.RouteId, p.PickedAt }), ct);
        await AddJsonAsync(zip, "club-rides.json", signUps, ct);
        await AddJsonAsync(zip, "supporter.json", licences.Select(l => new
        {
            l.Holder,
            l.Serial,
            IsClubLicence = l.ClubId != null,
            ClubName = l.ClubId == null
                ? null
                : memberships.FirstOrDefault(m => m.ClubId == l.ClubId)?.Club.Name,
            l.ActivatedAt,
            l.Hidden,
        }), ct);
        await AddTextAsync(zip, "README.txt", ReadMe, ct);
    }

    private static async Task AddJsonAsync(ZipArchive zip, string name, object value, CancellationToken ct) =>
        await AddTextAsync(zip, name, JsonSerializer.Serialize(value, Json), ct);

    private static async Task AddTextAsync(ZipArchive zip, string name, string text, CancellationToken ct)
    {
        await using var target = zip.CreateEntry(name, CompressionLevel.Optimal).Open();
        await target.WriteAsync(Encoding.UTF8.GetBytes(text), ct);
    }

    /// <summary>A file name that is safe inside a ZIP and on any system.</summary>
    internal static string SafeName(string name)
    {
        var cleaned = new string([.. Path.GetFileName(name).Select(c => char.IsLetterOrDigit(c) || c is '.' or '-' or '_' ? c : '_')]);
        return cleaned.Length is > 0 and <= 100 ? cleaned : "ride" + Path.GetExtension(cleaned);
    }

    private const string ReadMe = """
        Your Velomine data
        ==================

        profile.json        your account details and training settings
        bikes.json          your bikes, their parts, maintenance reminders and service log
        rides.json          every ride: its numbers, its status, and where its original file is in this ZIP
        goals.json          your goals
        ftp-history.json    every FTP you have had, when you set it and how
        ftp-suggestions.json  the FTPs Velomine noticed in your rides, and what you did with each
        heart-rate-history.json  every maximum and threshold heart rate you set, when, and how
        heart-rate-suggestions.json  the heart-rate numbers Velomine noticed in your rides, and what you did with each
        notifications.json  your notifications
        events.json         the races, sportives and tours you added, with the ride that was each one, the route you attached and whether you prepare for it
        long-term-goals.json  your long-term goals (fitter, faster, endurance), each with its starting value and target
        training-plan.json  your auto-training setup and every session it planned, with how each went
        imports.json        the archives you brought in from another app, and how many rides they held
        connections.json    the services you connected, such as Wahoo or Garmin, and when they were last read
        wellbeing.json      your daily check-ins, your RPE and notes for rides, and your consent
        privacy.json        your privacy switches, start and end trimming, and your saved zones
        sharing.json        what you share with your club, and with whom
        sharingViews.json   who looked at your data through a club, and what they saw
        templates.json      your saved bike builds
        clubs.json          the club you belong to, your role, and any open join request
        routes.json         your routes and who each is shared with (only_me, club or everyone), and routes/ holds each one as a GPX file
        route-reports.json  the routes you reported to a moderator, with your reason
        blocked-riders.json  the riders you blocked
        rider-reports.json  the riders you reported to an admin, with your reason
        next-routes.json    the routes you chose with "Ride this" for your Next page, and when
        club-rides.json     the club rides you said you were in
        supporter.json      your supporter licence, and your club's when you are in a club that has one
        files/              every ride file exactly as you uploaded it (FIT, GPX or TCX). They hold all the recorded
                            samples (position, speed, power, heart rate, cadence), so any other tool can read them.

        This is all the data Velomine keeps about you, except your password (which is stored only as a one-way hash)
        and the single sign-on link to your provider. Times are UTC. Distances are in metres, durations in seconds,
        speeds in metres per second.
        """;
}
