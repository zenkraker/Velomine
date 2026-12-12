# Velomine design

The design of every screen and component in the app: the visual language below, and a guideline for each page and building block; the mock-ups are gone, and Google Stitch is the visual source of truth. **Every screen and every shared widget follows it**, and nothing else describes the design.

- **The code follows these pages.** Where a guideline and the code differ, the page is right and the code is a bug. Build from the shared widgets in `app/lib/core/widgets/`.
- **A new screen or component gets its guideline here first**, in the same change as the code or before it, and is listed below. A design change lands here first, then in the code.
- **Before changing a screen**, read its guideline, and the screen in Google Stitch for how it looks.
- **The shared classes and tokens** live in [`../tokens.json`](../tokens.json). The pieces under Cards, Charts, Controls, Maps and Navigation are the building blocks the pages are made of.

## The visual language

The rules every screen follows. The values are in `docs/design/tokens.json`; `app/lib/core/theme.dart` and `app/lib/core/tokens.dart` implement them, and `app/test/design_tokens_test.dart` keeps the theme equal to the tokens. Change a value in `tokens.json` and the theme in the same change.

Velomine is a cycling app for riders and their clubs: rides, progress, bikes and a club, on the phone and on the web. It is dark first, calm and data-rich. One colour, volt, carries the energy; everything else stays quiet so the rider's numbers lead.

### Principles

1. **One question per page.** Each page answers one question ("How am I this week?", "What is my power profile?"). A second question gets its own page, tab or detail route.
2. **One fact per card.** A card has four parts, in this order: a title, one number, one sentence that explains it, and at most one link to the details ("Power →"). A card never repeats a number shown elsewhere on the page.
3. **Summary first, details one tap away.** An overview page is a grid of fact cards; each links to its detail page. Long explanations live behind an info button, never in the card.
4. **One accent, used sparingly.** Volt (`accent`, `accent-strong`) marks what is current, selected or the main action. Everything else is `ink`, `ink-muted` and the surfaces.
5. **Surfaces, not lines.** Cards are set apart by their fill (`card` on `canvas`): no shadows, and no border on a content card. A `hairline` outline belongs to the kit's controls (secondary button, filter chip) and to its empty and error cards; dividers (`hairline`) otherwise only inside a card.
6. **Glass only where something floats.** The nav pill, sheets and the info card over a map use `glass` with `blur-glass` and `shadow-float`. Cards in the page flow are never glass.
7. **The route glows.** On a map the route is the brightest thing: the tiles dimmed toward `map-ground`, a blurred `route-glow` stroke under a sharp `accent-strong` line.

### Content

- Write in plain, short sentences, in English and Italian; every string exists in both.
- Sentence case everywhere: titles, buttons, nav. No uppercase eyebrows, no emoji.
- Speak to the rider as "you" ("Your best 20 minutes"). Name things as riders do: ride, climb, effort, not "activity entity".
- Numbers carry their unit with a thin gap, formatted for the language: `69.7 km`, `2 h 35`, `1,416 m` in English; `69,7 km`, `1.416 m` in Italian. Store SI; format only in the view.
- A card's sentence says what the number means, not how it was computed: "Keep it easy: endurance pace, no hard efforts."
- Errors say what happened and what to do: "Couldn't load your rides. Check the connection and try again."

### Colour

