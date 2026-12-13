---
title: The recorder follows a chosen route, Routes has Ride this and Picked, and the coach sees the plan
milestone: 0.3.0
area: routes
status: ready
value: rider
effort: 3 days
risk: medium  # touches the Android recorder screen and the coach view of member data
---

Blocked by: 05, 06, 07

## Story

As a rider, I want to choose the route to follow when I start recording, and to pick routes from anywhere with *Ride
this*; as a coach, I want to see my athlete's goals, values and week.

## Design (Stitch, source of truth)

Project `16539697852826241870`, `stitch-v2` MCP:

- Home — Record (rework, App) `screens/activities-record-rework-app/ActivitiesRecordReworkApp.html`
- Routes (Web · Compact / App · Compact) `screens/routes-web-compact/…`, `screens/routes-app-compact/…`
- Route Detail (Web/App) `screens/route-detail-web/…`, `screens/route-detail-app/…`
- Home — Activity Detail (rework, Web/App) `screens/activity-detail-rework-web/…`, `…-app/…`
- Club — Athlete (rework, Web/App) `screens/club-athlete-rework-web/…`, `…-app/…`

## Acceptance criteria

- [ ] Recorder (Android): a *Route* row above Start ("Route: None ▾") lists today's club activity route, the event's
      route on the event's own day only, and the rider's picks; the chosen route draws its line on the live map. After
      a recording, *Activity details* (Surface, Where, E-bike, Commute, all optional) and *Save activity*.
- [ ] Routes: *Ride this* on every route, in the list and on the route page. On Android it opens the recorder with that
      route chosen; everywhere it adds the route to the picks. A *Picked* filter beside All routes, My routes and
      Shared routes, with a count ("Picked (2)"), where the rider removes a pick.
- [ ] Activity page: charts show only when the ride has their data; W′ balance, zone charts, TRIMP, decoupling and
      efficiency start folded under *Show all details* and stay open once opened; suggestions measured on the ride
      appear there ("New FTP 268 W · Use"); TRIMP is described as Edwards'.
- [ ] Club › Athletes › an athlete: with the existing grant, the KPI strip, the values and this week's sessions,
      read-only (05). A session made easy reads "Made easy after today's check-in"; the reason only with a wellbeing
      grant.
- [ ] Every string in both ARB files; widget tests against the real server (the recorder hardware is faked, as today).

## Out of scope

- Sending a route to a bike computer.

## Open questions

- None.

## Notes
