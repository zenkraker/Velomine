/// A server address the build starts with: `--dart-define=VELOMINE_URL=...`. The Google Play build has the cloud's, and a development build may have its own; the address saved on the phone wins.
/// Empty when the build does not set one; on a phone the member enters the address instead.
String configuredServerUrl() => const String.fromEnvironment('VELOMINE_URL');
