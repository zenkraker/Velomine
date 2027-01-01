import 'failure.dart';

/// Something the app says once, in a snackbar: a ViewModel queues it with `ref.say` or `ref.fail`, and `UserMessageHost`
/// shows it over whatever page is open and clears it.
///
/// This is Android's `userMessages` list: failures and confirmations are state, not events, so a message is not lost
/// when a screen rebuilds. The host translates a [FailureMessage] with `failureText`.
sealed class UserMessage {
  const UserMessage();
}

final class FailureMessage extends UserMessage {
  const FailureMessage(this.failure);

  final Failure failure;
}

final class SavedMessage extends UserMessage {
  const SavedMessage();
}

/// A build template's parts were fitted to the bike.
final class TemplateAppliedMessage extends UserMessage {
  const TemplateAppliedMessage();
}

final class CopiedMessage extends UserMessage {
  const CopiedMessage();
}

final class RequestSentMessage extends UserMessage {
  const RequestSentMessage();
}

/// A report about a rider went to the server's admins.
final class ReportSentMessage extends UserMessage {
  const ReportSentMessage();
}

/// The rider is blocked; the message says where to undo it.
final class RiderBlockedMessage extends UserMessage {
  const RiderBlockedMessage();
}

/// A route was picked with "Ride this" on a screen that has no recorder to open.
final class PickedMessage extends UserMessage {
  const PickedMessage();
}
