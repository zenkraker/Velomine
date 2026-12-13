using FastEndpoints;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Rides;

namespace Velomine.Server.Features.Accounts;

/// <summary>
/// What the member tells Velomine about themselves. Null means not set. The FTP's date and source come from its
/// history, and a test FTP also names the ride it came from, whose own start time is the day of the effort. The two
/// heart rates are the values in use, each with where it came from and, when it was set, when and from which ride.
/// </summary>
public sealed record ProfileResponse(
    string DisplayName,
    int? FtpW,
    double? WeightKg,
    int? BirthYear,
    int? MaxHeartRate,
    string? TimeZone,
    string FirstDayOfWeek,
    bool EmailNotifications,
    bool HasPassword,
    bool EmailAccountNotifications,
    bool EmailTrainingNotifications,
    DateOnly? SoloTrialEndsAt,
    DateTimeOffset? FtpSetAt = null,
    string? FtpSource = null,
    Guid? FtpRideId = null,
    string? MaxHeartRateSource = null,
    DateTimeOffset? MaxHeartRateSetAt = null,
    Guid? MaxHeartRateRideId = null,
    int? ThresholdHeartRate = null,
    string? ThresholdHeartRateSource = null,
    DateTimeOffset? ThresholdHeartRateSetAt = null,
    Guid? ThresholdHeartRateRideId = null,
    // True when the member has a ride with no power at all, so a missing weight is worth pointing out.
    bool HasRidesWithoutPower = false);

/// <summary>When and how an FTP was set, and the ride it came from when it was a test.</summary>
public sealed record NewestFtp(DateTimeOffset SetAt, string Source, Guid? RideId);

public sealed class GetProfile(VelomineDbContext db, TimeProvider time) : EndpointWithoutRequest<ProfileResponse>
{
    public override void Configure()
    {
        Get("accounts/me/profile");
        Description(d => d.Produces<ProfileResponse>(200).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var userId = User.UserId();
        var user = await db.Users.AsNoTracking().FirstAsync(u => u.Id == userId, ct);
        await Send.OkAsync(await ProfileOfAsync(db, user, time, ct), ct);
    }

    /// <summary>
    /// The profile, with when and how the current FTP was set (both null when the rider has no FTP) and, when the
    /// newest row is a test, the ride it came from. The two heart rates, their source and the ride that measured each
    /// come from <see cref="HeartRates.For"/>: one builder, so no caller needs a second history lookup.
    /// </summary>
    public static async Task<ProfileResponse> ProfileOfAsync(VelomineDbContext db, User u, TimeProvider time, CancellationToken ct)
    {
        var newest = await NewestFtpAsync(db, u, ct);
        var (max, threshold) = HeartRates.For(u, time);
        var setTimes = await db.HeartRateHistory.AsNoTracking()
            .Where(h => h.UserId == u.Id && h.Source != HeartRateSources.Cleared)
            .GroupBy(h => h.Kind)
            .Select(g => new { Kind = g.Key, SetAt = g.Max(h => h.SetAt) })
            .ToDictionaryAsync(x => x.Kind, x => x.SetAt, ct);
        return ProfileOf(u, time) with
        {
            FtpSetAt = newest?.SetAt,
            FtpSource = newest?.Source,
            FtpRideId = newest is { Source: FtpSources.Test } ? newest.RideId : null,
            MaxHeartRateSource = max?.Source,
            MaxHeartRateSetAt = max is { Source: not FtpSources.Estimate } ? setTimes.GetValueOrDefault(HeartRateKinds.Max) : null,
            MaxHeartRateRideId = max?.RideId,
            ThresholdHeartRate = threshold?.Bpm,
            ThresholdHeartRateSource = threshold?.Source,
            ThresholdHeartRateSetAt = threshold is { Source: not FtpSources.Estimate } ? setTimes.GetValueOrDefault(HeartRateKinds.Threshold) : null,
            ThresholdHeartRateRideId = threshold?.RideId,
            HasRidesWithoutPower = await db.Rides.AsNoTracking()
                .AnyAsync(r => r.UserId == u.Id && r.Status == RideStatus.Ready && r.AvgPowerW == null, ct),
        };
    }

    /// <summary>The newest FTP history row of a member with an FTP, the one place that lookup is written; null without an FTP.</summary>
    public static async Task<NewestFtp?> NewestFtpAsync(VelomineDbContext db, User u, CancellationToken ct) =>
        u.FtpW is null
            ? null
            : await db.FtpHistory.AsNoTracking()
                .Where(h => h.UserId == u.Id)
                .OrderByDescending(h => h.SetAt).ThenByDescending(h => h.Id)
                .Select(h => new NewestFtp(h.SetAt, h.Source, h.RideId))
                .FirstOrDefaultAsync(ct);

    public static ProfileResponse ProfileOf(User u, TimeProvider time) => new(
        u.DisplayName,
        u.FtpW,
        u.WeightKg,
        u.BirthYear,
        HeartRates.For(u, time).Max?.Bpm,
        u.TimeZone,
        WeekDays.Name(u.FirstDayOfWeek),
        u.EmailNotifications,
        u.PasswordHash is not null,
        u.EmailAccountNotifications,
        u.EmailTrainingNotifications,
        u.SoloTrialEndsAt);
}
