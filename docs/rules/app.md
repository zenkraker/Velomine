# App rules

Binding rules for the Flutter app and the public site: layout, words, screens, state, events and the phone recorder.

## App

- **One Flutter codebase** builds Android, iOS and the web app, and every feature builds on all three. Guard platform-only code with `kIsWeb` / `defaultTargetPlatform`; never import `dart:io` in shared code.
- **Layout:** `lib/core/` for session, theme, formatting, language, charts and maps; `lib/features/<area>/` per feature, each with one data source `<area>_data.dart` that wraps the generated client.
- **Shared widgets** live in `lib/core/widgets/`. A view assembles them instead of building its own card, field, switch row or section heading; a widget moves there once a second feature needs it.
- **Navigation** is `go_router` with real URLs on the web. `redirect` is pure: it reads state and returns a location, and the app calls `GoRouter.refresh()` from `ref.listen` when the session or club changes.
- **The web app** is served by its nginx image at the same address as the API, so the cookie and single sign-on need no cross-origin setup. `app/nginx.conf` forwards `/api`, `/health`, `/openapi` and the single sign-on callbacks to the server; any other path without a file extension falls back to `index.html`. The web build bundles its own rendering engine.
- **The presentation site** is plain HTML and CSS in `site/`, published to GitHub Pages by `.github/workflows/pages.yml`. It is in no Velomine image and no Velomine stack. No JavaScript but the visit counter (every page carries its script tag), no external assets, no cookies and no third-party scripts. Its colours, sizes and spaces come from `site/static/tokens.css`, generated from `docs/design/tokens.json` (`npm run tokens` in `docs-site/`).
- **The documentation at `/docs/`** is the one part of the site that is built: Markdown in `docs-site/` (Astro Starlight), in English and Italian except the pages about running a server, built by the Pages workflow into `site/docs/`, which is not committed. It ships only Starlight's own scripts and the visit counter.
- **Languages:** English and Italian through `gen-l10n`; every user-facing string goes in both `lib/l10n/app_en.arb` and `app_it.arb`. Technical text is in English only: code comments, developer docs and the site's pages about running a server. The language is an account setting; before sign-in the app follows the device.
- **The rider mode** is a stored account setting that no screen reads or sets any more. Its column and endpoints stay; do not build a view that branches on it.
- **An optional new `/me` field** that must be told apart from a missing key on an older server gets a nullable capability flag, never inference from null.
- **Tokens:** the web app uses the HttpOnly cookie. The phone keeps the refresh token in Android Keystore (AES-GCM, `noBackupFilesDir`) or the iOS Keychain (`AfterFirstUnlockThisDeviceOnly`), and the access token in memory only; neither goes to preferences, backups or logs. Refresh is single-flight; a refused refresh clears the token, an unreachable server keeps it. One HTTP-client wrapper turns any 401 into "the session ended".
- **Maps:** every map is `flutter_map` behind `AppMap` (`lib/core/widgets/app_map.dart`), and only that file imports `flutter_map` or `latlong2`. Raster tiles only, from the address in `GET /api/v1/server`, with `mapTileHeaders` and the app id as `userAgentPackageName`. The attribution is always shown, and nothing is prefetched or bulk-downloaded. Tests never reach a tile server (`test/flutter_test_config.dart`).
- **Charts:** every chart is `fl_chart` behind a widget in `core/widgets/`, and only those files import it. The grid, the axes and the fill under a line come from `chart_chrome.dart`. Never draw a chart with a `CustomPainter`: **ask the owner first**, and write the answer in a comment on that widget.
- **Library defaults are never used for looks:** every colour, tick, label step and empty state of a map or chart comes from the theme and the tokens.
- **Accessibility:** `Semantics` labels on icon-only buttons, respect text scaling, tap targets of at least 48×48, and every animation goes through `lib/core/motion.dart` so it stops when the system asks to reduce motion.

### Principles and wording

These hold on every screen, whatever Stitch draws; a Stitch screen that breaks one is a design bug.

1. **One question per page.** A second question gets its own page, tab or detail route.
2. **One fact per card.** A title, one number, one sentence that explains it, and at most one link to the details, in that order. A card never repeats a number shown elsewhere on the page.
3. **Summary first, details one tap away.** An overview page is a grid of fact cards. Long explanations live behind an info button, never in the card.
4. **One accent, used sparingly.** `accent` and `accent-strong` mark what is current, selected or the main action. Everything else is `ink`, `ink-muted` and the surfaces.
5. **Surfaces, not lines.** Cards are set apart by their fill: no shadows, and no border on a content card. A `hairline` outline belongs to the controls and to empty and error cards; dividers sit only inside a card.
6. **Glass only where something floats:** the nav pill, sheets and the info card over a map.
7. **The route glows.** On a map the route is the brightest thing: tiles dimmed toward `map-ground`, a blurred `route-glow` stroke under a sharp `accent-strong` line.