- Page: `canvas`. Cards, sidebar, sheets: `card`. A hovered row or an inset block: `card-raised`.
- Text: `ink` for titles, numbers and body; `ink-muted` for units, details, captions and axis labels.
- The main action is a filled pill in `accent` with `on-accent` text. There is one per screen.
- Links, the gauge arc, the current bar and the route line use `accent-strong`. By day this is olive (`#4e6300`), because volt on white is unreadable.
- Selected nav item, segment or chip: `accent-soft` ground, `on-accent-soft` text.
- Past bars: `bar-muted`. The current period: `accent-strong`. Only the current and the peak bar carry a value label.
- `signal` (tail light) marks the finish and states that ask for care; `warning` and `danger` always come with a word or an icon, never colour alone.
- Ride charts use the `series-*` colours so a signal looks the same everywhere: power is always `series-power`, heart rate always `series-heartrate`.
- Both themes are first class. Night is the default look; Day follows the system setting.
- On top of Night or Day the rider picks a colour theme (Profile, Color theme): Volt, the default, or Road · Carbon Navy, Gravel · Umber Stone or MTB · Alpine Pine (`color.palettes` in `tokens.json`, from the Stitch "Explore Theme" screens). A palette changes the surfaces, ink, accent and signal tokens, so "volt" above reads as "the palette's accent"; the map and `series-*` colours stay the same in every palette.

### Type

- Two families: Geist (`sans`, weights 400, 500, 600 and 700) for everything you read and every number; Afacad Flux (`display`, one variable font, weights 500 and 600) only for the page title (`page-title`, `page-title-mobile`, 600) and the sidebar wordmark (`brand`, 500). Never on a card title, body text or a number. In Flutter the weight is the font's `wght` axis, set with `fontVariations` beside `fontWeight`.
- The scale is 13 tokens, with no 14: `page-title` 40/44 and `page-title-mobile` 32/36 (600, -0.02em), `brand` 26/28 (500, -0.02em), `kpi` 40/44 and `kpi-mobile` 32/36 (400), `stat` 24/28 (500), `card-title` 17/24 (600), `body` 15/22 (400), `body-strong` 15/22 (600), `nav-label` 15/20 (500), `button-label` 15/20 (600), `caption` 13/18 (400) and `axis` 12/16 (500). Do not add sizes or weights; a missing style is added to `tokens.json` and the theme first.
- **The logo** is `VelomineLogo`, never the word typed out: the V mark (`app/assets/brand/velomine-mark-dark.svg` and `-light.svg`; the right wing is always `accent`, Volt) followed by "elomine" and tucked 1 px under it, read as "Velomine". In the sidebar the mark is 21×20 beside `brand`; above the signed-out pages it is 31×30 beside `page-title`. The same mark is the app icon (`docs/design/velomine-app-icon.svg`, on `#0E0F0C`), the phone launch screens, the web splash and the favicons.
- Every piece of text is the shared `AppText` with a `TextToken` and, at most, a theme colour; inside a button, chip or list tile it may leave the token out and take that component's style. A screen never uses Flutter's `Text` directly and never sets `fontSize`, `fontWeight`, `fontFamily` or `letterSpacing` (`app/test/text_style_literals_test.dart`).
- Every field is `AppTextField` or `PasswordField` and takes its look from the theme's `inputDecorationTheme` (the signed-out card: `signedOutFieldTheme`); a screen sets only a field's words.
- Tabular figures (`tnum`) are on `kpi`, `kpi-mobile` and `stat`; the app's text theme carries them on every slot so a number in a row lines up too.
- **One body size, 15, everywhere.** Any running text, a card's explaining sentence or a row's main line is `body` 15; there is no 14 in this design. In Flutter both `bodyLarge` and `bodyMedium` carry the 15, so a widget cannot land off the scale by choosing the other body slot; `design_tokens_test` fails if either drifts.
- Big numbers are `kpi` at regular weight with tabular figures; the unit beside them is `caption` size in `ink-muted`.
- Card titles are `card-title`, one line, sentence case.

### Space and layout

- The spacing scale is `space-xs` 4 · `space-sm` 8 · `space-md` 12 · `space-lg` 16 · `space-xl` 24 · `space-xxl` 32 · `space-xxxl` 48. Never a literal.
- Cards: padding `space-xl`, gap between cards `space-lg`, corners `radius-lg`.
- Size classes: compact under 600 dp (one column, gutter `space-lg`, floating nav pill), medium 600–1199 dp (two columns, gutter `space-xl`, collapsed rail), expanded from 1200 dp (up to four columns, gutter `space-xxl`, expanded sidebar). Content is at most 1160 px wide, centred in the space beside the sidebar.
- In a row, cards are the same height; a grid row is full: no card alone with empty space beside it.
- Touch targets are at least 48 × 48.

