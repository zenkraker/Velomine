using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.AspNetCore.Identity;


namespace Velomine.Server.Features.Accounts;

public sealed class User : IdentityUser<Guid>
{
    public string DisplayName { get; set; } = "";

    /// <summary>False until an admin approves the account, when the server requires approval.</summary>
    public bool IsApproved { get; set; }

    public DateTimeOffset CreatedAt { get; set; }

    /// <summary>Functional threshold power in watts, entered by the member. Needed for IF, TSS and power zones.</summary>
    public int? FtpW { get; set; }

    /// <summary>The day the member last hid the out-of-date FTP reminder; it stays quiet until the day after. Null when never snoozed.</summary>
    public DateOnly? FtpReminderSnoozedUntil { get; set; }

    /// <summary>
    /// The critical power in watts the rider set from a test of their own. Null means the fit from the power curve is
    /// used. Set together with <see cref="WPrimeJ"/> and <see cref="CriticalPowerSetAt"/>, or all three null.
    /// </summary>
    public int? CriticalPowerW { get; set; }

    /// <summary>The W′ in joules the rider set, with <see cref="CriticalPowerW"/>.</summary>
    [Column("w_prime_j")]
    public int? WPrimeJ { get; set; }

    /// <summary>When the rider set their critical power and W′.</summary>
    public DateTimeOffset? CriticalPowerSetAt { get; set; }

    public double? WeightKg { get; set; }

    /// <summary>Year of birth; the maximum heart rate is estimated from the age it gives.</summary>
    public int? BirthYear { get; set; }

    /// <summary>
    /// The manual maximum heart rate from older versions. No longer read or written; the column stays for one
    /// release before it is dropped, as the migration rule asks.
    /// </summary>
    [Column("max_heart_rate")]
    public int? LegacyMaxHeartRate { get; set; }

    /// <summary>The maximum heart rate the rider typed or a ride measured. Null means it is estimated (see <see cref="HeartRates"/>).</summary>
    public int? MaxHeartRateBpm { get; set; }

    /// <summary>How <see cref="MaxHeartRateBpm"/> was set: <c>manual</c> or <c>measured</c>. Null when no value is set.</summary>
    public string? MaxHeartRateSource { get; set; }

    /// <summary>The ride that measured the maximum, null for a typed number and for a ride since deleted.</summary>
    public Guid? MaxHeartRateRideId { get; set; }

    /// <summary>The threshold heart rate the rider typed or a ride measured. Null means 89 % of the maximum.</summary>
    public int? ThresholdHeartRateBpm { get; set; }

    /// <summary>How <see cref="ThresholdHeartRateBpm"/> was set: <c>manual</c> or <c>measured</c>. Null when no value is set.</summary>
    public string? ThresholdHeartRateSource { get; set; }

    /// <summary>The ride that measured the threshold, null for a typed number and for a ride since deleted.</summary>
    public Guid? ThresholdHeartRateRideId { get; set; }

    /// <summary>
    /// The rider's own upper bounds for the seven power zones, as fractions of the FTP (six bounds, the top zone is
    /// open). Null means the standard bounds.
    /// </summary>
    public double[]? PowerZoneBounds { get; set; }

    /// <summary>The rider's own upper bounds for the five zones of the maximum model (four bounds). Null means standard.</summary>
    public double[]? HeartRateMaxZoneBounds { get; set; }

    /// <summary>The rider's own upper bounds for the five zones of the threshold model (four bounds). Null means standard.</summary>
    public double[]? HeartRateThresholdZoneBounds { get; set; }

    /// <summary>Tanaka's estimate, 208 - 0.7 x age. Null without a birth year.</summary>
    public static int? EstimateMaxHeartRate(int? birthYear, TimeProvider time) =>
        birthYear is { } year
            ? (int)Math.Round(208 - 0.7 * Math.Clamp(time.GetUtcNow().Year - year, 10, 100))
            : null;

    /// <summary>The language chosen for this account, or null to follow the device. Applies on every device.</summary>
    public string? Language { get; set; }

    /// <summary>"metric" or "imperial". Display only: every value is stored in SI units.</summary>
    public string Units { get; set; } = "metric";

    /// <summary>
    /// How the member rides (<c>just_riding</c>, <c>with_goals</c> or <c>training</c>). Display only: it decides
    /// what the app shows first and the server never filters by it. Null means the member has not chosen yet, and
    /// the app then shows just riding until they do.
    /// </summary>
    public string? RiderMode { get; set; }
    /// <summary>An IANA time zone such as "Europe/Rome". Null means UTC. Decides what "today" and "this week" are.</summary>
    public string? TimeZone { get; set; }

    /// <summary>The day weekly totals and goals start on.</summary>
    public DayOfWeek FirstDayOfWeek { get; set; } = DayOfWeek.Monday;

    /// <summary>Also email this member their notifications, when the server can send email.</summary>
    public bool EmailNotifications { get; set; } = true;

    /// <summary>Also email about club and account events: join requests and approvals, sign-ups waiting.</summary>
    public bool EmailAccountNotifications { get; set; } = true;

    /// <summary>Also email about the member's own rides and parts. Off by default: the app already shows them.</summary>
    public bool EmailTrainingNotifications { get; set; }

    /// <summary>When the member accepted the wellbeing terms; null means they have not started.</summary>
    public DateTimeOffset? WellbeingConsentAt { get; set; }

    /// <summary>The consent text version they accepted. A new version asks again.</summary>
    public int? WellbeingConsentVersion { get; set; }

    /// <summary>When the member accepted the terms of the hosted service; null means not yet, or a server that has none.</summary>
    public DateTimeOffset? TermsAcceptedAt { get; set; }

    /// <summary>The version of the terms they accepted. A new version asks again.</summary>
    public int? TermsVersion { get; set; }

    /// <summary>When the member allowed health data to be stored; null means no consent (see <see cref="LegalConsent"/>).</summary>
    public DateTimeOffset? HealthConsentAt { get; set; }

    /// <summary>The wording of the health data consent they gave. A new version asks again.</summary>
    public int? HealthConsentVersion { get; set; }

    /// <summary>When the member opted in to contributing crash and usage telemetry; null means never asked.</summary>
    public DateTimeOffset? TelemetryConsentAt { get; set; }

    /// <summary>The telemetry wording version they accepted. A new version asks again.</summary>
    public int? TelemetryConsentVersion { get; set; }

    /// <summary>Share crash reports and stack traces.</summary>
    public bool TelemetryCrash { get; set; }

    /// <summary>Share coarse performance and feature-usage data.</summary>
    public bool TelemetryUsage { get; set; }

    /// <summary>
    /// The last day of the member's free solo trial, set at sign-up. It gates nothing: it is billing state the app
    /// shows as a badge until payment arrives.
    /// </summary>
    public DateOnly? SoloTrialEndsAt { get; set; }
}

public static class Roles
{
    public const string Admin = "admin";
    public const string Member = "member";
    public const string Coach = "coach";

    public static readonly string[] All = [Admin, Member, Coach];
}