- Icons are Material Symbols, outlined at rest and filled when selected, in `ink` or `ink-muted` (`on-accent-soft` when selected).
- Plain, short sentences in sentence case, with no uppercase eyebrows and no emoji. Speak to the rider as "you", and name things as riders do: climb, effort.
- Numbers carry their unit with a thin gap, formatted for the language: `69.7 km`, `2 h 35`, `1,416 m` in English; `69,7 km`, `1.416 m` in Italian. Store SI; format only in the view (`lib/core/format.dart`).
- A card's sentence says what the number means, not how it was computed: "Keep it easy: endurance pace, no hard efforts."
- An error says what happened and what to do: "Couldn't load your activities. Check the connection and try again."

### Words

One word for each thing, in the app's text, the site and the docs.

- **Activity:** What a rider recorded: a **Route** with data attached (time, speed, power, heart rate, altitude). Its route is optional, because indoor, virtual and GPS-less activities have none. The code, the API and the database call it a ride. *Avoid:* Ride (in the app's text), workout.
- **Logbook:** The rider's recorded **Activities**, newest first. *Avoid:* History, rides list.
- **Next:** What is planned for a rider and can be started from the phone: today's training session, a **Club activity** they joined, or a **Route** they chose to ride. *Avoid:* Upcoming, plan.
- **Club activity:** An **Activity** that a club's coach or owner plans for members to ride together, with a date, a meeting place, a pace and optionally a **Route**. Each member's recorded **Activity** of it is their own, and a club learns nothing of it from the member having started it. *Avoid:* Club ride, outing, event.
- **Followed route:** The **Route** a rider declared they were riding by starting an **Activity** from it. Only the rider sets it; it is never worked out by comparing lines. *Avoid:* Matched route.
- **Route:** A line on the map, with its distance and climbing, and nothing about when or how fast anyone rode it. An **Activity** may have one; a route can also exist with no activity at all. In Italian the app says *percorso*. *Avoid:* Track, trace, path.
- **Route profile:** What is measured about a **Route** once, when it is saved: how much of it lies at each gradient, its steepest and longest sustained climbs, whether it is a loop, and its estimated moving time at one fixed reference effort. *Avoid:* Route tags, route features.
- **Intent:** A named wish in the route search (easy, hard, steep climbs, flat, rolling, short, long, loop, road, gravel), tied to a target in the **Route profile**. A sentence can carry several intents; conflicting ones are put to the rider to choose. *Avoid:* Tag, mood, filter.
- **My routes:** The routes a rider owns, whether or not they were made from an **Activity**. A route made from an activity is a privacy-trimmed copy. *Avoid:* Route library (for the personal list).
- **Shared route:** A **Route** its owner has chosen to show to others: only their club, or everyone on the same Velomine. Whoever sees it sees its owner's display name. Only a rider shares a route; a club never does. The route stays with its owner when the share ends. *Avoid:* Club routes, club library, route library.
- **Workshop:** The rider's bikes, their parts, service log and maintenance reminders. *Avoid:* Bikes (as the section's name).

### Screens and layout

- **How a screen looks** comes from the Google Stitch project *Velomine Design System*; its values are in `docs/design/tokens.json`, implemented by `lib/core/theme.dart` and `lib/core/tokens.dart`. Change a colour, size or spacing in the JSON and the theme together (`test/design_tokens_test.dart`); a widget never uses a literal. What a shipped screen does is its code and its tests: keep a rule the design decided as a test or a comment on the code that applies it.
- **Text** is shown with `AppText` and one of the 13 type tokens (`TextToken`), with at most a theme colour: never `Text`, `Text.rich`, `SelectableText` or `RichText`, and never a hand-set `fontSize`, `fontWeight`, `fontFamily`, `letterSpacing`, `height` or `fontFeatures`, not even through `copyWith` (`test/text_style_literals_test.dart`). When no token fits, ask the design first, then add the style to the JSON and the theme.
- **Every routed screen is a `PageScaffold`**, inside the shell or pushed over it with `onBack`. A screen stays bespoke only when `PageScaffold` cannot give what it needs.
- **One main action per screen**, as `primaryAction` in the header, in the same place at every width. Never add a `FloatingActionButton`.
- **Rare and destructive actions go in a `PageMenu`**, destructive entries last, after a divider, in the error colour; never a visible button. Each is confirmed with `confirmDestructive`, whose button names the action.
- **Short tasks open in a sheet** through `showSheet`: `FormSheet` for a form, `SheetFrame` for a picker or filters. A full page is for a long flow; its submit goes on `PageScaffold.bottomAction`, and Cancel is the back arrow.
- **A save is confirmed by a button or by the badge, never both.**
  - *Editing what already exists saves itself* when the member leaves the field or makes the choice, with no Save button. Success calls `savedMarkViewModelProvider.notifier.show()`, which draws the green "Saved." badge; a failure shows its error and never the badge; an unchanged value sends nothing.
  - *A button stays where the action needs weight:* creating something, confirming a decision, the wellbeing check-in, and a form whose fields depend on each other. It shows no badge. The button is disabled while nothing differs from the start, while it saves and once it has saved; only the check-in's Save is always enabled, because an all-neutral answer is valid.
