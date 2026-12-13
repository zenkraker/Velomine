---
title: Plan and Progress rework — map
milestone: 0.3.0
area: plan, progress, home
status: blocked
value: rider
effort: about 4 weeks
risk: high  # new navigation, two new tables and a planner change; every page of Plan and Progress moves
---

## Story

As a rider, I want every page to answer one question and every number to be changed in one place, so that I know
where to go, what to ride today and how I am doing.

Today a rider's numbers can be changed from up to four places, "goal" means two different things, events and the
auto-training switch each have two homes, and opening the app shows the logbook instead of what to ride next.

## The model

- **Goals** are long-term, at most 3, each optional and each with a target number: *Get fitter* (fitness),
  *Ride faster* (best 20 min power) and *Build endurance* (longest ride).
- **Events** have a date. An event counts as a goal only when the rider switches on *Prepare for this event*. Only
  the nearest prepared event steers the plan.
- **The approach** is Manual or Auto. Manual: the rider sets their own **values** (time, distance, climbing, rides)
  per week, month or year; these are today's `analytics.goals` rows, renamed "values" in the UI only. Auto: Velomine
  sets the weekly values and builds the sessions; monthly and yearly values stay the rider's own.
- **My Condition** holds every number Velomine calculates with (FTP, CP and W′, heart rates, weight, year of birth).
- **Home** is where Velomine opens. **Plan** is where the rider sets things; **Progress** reads what happened and has
  no forms.
- **Sessions describe the shape of the ride, never a route or a speed.** The event's route is used only for its
  numbers.

## Navigation

Five destinations, in this order, on the phone pill and in the sidebar: **Home, Routes, Plan, Progress, Club.**
Workshop stays where it is.

- Home: Home · Activities (the logbook, unchanged). Velomine opens on Home after sign-in.
- Plan: Training · My Condition. Plan opens on Training. Goals and Events are settings pages of Training.
- Progress: Totals · Fitness · Power · Wellbeing. Progress opens on Totals.
- Club: Members · Club activities · Sharing · Athletes (coaches only).

## Design

The Google Stitch project *Velomine Design System* (id `16539697852826241870`, a Canvas project: read it with the
`stitch-v2` MCP tools `canvas_list` and `file_get`) is the source of truth for every screen of this effort. Each
child story names its screens. Words, order, layout and states come from there; colours, sizes and type come from
`docs/design/tokens.json` through the theme, as always.

## Children

Server first, then the app. A child is unblocked when every story it lists under "Blocked by" has shipped.

| # | Story | Blocked by |
|---|-------|-----------|
| 01 | Long-term goals | — |
| 02 | Goal sentence reader | 01 |
| 03 | Events with preparation and a route | — |
| 04 | The planner follows goals and the prepared event, and sessions get a shape | 01, 03 |
| 05 | A coach sees the athlete's plan | 04 |
| 06 | Picked routes and the event of the day | 03 |
| 07 | Navigation and Home | 01, 03, 04, 06 |
| 08 | Plan › Training and the session page | 04, 07 |
| 09 | Training › Goals and Training › Events | 02, 03, 08 |
| 10 | Plan › My Condition | 07 |
| 11 | Progress: Totals, Fitness, Power and Wellbeing | 10 |
| 12 | Recorder route row, Routes *Ride this* and Picked, Activity page, coach athlete view | 05, 06, 07 |
| 13 | A rider sets their own critical power and W′ | 10, 11 |
| 14 | Each rule of the rework is written once | — |

## Out of scope

- A "Climb more" goal; sending a session to a bike computer; light-theme screens beyond what the theme already gives.

