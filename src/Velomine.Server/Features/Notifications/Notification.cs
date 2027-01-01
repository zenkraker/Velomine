using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Bikes;
using Velomine.Server.Features.Rides;

namespace Velomine.Server.Features.Notifications;

/// <summary>What a notification is about. The app writes the sentence; the server sends the type and what it refers to.</summary>
public static class NotificationTypes
{
    /// <summary>An uploaded ride has been read. Refers to the ride.</summary>
    public const string RideReady = "ride_ready";

    /// <summary>An uploaded file could not be used. Refers to the ride, whose error says why.</summary>
    public const string RideFailed = "ride_failed";

    /// <summary>The ride was already uploaded and is hidden. Refers to the new ride; its duplicateOf is the original.</summary>
    public const string RideDuplicate = "ride_duplicate";

    /// <summary>An export archive has been read. The subject is the archive's file name.</summary>
    public const string RideImport = "ride_import";

    /// <summary>For admins: someone signed up and waits for approval. Refers to that account.</summary>
    public const string SignUpWaiting = "signup_waiting";

    /// <summary>For admins: someone reported a rider. Refers to that account; the subject is its display name.</summary>
    public const string RiderReported = "rider_reported";

    /// <summary>A part has used 80 % of one of its limits. Refers to the bike and the part.</summary>
    public const string PartSoon = "part_soon";

    /// <summary>A part has reached one of its limits. Refers to the bike and the part.</summary>
    public const string PartWorn = "part_worn";

    /// <summary>A maintenance reminder has used 80 % of one of its intervals. Refers to the bike; the subject names the job.</summary>
    public const string ReminderSoon = "reminder_soon";

    /// <summary>A maintenance reminder has reached one of its intervals. Refers to the bike; the subject names the job.</summary>
    public const string ReminderDue = "reminder_due";

    /// <summary>For a club owner: a rider asked to join. The subject is the rider's display name.</summary>
    public const string ClubJoinRequest = "club_join_request";

    /// <summary>For a club owner: a rider joined the open club on their own. The subject is the rider's display name.</summary>
    public const string ClubJoinedOpen = "club_joined_open";

    /// <summary>The club's owner let the rider in. The subject is the club's name.</summary>
    public const string ClubJoinApproved = "club_join_approved";

    /// <summary>The club's owner said no. The subject is the club's name.</summary>
    public const string ClubJoinDeclined = "club_join_declined";

    /// <summary>For a club owner: the club's plan ends in two weeks. The subject is the last paid day, as yyyy-MM-dd.</summary>
    public const string ClubPlanEnding = "club_plan_ending";

    /// <summary>For a club owner: the club's plan has ended. The subject is the last paid day, as yyyy-MM-dd.</summary>
    public const string ClubPlanEnded = "club_plan_ended";
    /// <summary>A coach planned a club ride. Refers to the ride; the subject is its title.</summary>
    public const string ClubRidePlanned = "club_ride_planned";

    /// <summary>A ride's time or meeting point changed. Refers to the ride; the subject is its title.</summary>
    public const string ClubRideChanged = "club_ride_changed";

    /// <summary>A club ride was cancelled. Refers to the ride; the subject is its title.</summary>
    public const string ClubRideCancelled = "club_ride_cancelled";

    /// <summary>An admin hid the member's shared route from the people it was shared with. The subject is the route's name.</summary>
    public const string RouteHidden = "route_hidden";

    /// <summary>An admin showed the member's route again. The subject is the route's name.</summary>
    public const string RouteShown = "route_shown";

    /// <summary>The ride beat the member's best power. Refers to the ride; the subject is the longest record, "20 min: 312 W".</summary>
    public const string PowerRecord = "power_record";

    /// <summary>A ride suggests a higher FTP. Refers to the ride; the subject is the suggested watts, "266 W".</summary>
    public const string FtpSuggested = "ftp_suggested";

    /// <summary>A ride measured a higher maximum or threshold heart rate, which is now in use. The subject is "Maximum 192 bpm".</summary>
    public const string HeartRateMeasured = "heart_rate_measured";

    /// <summary>A ride shows a higher maximum or threshold heart rate than the rider typed. The subject is "Threshold 171 bpm".</summary>
    public const string HeartRateSuggested = "heart_rate_suggested";

    /// <summary>
    /// A ride may have been a planned session of the day before or after: "Was this your Thursday strong and steady?".
    /// Refers to the ride; the session it asks about comes with the list, and an answer takes the notification away.
    /// </summary>
    public const string TrainingSessionQuestion = "training_session_question";

    /// <summary>The day's session, announced at 07:00 the rider's time on a session day. Refers to that session.</summary>
    public const string TrainingToday = "training_today";

    /// <summary>Today's hard session was made easy, by a check-in, by a low form at night or by the rider. Refers to it.</summary>
    public const string TrainingEasy = "training_easy";

    /// <summary>The rider moved a session to another day of this week. Refers to it, on its new day.</summary>
    public const string TrainingMoved = "training_moved";

    /// <summary>The rider skipped a session, with the reason they chose when they gave one. Refers to it.</summary>
    public const string TrainingSkipped = "training_skipped";
}