- **States:** a first load is `LoadingState`, a failed load is `ErrorState` with a retry, an empty list is `EmptyState`, and an error under a form or section is `InlineError`.
- **The shared widgets say what a thing is:** a fact is a `StatCard`; a card in the page flow is an `AppCard` or a `SectionCard`; a total per period is a `BarChart`; one value over time is an `AreaChart`; a segmented choice is a `SegmentedControl`; an on-off row is a `KitSwitchListTile`.
- **Navigation shell** (`home_shell.dart`, which sets the destinations, their pages and their order): a `FloatingNavPill` on the phone, a collapsed rail from 600 dp, the `NavSidebar` from 1200 dp, all with the same five destinations: Home, Routes, Plan, Progress and Club. Only the pill's selected item shows its label. On a phone a page switches to its siblings through its title (`PageSectionSwitcher`). A screen pushed over the shell lights no destination, except Goals and Events, which light Plan.

### State and events

- **Riverpod is the only way state is shared** between widgets, screens or features (`riverpod_annotation` and `riverpod_generator`). `ChangeNotifier`, `ValueNotifier` and `ListenableBuilder` are only for state that never leaves one widget subtree: text fields, focus, animation, scroll, map gestures and chart hover.
- **Every routed screen follows MVVM:** one `<Screen>ViewModel` (a Riverpod `Notifier`) and one immutable `<Screen>State` per route. The view renders state and sends commands; it holds no business logic and never calls the API or a data source. The ViewModel is testable without `BuildContext`.
- **Commands model the operation, not a boolean:** a `CommandState<T>` with `running`, `completed`, `failed`, `failure` and `value`. Loads render their failure inline with a retry. A mutation goes through `ref.run`, which guards against a second tap, says a failure once and shows the "Saved." badge when asked (`saved: true`); anything else to say goes through `ref.say`.
- **Errors are values.** Data sources return `Result<T>` (`Ok` / `Failed` carrying a `Failure`); no `ApiException` or `RecorderException` crosses into a ViewModel. The view renders a failure with `failureText`; `UserMessageHost`, once around the app, shows and clears every message. No event channels, localised strings or snackbars in a ViewModel.
- **State follows the session**, a state machine (`loading`, `signedOut`, `signedIn`) owned by `Session` and mirrored by `SessionViewModel`. A ViewModel that holds member data watches the signed-in identity, so signing out or switching account rebuilds it empty. There is no hand-written reset list.
- **Providers own their lifetime:** `keepAlive` for session-scoped ones, auto-dispose for route-scoped and family ones. Timers and native subscriptions are released in `ref.onDispose`.
- **One source of truth for live state.** Subscribe to the stream a service or platform channel already emits; never poll a second copy or open a second platform subscription for the same data. Polling is only for a remote source with no event stream, such as server notifications.

### Phone recorder

- Recording, Bluetooth and local ride storage are mobile only, in a native recorder (Kotlin foreground service; Swift follows) that keeps GPS and sensors running with the screen off. It holds a partial wake lock exactly while the GPS runs, and the Record screen asks the member to set the battery use to Unrestricted when the phone has not exempted Velomine.
- Every call between the app and its native side is declared once in `app/pigeons/native_api.dart` and generated with Pigeon (`just pigeon`). No hand-written `MethodChannel` or `EventChannel`, and no maps passed across.
- Sensors use the standard Bluetooth LE services through the platform APIs, without a vendor app or a Flutter BLE package: heart rate `0x180D` today, speed/cadence `0x1816` and power `0x1818` when their support ships.
- A ride is saved on the phone first: raw samples in `rides/<id>/raw.jsonl`, then a FIT file on stop, written with Garmin's FIT SDK (`com.garmin:fit`, the same version as the server's `Garmin.FIT.Sdk`), with the pauses, the ride type and the e-bike switch in it. The ride's JSON files and the token file are written with `AtomicFile`.
- The upload queue sends finished FIT files with the local ride id as the idempotency key and retries until the server confirms, also from a WorkManager worker while the app is closed. A duplicate counts as uploaded.
- With a paired speed sensor, speed and distance come from wheel revolutions × the bike's wheel circumference; otherwise from GPS.
