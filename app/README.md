# Velomine app

One Flutter codebase for the web app, Android and iOS. The web app is built by `app/Dockerfile` into the web image (nginx), which serves it and forwards `/api`, `/health` and `/openapi` to the server; see the main [README](../README.md) and [docs/architecture.md](../docs/architecture.md).

```
lib/            core/ (session, theme, formatting, language, charts, maps) and features/<area>/ (one ViewModel per screen)
packages/       velomine_api, the generated API client: never edit it, run tools/generate-api-client.sh
test/           widget tests, run against the real server in Docker (test/real_server.dart)
```

Run `just check` from the repository root before committing; it runs code generation, `dart format`, `flutter analyze` and `flutter test` with the server checks. The rules for app code are in [docs/rules/app.md](../docs/rules/app.md).

On Android, Start ride on the Rides page records GPS rides in a foreground service, saves the raw samples and a FIT file on the phone, uploads finished rides to the server with a retryable queue, and lists them locally. Uploads also run through a WorkManager worker while the app is closed. The recorder auto-pauses after three seconds at or below 0.1 km/h and resumes above it; the switch above the Start button turns that off.

Recorder diagnostics are on in debug builds: native code logs under the `VelomineRecorder` tag and Dart adds the same prefix to `flutter` logs. Follow a manual test with `adb logcat -s VelomineRecorder flutter`.

Run it against a server: `flutter run -d chrome --dart-define=VELOMINE_URL=http://localhost:8080`. The browser build signs in with the session cookie, which only works when the app is served from the server's own address (as in `docker compose`). On a phone, the first screen asks for the server address; `--dart-define=VELOMINE_URL=...` only pre-fills a development build. The phone keeps the refresh token in Android Keystore or the iOS Keychain, so the session survives a restart; the access token stays in memory.
