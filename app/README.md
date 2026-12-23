# Velomine app

One Flutter codebase for the web app, Android and iOS. The rules for its code are in [docs/rules/app.md](../docs/rules/app.md).

```
lib/            core/ (session, theme, formatting, language, charts, maps) and features/<area>/ (one ViewModel per screen)
packages/       velomine_api, the generated API client: never edit it, run `just api-client`
pigeons/        the calls between the app and its native side: after a change, run `just pigeon`
test/           widget tests, run against the real server in Docker (test/real_server.dart)
```

From the repository root, `just up` runs the web app with its server, `just phone` runs the app on an Android phone, and `just check` runs every check. On a phone the first screen asks for the server address; `--dart-define=VELOMINE_URL=...` pre-fills it in a development build.

A debug build logs the recorder: `adb logcat -s VelomineRecorder flutter`.