/// <summary>
/// The two purposes a notification can be emailed about. The member picks one in the profile, and the email
/// service filters on it. Rides and gear are off by default: they are confirmation, not something to act on.
/// </summary>
public static class NotificationKinds
{
    public const string Account = "account";
    public const string Training = "training";

    /// <summary>Someone waits on the member, or a request about the member was answered.</summary>
    public static readonly string[] AccountTypes =
    [
        NotificationTypes.ClubJoinRequest,
        NotificationTypes.ClubJoinedOpen,
        NotificationTypes.ClubJoinApproved,
        NotificationTypes.ClubJoinDeclined,
        NotificationTypes.ClubPlanEnding,
        NotificationTypes.ClubPlanEnded,
        NotificationTypes.ClubRidePlanned,
        NotificationTypes.ClubRideChanged,
        NotificationTypes.ClubRideCancelled,
        NotificationTypes.RouteHidden,
        NotificationTypes.RouteShown,
        NotificationTypes.SignUpWaiting,
        NotificationTypes.RiderReported,
    ];

    /// <summary>What happened to the member's own rides and parts.</summary>
    public static readonly string[] TrainingTypes =
    [
        NotificationTypes.RideReady,
        NotificationTypes.RideFailed,
        NotificationTypes.RideDuplicate,
        NotificationTypes.RideImport,
        NotificationTypes.PartSoon,
        NotificationTypes.PartWorn,
        NotificationTypes.ReminderSoon,
        NotificationTypes.ReminderDue,
        NotificationTypes.PowerRecord,
        NotificationTypes.FtpSuggested,
        NotificationTypes.HeartRateMeasured,
        NotificationTypes.HeartRateSuggested,
        NotificationTypes.TrainingSessionQuestion,
        NotificationTypes.TrainingToday,
        NotificationTypes.TrainingEasy,
        NotificationTypes.TrainingMoved,
        NotificationTypes.TrainingSkipped,
    ];

    /// <summary>Null for an unknown type: nobody classified it, so it is never emailed.</summary>
    public static string? Of(string type) =>
        AccountTypes.Contains(type) ? Account :
        TrainingTypes.Contains(type) ? Training :
        null;
}

public sealed class Notification
{
    public Guid Id { get; set; }

    /// <summary>Who it is for.</summary>
    public Guid UserId { get; set; }

    public string Type { get; set; } = "";

    /// <summary>A short name for what it is about, kept as it was then: a file name, "Chain on Road bike", a person's name.</summary>
    public string Subject { get; set; } = "";

    public Guid? RideId { get; set; }

    public Guid? BikeId { get; set; }

    public Guid? ComponentId { get; set; }

    /// <summary>The account it is about (sign-ups).</summary>
    public Guid? AboutUserId { get; set; }

    /// <summary>A club ride it is about; its title is the subject.</summary>
    public Guid? PlannedRideId { get; set; }

    /// <summary>The planned session a training notification is about; null when the session has gone.</summary>
    public Guid? TrainingSessionId { get; set; }

    public DateTimeOffset CreatedAt { get; set; }

    public DateTimeOffset? ReadAt { get; set; }

    /// <summary>When it was emailed to the member; null until then (or if the member does not get emails).</summary>
    public DateTimeOffset? EmailedAt { get; set; }
}

public sealed class NotificationConfiguration : IEntityTypeConfiguration<Notification>
{
    public void Configure(EntityTypeBuilder<Notification> n)
    {
        n.ToTable("notifications", "notifications");
        n.HasKey(x => x.Id);
        n.Property(x => x.Type).HasMaxLength(32);
        n.Property(x => x.Subject).HasMaxLength(300);

        // When what a notification is about goes away, so does the notification.
        n.HasOne<User>().WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);
        n.HasOne<User>().WithMany().HasForeignKey(x => x.AboutUserId).OnDelete(DeleteBehavior.Cascade);
        n.HasOne<Ride>().WithMany().HasForeignKey(x => x.RideId).OnDelete(DeleteBehavior.Cascade);
        n.HasOne<Bike>().WithMany().HasForeignKey(x => x.BikeId).OnDelete(DeleteBehavior.Cascade);
        n.HasOne<BikeComponent>().WithMany().HasForeignKey(x => x.ComponentId).OnDelete(DeleteBehavior.Cascade);
        n.HasOne<Velomine.Server.Features.Clubs.PlannedRide>().WithMany().HasForeignKey(x => x.PlannedRideId)
            .OnDelete(DeleteBehavior.Cascade);
        // The week is rewritten every night, so a training notification keeps its words and only loses the session.
        n.HasOne<Velomine.Server.Features.Training.TrainingSession>().WithMany()
            .HasForeignKey(x => x.TrainingSessionId).OnDelete(DeleteBehavior.SetNull);

        n.HasIndex(x => new { x.UserId, x.CreatedAt });
        n.HasIndex(x => x.RideId);
        n.HasIndex(x => x.BikeId);
        n.HasIndex(x => x.ComponentId);
        n.HasIndex(x => x.AboutUserId);
        n.HasIndex(x => x.PlannedRideId);
        n.HasIndex(x => x.TrainingSessionId);
    }
}