### Cards

- **Stat card** (`StatCard`): title, `kpi` number with unit, one `caption` or `body` sentence, one `accent-strong` link with an arrow. Optional state chip after the number.
- **Chart card**: title, one chart, an optional control (period) in the title row, at most one sentence under the chart.
- **List card**: title, rows with `body-strong` and `caption`, row actions appear on hover (web) or in the row's `⋯` menu, "All … →" link at the bottom.

### Charts

- Drawn with `fl_chart` through the app's chart widgets (`AreaChart`, `BarChart`, `GoalGauge`), so values, axes and interaction come from one library. A chart the library cannot express is a special case for the owner; the app never hand-draws a chart with a painter without that answer.
- Faint `hairline` grid at round values (0, 40, 80, 120), at most four lines; axis labels in `axis` and `ink-muted`.
- Bars have `radius-sm` tops and a vertical fade from full colour at the top to 55 % at the base.
- Area charts: a 2 px line, the area under it faded to transparent, the last point marked with a dot and its value.
- Fewer labels on a phone: compute the label step from the width so labels never touch.
- No data: show the empty state with a sentence, never empty axes.

### Maps

- Tiles from the server's tile address, dimmed toward `map-ground` and desaturated, in both themes.
- The route: a 14 px `route-glow` stroke blurred by 6 px, then a 4 px `accent-strong` line. Start: an `accent` dot. Finish: a `signal` dot with a `card` ring.
- Facts about the ride sit in a `glass` card at the bottom of the map, `radius-xl`.

### Navigation