## Notes
- 01 shipped in this commit: long-term goals (`training.long_term_goals`, `/api/v1/training/long-term-goals`), with current value, percentage, suggested target and 90-day trend worked out on read (G2).
- 02 shipped: `POST /api/v1/training/long-term-goals/read` reads one sentence (English or Italian) into goal chips, the conflict `faster_less_time`, `couldNotUse` and `full`; an existing goal gets a change-target chip (number in the sentence, else the suggestion).
- 03 shipped: events carry `prepare`, `route_id`, `longest_climb_m`, `expected_time_s` and `prepare_started_on`; `GET /api/v1/training/events` adds the preparation window, week, share done, expected time and `steersPlan` (rules in `docs/training-models.md` G3). On a change (PUT), absent `prepare`, `routeId` and `expectedTimeS` keep their stored value; `removeRoute: true` detaches the route and `expectedTimeS: 0` clears the typed time.
- 04 shipped: the plan's goal is derived on the server (G4: the steering event, else faster, fitter, endurance, else keep; a goal an older app sends stands until one overrides it), `goal` in the setup is optional, and the week carries `builtFor`, `used` and per session `aboutDistanceM`, `aboutClimbingM`, `effort` and `flatAlternative` (W7). Adding, changing or removing a long-term goal, or an event, builds the week again from today when it changes the derived goal (`PlanGoal.ReplanIfChangedAsync`); `aboutClimbingM` is null when no ride has climbing recorded and no event steers.
- 05 shipped: `GET clubs/{clubId}/athletes/{userId}/plan` adds `planOn`, `builtFor`, `longTermGoals`, `values` and per session `madeEasy`, `easyReason` (wellbeing grant only), `distanceM` and `climbingM`; a Manual athlete with goals or values answers 200 with `planOn: false`, no sessions, goal "keep" and 0 hours.
- 06 shipped: `GET routes` carries `picked` and takes `?picked=true`; `GET next` adds `events` (`NextEventItem`: id, name, kind, `route` or null when no longer visible) for the events dated the rider's local today.
- 07 shipped: Home, Routes, Plan, Progress and Club are the five destinations (Home = Home · Activities, Plan = Training · My Condition, Progress = Totals · Fitness · Power · Wellbeing); the app opens on `/home`, a cards page that replaces Activities › Next and Progress › Overview; `/rides`, `/next` and `/progress` redirect; Goals, Events and the auto training setup keep their addresses until 09. No server change.
- 08 shipped: Plan › Training is one page with a Manual | Auto switch (Auto marked Experimental, hidden when the operator turned auto training off), a KPI strip, Your values (backed by `analytics.goals`), Manual hints with a one-tap event aim (G5, app-side), Auto's Today, sessions and What the plan used, and the plan's two questions as a card after the "Auto training is experimental" dialog; the session page shows time, about distance and climbing, effort and the flat-area line. `/training/setup` redirects to Training; the setup page and the "Auto training is off" landing are gone. The server adds, additively, `aimWeeklyMinutes` and `aimLongRideMinutes` to events (G5, `EventPreparation.Aim`) and `rideName`, `rideDistanceM` and `rideClimbingM` to the week's sessions (one query for the week).
- 09 shipped: Training › Goals (`/training/goals`: one sentence field shared with the route search, chips to confirm, goal cards with a suggested target, the no-power-meter note) and Training › Events (`/training/events`: next first with days to go and type, the form with a route from the library or a GPX file, typed numbers, expected time and the Prepare for this event switch with its preparation line) replace the old Goals and Events pages; `/goals` and `/progress/events` redirect. No server change.
- 12 shipped: the recorder has a Route row above Start (today's club activity, the event's route on its day, the picks), draws the chosen line and ends in Save activity with optional Surface, Where, E-bike and Commute; Routes has Ride this (records on Android, else picks) and a Picked (N) filter; the activity page folds W′ balance, zones, TRIMP, decoupling and efficiency under Show all details (remembered per device) and shows "New FTP N W · Use"; the coach's athlete view shows the KPI strip, values and this week's sessions read-only. The server adds, additively, `TrainingBuiltFor.eventShareDonePercent`, so the coach reads the preparation share from the server.
- 10 shipped: Plan › My Condition is its own page (`MyConditionViewModel`, `/condition`): FTP with W/kg, its source and *History →*, the heart rates, weight and year of birth, each saved when left with a source line; pending FTP and heart-rate suggestions sit under their field with *Use*; zones read from `GET accounts/me/zones` (P4 seven zones, H5 from a typed or measured threshold else H4) as "Power · 7 zones from FTP 255 W". Profile keeps the name and the preferences; the FTP reminder card (Power), the heart-rate suggestion card (Fitness), *How I ride*, the first-sign-in rider-mode question and Profile's auto-training switch are gone, and an account that never chose a mode now shows everything. On the server, power zone limits now round half watts up (`MidpointRounding.AwayFromZero`), the same on the profile and on the ride; no column dropped.
- 13 server half shipped: `PUT` and `DELETE /api/v1/accounts/me/critical-power` (rider's own CP 50-600 W and W′ 3-50 kJ, kept as three nullable columns on the user); every W′ balance and the rider card use them instead of the fit; additive fields `PowerCurveResponse.riderCriticalPowerW|riderWPrimeJ|riderCriticalPowerSetAt`, `RideResponse.wPrimeSetByRider`, `RiderCardResponse.criticalPowerSetAt`; in the export. App half waits for 10 and 11.
- 11 shipped: Progress is Totals (every row adds up its week, the year's four figures on top, the dashed line is the rider's value for the period else the average, labelled either way, no label on the current bar), Fitness (Aerobic efficiency over 8 weeks from the existing `analytics/training` series, with *Add numbers in My Condition →*), Power (read-only FTP and critical power cards with *Change →* to My Condition, VO2max, power curve and Best efforts that open their rides; "Power needs a power meter" when no ride in the last two years has power (a shorter range with none shows an empty curve); the Your numbers card and the Whole rider card are gone) and Wellbeing (the consent card replaces the page before consent; *Manage consent →* in the menu opens Profile once given). The server adds, additively, `rideId` to each power curve point (the coach's curve leaves it empty); `rider-card` stays on the server, unused.
- 14 shipped: each rule written once. Steering event (`PlanGoal.PreparedAhead`, usual speed read once per request), goal sentence reading shares `RouteIntents` (negation: "I don't want to ride faster" reads nothing), `SessionRides`, `GetProfile.NewestFtpAsync`, picked routes (`RouteQueries.PickedBy`, `?picked=true` now latest pick first); app: `PlanWeek` is the one "this week against the plan" (planned sessions only, ridden minutes of their rides; `TrainingWeekSession.riddenMinutes` added), plus `daysUntil`/`daysToGo`, `distanceFactor`/`elevationFactor`, `distanceClimbLine`, `fractionOf`, `SessionDayCard`, `steeringEvent`, `requestFromDraft`. Left: M7 (readiness band words, `progress/readiness_card.dart`) and `progress/totals_chart.dart` (its own mile/foot factors), L7/L8 in `progress/` and `rides/detail/`, for after stories 10, 11 and 13; M8 (Home reloads what Training loads: Home needs 12 weeks of totals and its own operator gate, and sharing the keep-alive state would make Training flicker on a Home refresh); M11 (the recorder's details to ride type mapping exists once, in `_applyPending`; the sheets differ in options); Home's Today card (M6) is a different design from the day cards.
- 13 shipped: Plan › My Condition has Critical power (W) and W′ (kJ) under Power, saved together once both are valid (both emptied goes back to the fit) with "Set by you on {date}" or "Leave empty to use the fit"; Progress › Power's Critical power card is read-only and its *Change →* (on the phone under the figure of the FTP card) opens My Condition scrolled to those fields; the activity page says "the reserve you set" when `wPrimeSetByRider`; a coach's athlete page has a read-only Critical power card that says "Set by the rider on {date}" or the fit's source. App only, no server change.
