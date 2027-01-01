using Velomine.Server.Features.Training;

namespace Velomine.Server.Features.Notifications.Email;

/// <summary>The wording of a notification in an email, in the member's language. The app words the same notifications on its own screen.</summary>
public static class NotificationText
{
    public static string Sentence(Notification n) => n.Type switch
    {
        NotificationTypes.RideReady => EmailStrings.Format("RideReady", PlanDate(n.Subject)),
        NotificationTypes.RideFailed => EmailStrings.Format("RideFailed", n.Subject),
        NotificationTypes.RideDuplicate => EmailStrings.Format("RideDuplicate", n.Subject),
        NotificationTypes.RideImport => EmailStrings.Format("RideImport", n.Subject),
        NotificationTypes.SignUpWaiting => EmailStrings.Format("SignUpWaiting", n.Subject),
        NotificationTypes.RiderReported => EmailStrings.Format("RiderReported", n.Subject),
        NotificationTypes.PartSoon => EmailStrings.Format("PartSoon", n.Subject),
        NotificationTypes.PartWorn => EmailStrings.Format("PartWorn", n.Subject),
        NotificationTypes.ReminderSoon => EmailStrings.Format("ReminderSoon", n.Subject),
        NotificationTypes.ReminderDue => EmailStrings.Format("ReminderDue", n.Subject),
        NotificationTypes.ClubJoinRequest => EmailStrings.Format("ClubJoinRequest", n.Subject),
        NotificationTypes.ClubJoinedOpen => EmailStrings.Format("ClubJoinedOpen", n.Subject),
        NotificationTypes.ClubJoinApproved => EmailStrings.Format("ClubJoinApproved", n.Subject),
        NotificationTypes.ClubJoinDeclined => EmailStrings.Format("ClubJoinDeclined", n.Subject),
        NotificationTypes.ClubPlanEnding => EmailStrings.Format("ClubPlanEnding", PlanDate(n.Subject)),
        NotificationTypes.ClubPlanEnded => EmailStrings.Format("ClubPlanEnded", PlanDate(n.Subject)),
        NotificationTypes.ClubRidePlanned => EmailStrings.Format("ClubRidePlanned", n.Subject),
        NotificationTypes.ClubRideChanged => EmailStrings.Format("ClubRideChanged", n.Subject),
        NotificationTypes.ClubRideCancelled => EmailStrings.Format("ClubRideCancelled", n.Subject),
        NotificationTypes.RouteHidden => EmailStrings.Format("RouteHidden", n.Subject),
        NotificationTypes.RouteShown => EmailStrings.Format("RouteShown", n.Subject),
        NotificationTypes.PowerRecord => EmailStrings.Format("PowerRecord", n.Subject),
        NotificationTypes.FtpSuggested => EmailStrings.Format("FtpSuggested", n.Subject),
        NotificationTypes.HeartRateMeasured => EmailStrings.Format("HeartRateMeasured", n.Subject),
        NotificationTypes.HeartRateSuggested => EmailStrings.Format("HeartRateSuggested", n.Subject),
        NotificationTypes.TrainingSessionQuestion => EmailStrings.Format("TrainingSessionQuestion", n.Subject),
        NotificationTypes.TrainingToday => EmailStrings.Format("TrainingToday", TrainingNoticeSubject.Field(n.Subject, 0)),
        NotificationTypes.TrainingEasy => Easy(n.Subject),
        NotificationTypes.TrainingMoved => EmailStrings.Format("TrainingMoved",
            TrainingNoticeSubject.Field(n.Subject, 0), Day(TrainingNoticeSubject.Field(n.Subject, 1))),
        NotificationTypes.TrainingSkipped => EmailStrings.Format("TrainingSkipped",
            TrainingNoticeSubject.Field(n.Subject, 0), Day(TrainingNoticeSubject.Field(n.Subject, 1))),
        _ => n.Subject,
    };

    /// <summary>
    /// A session made easy: the reason the rider reads, and the day the hard work went to when it moved. A subject
    /// whose reason is not one of ours is a session's name, kept from before the format, and is what the email says.
    /// </summary>
    private static string Easy(string subject)
    {
        var reason = TrainingNoticeSubject.Field(subject, 0) switch
        {
            TrainingEasyReasons.SleptPoorly => EmailStrings.Get("ReasonSleptPoorly"),
            TrainingEasyReasons.Tired => EmailStrings.Get("ReasonTired"),
            TrainingEasyReasons.Sore => EmailStrings.Get("ReasonSore"),
            TrainingEasyReasons.FormLow => EmailStrings.Get("ReasonFormLow"),
            TrainingEasyReasons.Asked => EmailStrings.Get("ReasonAsked"),
            _ => null,
        };
        if (reason is null) return subject;
        var line = EmailStrings.Format("TrainingEasy", reason);
        if (TrainingNoticeSubject.Field(subject, 1) is { } moved)
            line += " " + EmailStrings.Format("TrainingEasyMoved", Day(moved));
        return line;
    }

    /// <summary>The day of a training notice, in the language the email is written in; the subject keeps it as an ISO day.</summary>
    private static string Day(string? subject) =>
        DateOnly.TryParseExact(subject, "yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture,
            System.Globalization.DateTimeStyles.None, out var day)
            ? day.ToString("dddd", System.Globalization.CultureInfo.CurrentUICulture)
            : subject ?? "";

    /// <summary>The subject of a plan notification, and of an activity with no name, is an ISO day; the email writes it in the member's language.</summary>
    private static string PlanDate(string subject) =>
        DateOnly.TryParseExact(subject, "yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, out var day)
            ? day.ToString("d MMMM yyyy", System.Globalization.CultureInfo.CurrentUICulture)
            : subject;

    public static string Subject(Notification n) => "Velomine: " + Sentence(n);

    /// <summary>One subject for the whole digest; a single item keeps the wording of a one-notification email.</summary>
    public static string Subject(IReadOnlyList<Notification> notifications) => notifications.Count == 1
        ? Subject(notifications[0])
        : EmailStrings.Format("UpdatesSubject", notifications.Count);

    /// <summary>One line per notification and one footer, in both forms, so a burst never repeats a paragraph.</summary>
    public static EmailContent Write(IReadOnlyList<Notification> notifications)
    {
        var sentences = notifications.Select(Sentence).ToList();
        var subject = Subject(notifications);
        var text = string.Join('\n', sentences)
            + "\n\n" + EmailStrings.Get("Open")
            + "\n\n" + EmailStrings.Get("Footer");
        var html = EmailLayout.Render(
            subject,
            notifications.Count == 1 ? sentences[0] : EmailStrings.Format("UpdatesSubject", notifications.Count),
            string.Concat(sentences.Select(EmailLayout.Paragraph))
            + EmailLayout.Muted(EmailStrings.Get("Open"))
            + EmailLayout.Muted(EmailStrings.Get("Footer")));
        return new EmailContent(subject, text, html);
    }
}
