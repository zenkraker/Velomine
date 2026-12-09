/// Every wait the app sets itself that is not an animation: timeouts, debounces, poll intervals and display
/// times. Behaviour, not design, so they are not in `docs/design/tokens.json`; an animation's duration is in
/// `AppMotion` (`motion.dart`). A feature never writes a `Duration` literal, and a test that needs a shorter
/// wait injects it through the constructor or provider that takes the default from here.
abstract final class AppTiming {
  /// How early an access token is refreshed, so a request never leaves with one about to expire.
  static const tokenRefreshMargin = Duration(seconds: 30);

  /// The longest a one-off position fix may take before the home location falls back to what was typed.
  static const locationTimeout = Duration(seconds: 10);

  /// The second back press must come within this long to leave the app; the hint shows for as long.
  static const backPressWindow = Duration(seconds: 2);

  /// How long the "Saved." badge stays before it goes by itself.
  static const savedMarkShown = Duration(seconds: 2);

  /// A phone on the wrong network would sit on "Checking..." for minutes; the server check gives up after this.
  static const serverCheckTimeout = Duration(seconds: 10);

  /// A search field asks the server once typing has paused this long, not on every key.
  static const searchDebounce = Duration(milliseconds: 400);

  /// A club search by name: shorter, because it only filters a short list.
  static const clubSearchDebounce = Duration(milliseconds: 300);

  /// The parts autocomplete in the workshop asks after this pause.
  static const partSearchDebounce = Duration(milliseconds: 250);

  /// The route map asks again once it has been still this long after a move or a zoom.
  static const mapStill = Duration(milliseconds: 500);

  /// How often an upload or an import is checked until the server has read it.
  static const importPoll = Duration(seconds: 1);

  /// How often the upload queue looks for finished rides to send.
  static const uploadQueuePoll = Duration(seconds: 1);

  /// How long a bulk upload waits when the server asks it to slow down.
  static const bulkThrottleWait = Duration(seconds: 30);

  /// How often the bell is refreshed: a server notification has no push channel.
  static const notificationPoll = Duration(minutes: 1);

  /// How often the phone recorder is asked for its state while it settles to idle.
  static const recorderSettle = Duration(milliseconds: 150);

  /// Taps on the supporter badge count as one run when each follows the last within this window.
  static const tapRunWindow = Duration(milliseconds: 500);
}