- The sidebar and the rail list Activities, Routes, Plan, Progress, Workshop, Club; the phone's pill has five, Activities, Routes, Progress, Plan, Club, and the Workshop is a row under Profile's header there. Activities holds Next and Logbook; Plan holds Training (always, unless the operator turned auto training off; with the member's plan off it is a landing with *Set up auto training*), Goals, My Condition and, for a club's coach, the Athletes; Workshop is the rider's bikes, parts, service log and reminders.
- Phone: a floating `glass` pill with the destinations; the selected one sits on `accent-soft`. Sub-pages of a destination are a menu on the page title (a chevron next to it).
- From 1200 dp: the sidebar on `card`, with the `brand` wordmark, destinations that expand (Activities ▾, Plan ▾, Progress ▾, Club ▾; Routes and Workshop are one page each), and the privacy note, Profile and the account's controls at the bottom — there is no Settings entry, because no page answers it. The current page is `accent-soft`.
- Progress has one overview and four sub-pages, each built around one main chart: Overview ("How am I today and this week?"), Fitness (fitness, fatigue and form), Power (power curve and FTP), Totals (weeks, months, years) and Wellbeing (readiness and check-ins).
- A sub-page's title row carries the parent's name as a `caption` above the `page-title`.
- An overview page fits in about one screen. When it grows past that, a card moves to its own sub-page, not further down the page.
- One main action per screen, as a filled pill in the page header. Rare and destructive actions go in the header's `⋯` menu, destructive last, in `danger`.
- The `⋯` is a 48x48 round button on the `card` fill (`card-raised` on hover); the back arrow is 48x48 on the left of the same row; the parent's name (`caption`, ink-muted) sits above the title.
- The action and the `⋯` menu sit at the **end of the title row, level with the title**. They are never centred, never float over the content and never get a row of their own: a page whose buttons sit halfway across the header is a bug in the page scaffold, not a layout choice.

### The page frame

Every page is built the same way, so moving between pages never moves the furniture.

- **One scaffold.** Every routed screen is a `PageScaffold`: the title row (back arrow, the one main action, `⋯`), the caption of its parent, the `page-title`, a one-sentence sub-line, then cards. A page inside the shell and a page pushed over it use the same frame. The sub-line is never cut short: it wraps to as many lines as it needs at the width it is drawn in.
- **Two measures.** A page that is a dashboard or a grid of cards reads at the full measure, 1160 px (`AppLayout.contentMax`): Rides, Progress and its sub-pages, Goals, Training, Club, club rides, routes, athletes, bikes and a bike, ride detail. A page that is one form or one short list reads at the narrow measure, 720 px (`AppLayout.contentNarrow`), centred in the content area: sign-in's family at 440 px, import, profile, privacy, devices, two-factor, supporter, notifications, calendar feed, join, start and nearby clubs, plan a ride, a route and its forms, a club ride, the training setup, and the admin's Clubs and Settings. A page never picks any other width.
- **Cards are one padding.** Every card has the card padding (`space-xl`, 24 px). A card that draws its own rows (a list card) sets its padding to zero and gives the rows the same inset; no card is padded 16.
- **Named numbers.** A card in a list reads as a table of facts: a `caption` name over a body-weight number, in columns at least 110 px wide that fill the card (`FactGrid`). A number a page leads with is bigger (`StatCard`, `StatFigure`). A figure is never wrapped onto two lines: the columns reflow instead.
- **Rows of chips** scroll sideways when they are wider than the window and keep the chosen chip in view (`ChipRow`): a page never opens with its own chip cut off at the edge.
- **Buttons take their own width.** A button in a card sits at the start of its row at its natural width; only the pinned action at the foot of a form (`BottomActionBar`) spans the measure. An empty state may repeat the page's main action as one button; it never adds a second kind of action.
- **Sign-in's family** is left-aligned inside its 440 px column, as `.vm-auth` draws it: wordmark, caption, title, sentence, fields, then the pinned action.
- **Pages outside the shell** are the ones that must not show a destination: the sign-in family, and a full-screen map. Every other page, including "Clubs near you", lives inside the shell, so the sidebar or the pill is always where the rider left it.
- **Type is the scale.** Every text slot a screen reaches for is a size the scale names (40, 24, 17, 15, 13, 12); `titleLarge` is the card-title, `labelLarge` the body-strong, and the theme test fails on any other size.

### Motion

- Durations 120, 220 and 320 ms; a small spring for things that arrive (sheet, pill, chip), fast-out-slow-in for things that move.
- Everything stops when the system asks to reduce motion.

### Iconography

- Material Symbols, outlined at rest and filled when selected, 24 px, in `ink` or `ink-muted`; `on-accent-soft` when selected.
- Every icon-only button has a label for screen readers.
- The previews in this system draw simplified line icons in place of Material Symbols.

### In Flutter

- Colours map to `ColorScheme` as each token's note says; the rest live in the `VelomineColors` theme extension.
- Spacing and radii are `AppSpacing` and `AppRadius` in `lib/core/tokens.dart`; never a literal `EdgeInsets` or radius.
- Text styles come from `Theme.of(context).textTheme`; `kpi` and `stat` are added there as named styles.

## Rides

- [BulkUploadCard](rides/BulkUploadCard.md): Adding rides from files: the drop area on the Rides page, the target a drag shows over any page, and the one card that reports the run. Web only, `features/rides/bulk/`.
- [ImportPage](rides/ImportPage.md): Import from Strava: the progress of reading a Strava export ZIP on the server. Route `/rides/import/:id`, `features/rides/import/import_screen.dart`.
- [LiveRideBanner](rides/LiveRideBanner.md): A ride in progress, one tap from every screen but the recorder. Phone only, `features/recording/live_ride_banner.dart`.
- [RecorderSettingsSheet](rides/RecorderSettingsSheet.md): Recording settings: the recorder's own switch, in a sheet from the Record page's menu. Phone only, `features/recording/recording_screen.dart`.
- [RecordPhone](rides/RecordPhone.md): Record: start a ride on the phone, and the rides saved on it. Route `/record`, `features/recording/recording_screen.dart`. Phone only; the web has no recorder.
- [RecordingLivePhone](rides/RecordingLivePhone.md): Recording, live: the same Record page while a ride is in progress. `features/recording/recording_screen.dart` (`_LiveCard`).
- [NextPage](rides/NextPage.md): Next: what the rider can start from the phone. Route `/next`, `features/rides/next_screen.dart`.
- [RideDetailPage](rides/RideDetailPage.md): Ride: one ride with everything read from its file. Route `/rides/:id`, `features/rides/detail/ride_detail_screen.dart`.
- [RideTextSheet](rides/RideTextSheet.md): Name this ride: the member's own title and description, in a sheet from the ride's menu. `features/rides/ride_text_sheet.dart`.
- [RideTypeSheet](rides/RideTypeSheet.md): Ride details: surface, e-bike, where and commute, in a sheet from the ride's menu. `features/rides/ride_type_sheet.dart`.
- [RidesPage](rides/RidesPage.md): Rides: the rider's list of rides, newest first. Route `/rides`, `features/rides/rides_screen.dart`.
- [SoloClubBanner](rides/SoloClubBanner.md): Ride at your own pace: one line at the top of the Rides list for a rider in no club. `features/rides/rides_screen.dart`.
- [StrapPairingSheet](rides/StrapPairingSheet.md): Pair a heart-rate strap: the straps around the phone, in a sheet on the Record page. Phone only, `features/recording/recording_screen.dart`.

## Progress

- [FitnessPage](progress/FitnessPage.md): Progress → Fitness answers "Is my fitness going up?" with one big chart of fitness, fatigue and form, and below it the things that drive them.
- [PowerPage](progress/PowerPage.md): Progress → Power answers "What is my power profile?": the numbers riders train by on top, the power curve and best efforts under them.
- [ProgressDesktop](progress/ProgressDesktop.md): The Progress overview from 1200 dp: it answers only "How am I today and this week?", and every card opens the sub-page that answers the next question.
- [ProgressPhone](progress/ProgressPhone.md): The Progress overview on a phone (under 600 dp): the same cards as on the desktop in one column, the sub-pages as tabs at the top, and the glass nav pill floating over the bottom.
- [TotalsPage](progress/TotalsPage.md): Progress → Totals answers "What did I do each week, month and year?" with one chart and one table.
- [WellbeingPage](progress/WellbeingPage.md): Progress → Wellbeing answers "How do I feel, and why is my readiness what it is?". Wellbeing is health data: only the owner sees this page.

## Goals

- [EventsPage](goals/EventsPage.md): Events: the rider's races and sportives. Route `/progress/events`, opened from Goals, `features/progress/events_screen.dart`.
- [GoalsPage](goals/GoalsPage.md): Goals as a main destination: it answers "Am I hitting my goals?" with one GoalGauge card per goal and Add goal as the page's one main action.

## Training

Shown only to a rider who turned auto training on.

- [TrainingPage](training/TrainingPage.md): Training: today's session, this week, the goal. Route `/training`, `features/training/training_screen.dart`.
- [SessionPage](training/SessionPage.md): one planned session, and how it went. Route `/training/sessions/:id`, `features/training/session_screen.dart`.
- [TrainingSetupPage](training/TrainingSetupPage.md): three questions before auto training starts. Route `/training/setup`, `features/training/training_setup_screen.dart`.

## Club

- [AddRoutePage](club/AddRoutePage.md): Add a route: a full-page form. Route `/routes/new`, `features/routes/route_forms.dart`. Editing it afterwards is [EditRoutePage](routes/EditRoutePage.md).
- [AthletePage](club/AthletePage.md): Athlete: what one athlete shares with their coach. Route `/club/athletes/:id`, `features/coach/coach_athlete_screen.dart`.
- [AthletesPage](club/AthletesPage.md): Athletes: for a coach, the members who share with them. Route `/club/athletes`, `features/coach/coach_athletes_screen.dart`.
- [CalendarFeedPage](club/CalendarFeedPage.md): Calendar subscription: a private iCalendar address for the club's rides. Route `/club/calendar`, `features/calendar/calendar_feed_screen.dart`.
- [ClubPage](club/ClubPage.md): Club: the rider's club. Route `/club`, `features/club/club_screen.dart` and `features/club/widgets/`.
- [ClubRideDetailPage](club/ClubRideDetailPage.md): Club ride: one planned ride. Route `/club/rides/:id`, `features/calendar/club_ride_detail_screen.dart`.
- [ClubRidesPage](club/ClubRidesPage.md): Club rides: the club calendar. Route `/club/rides`, `features/calendar/club_rides_screen.dart`.
- [CoachRidePage](club/CoachRidePage.md): Shared ride: one ride an athlete shared, as their coach sees it. Route `/club/athletes/:id/rides/:rideId`, `features/coach/coach_ride_screen.dart`.
- [RouteSearchPage](routes/RouteSearchPage.md): Search the map: the routes a rider may see that start in view, with their own time for each. `features/routes/route_search_view.dart`.
- [RouteReportsPage](routes/RouteReportsPage.md): Reported routes: what riders reported and what a moderator hid. Route `/routes/reports`, `features/routes/route_reports_screen.dart`.
- [EditRoutePage](routes/EditRoutePage.md): Edit the route: its name, description and surface; the line is not editable. Route `/routes/:id/edit`, `features/routes/route_forms.dart`.
- [JoinClubPage](club/JoinClubPage.md): Join a club: with the code the owner shared. Route `/join`, `features/club/join_club_screen.dart`.
- [LocationPickerPage](club/LocationPickerPage.md): Pick a point: a club's place, a privacy zone's centre, a ride's meeting point or the rider's saved location. Pushed over the shell, `features/club/location_picker.dart`.
- [NearbyClubsPage](club/NearbyClubsPage.md): Clubs near you: discoverable clubs on this server, nearest first. Route `/clubs`, `features/club/nearby_clubs_screen.dart`.
- [NoClubPage](club/NoClubPage.md): Club, without a club: the same route `/club` for a rider who is in none. `features/club/club_screen.dart`.
- [PlanRidePage](club/PlanRidePage.md): Plan a ride: a full-page form. Routes `/club/rides/new` and `/club/rides/:id/edit`, `features/calendar/plan_ride_screen.dart`.
- [RouteDetailPage](club/RouteDetailPage.md): Route: one route. Route `/routes/:id`, `features/routes/route_detail_screen.dart`.
- [RoutesPage](club/RoutesPage.md): Routes: the rider's routes and the ones shared with them. Route `/routes`, `features/routes/routes_screen.dart`.
- [StartClubPage](club/StartClubPage.md): Start a club: name, location and whether riders nearby can find it. Route `/club/start`, `features/club/start_club_screen.dart`.

## Workshop

- [BikeDetailPage](bikes/BikeDetailPage.md): Bike: one bike, its parts and their wear, and its service. Route `/bikes/:id`, `features/bikes/bike_detail_screen.dart`, `service_section.dart`.
- [BikesPage](bikes/BikesPage.md): Workshop: every bike and what it needs. Route `/bikes`, the Workshop destination, `features/bikes/bikes_screen.dart`.

## Profile

- [PrivacyPage](profile/PrivacyPage.md): Ride privacy: what others see of the rider's rides. Route `/privacy`, `features/privacy/privacy_screen.dart`.
- [ProfilePage](profile/ProfilePage.md): Profile: the Workshop row, preferences, privacy, notifications and account. Route `/profile`, `features/profile/profile_screen.dart`.
- [ConditionPage](plan/ConditionPage.md): My Condition, a page of Plan: the rider's metrics, zones and training setup, moved out of Profile. Route `/condition`, the same screen with `condition: true`.
- [SessionsPage](profile/SessionsPage.md): Devices and sessions: every signed-in device. Route `/profile/sessions`, `features/profile/sessions_screen.dart`.
- [SupporterCelebration](profile/SupporterCelebration.md): Licence activated: the one bespoke screen, shown once after a supporter key is accepted. Route `/profile/supporter/activated`, `features/supporter/supporter_celebration_screen.dart`.
- [SupporterPage](profile/SupporterPage.md): Supporter: activate a supporter licence. Route `/profile/supporter`, `features/supporter/supporter_activation_screen.dart`. After it the bespoke celebration screen plays (`supporter_celebration_screen.dart`, route `/profile/supporter/activated`).
- [TwoFactorPage](profile/TwoFactorPage.md): Two-factor sign-in: turn the authenticator on or off. Route `/profile/two-factor`, `features/profile/two_factor_screen.dart`.

## Inbox

- [NotificationsPage](inbox/NotificationsPage.md): Notifications: the rider's inbox. Route `/notifications`, opened from the bell in the rail or the phone header, `features/notifications/notifications_screen.dart`.

## Sign-in

- [ForgotPasswordPage](sign-in/ForgotPasswordPage.md): Reset your password. Route `/forgot-password`, `features/auth/forgot_password_screen.dart`. Never says whether the address has an account.
- [RegisterPage](sign-in/RegisterPage.md): Create an account. Route `/register`, `features/auth/register_screen.dart`. After it: "Your account is ready", or that an admin has to approve it, or the email link to confirm.
- [ResetPasswordPage](sign-in/ResetPasswordPage.md): Choose a new password, from the emailed link. Route `/reset-password`, `features/auth/reset_password_screen.dart`.
- [ServerSetupPhone](sign-in/ServerSetupPhone.md): Server: the phone's first screen, choosing which Velomine server to use. `features/auth/server_setup_screen.dart`. The web app is always on its own server and skips it.
- [SignInPage](sign-in/SignInPage.md): Sign in. Route `/sign-in`, `features/auth/sign_in_screen.dart` inside `auth_page.dart`.
- [VerifyEmailPage](sign-in/VerifyEmailPage.md): Confirm your email: the link from the sign-up email. Route `/verify-email`, `features/auth/verify_email_screen.dart`. While it checks: "Confirming your address…"; an expired link offers Send a new link.

## Admin

- [AdminAccountsPage](admin/AdminAccountsPage.md): Admin → Accounts. `features/admin/accounts_tab.dart`.
- [AdminClubsPage](admin/AdminClubsPage.md): Admin → Clubs. `features/admin/clubs_tab.dart`.
- [AdminOverviewPage](admin/AdminOverviewPage.md): Admin → Overview. Route `/admin`, `features/admin/admin_screen.dart` and `overview_tab.dart`. For server admins only, from the account menu.
- [AdminSettingsPage](admin/AdminSettingsPage.md): Admin → Settings. `features/admin/settings_tab.dart`.

## Cards

- [GoalGauge](cards/GoalGauge.md): One goal on one card: a half-circle gauge with the percentage, the current value against the target, and one sentence that says what is left.
- [StatCard](cards/StatCard.md): One fact on a card: a title, one big number, one sentence that explains it, and one link to its details.

## Charts

- [AreaChart](charts/AreaChart.md): One value over time as a line with a fading area under it, the latest point marked with its value.
- [BarChart](charts/BarChart.md): A total per period (week, month, year) as rounded bars that fade toward the base, with the current period in the accent.

## Controls

- [Controls](controls/Controls.md): The four controls every page draws from: the main action, the period selector, the sport filter and the page menu.

## Maps

- [RouteMap](maps/RouteMap.md): A ride's route on a dimmed map, drawn as a glowing line, with the ride's facts on a glass card over the bottom of the map.

## Navigation

- [NavPill](navigation/NavPill.md): The phone's main navigation: a floating glass pill with Activities, Routes, Progress, Plan and Club, above the content and the safe area.
- [Sidebar](navigation/Sidebar.md): The navigation from 1200 dp: the wordmark, the main destinations, and the privacy note, Profile and the theme, notifications and account controls at the bottom. There is no Settings entry.
