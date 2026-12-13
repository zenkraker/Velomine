---
title: Velomine opens on Home, and the navigation has five destinations
milestone: 0.3.0
area: home
status: ready
value: rider
effort: 3 days
risk: high  # the router, the sidebar and the phone pill all change; old links must still land somewhere
---

Blocked by: 01, 03, 04, 06

## Story

As a rider, I want Velomine to open on what to ride today and how I am doing, each card leading to its page, so that
I don't start from the logbook.

## Design (Stitch, source of truth)

Project `16539697852826241870`, read with the `stitch-v2` MCP (`canvas_list`, then `file_get` on the `sourceUri`):

- Home (Web) `screens/home-rework-rider-b-web/HomeReworkRiderBWeb.html`, Home (App)
  `screens/home-rework-rider-b-app/HomeReworkRiderBApp.html`
- Home — First visit (rework, Web/App) `screens/home-rework-first-visit-web/…`, `…-app/…`
- Home — Auto off on server (rework, Web/App) `screens/home-rework-server-off-web/…`, `…-app/…`
- Home — Activities (rework, Web/App) `screens/home-activities-rework-web/…`, `…-app/…`
- Kit · Menus and navigation, Kit · Cards and blocks (shared parts)

## Acceptance criteria

- [ ] Five destinations, in this order, on the phone pill and in the sidebar: Home, Routes, Plan, Progress, Club.
      Workshop stays where it is. Home has two pages, Home · Activities (*Home ▾ Activities* in the sidebar, *Home |
      Activities* chips on the phone). Plan has Training · My Condition; Progress has Totals · Fitness · Power ·
      Wellbeing; Club keeps its pages.
- [ ] Velomine opens on Home after sign-in. Old addresses (Activities, Next, Progress › Overview, the Goals and Events
      pages, the auto-training setup) redirect to their new home, so bookmarks and notifications still land.
- [ ] Activities › Next and Progress › Overview are removed; the Activities logbook is unchanged under Home.
- [ ] Home's main action is *Upload activity* on web and iOS (the same popover as on Activities) and *Record* on
      Android, which opens the recorder.
- [ ] Today, full width, information only with no buttons: today's session (Auto), a joined club activity with its
      route's name, an event on its day; otherwise "Nothing planned for today. Browse routes →". A ride in progress
      keeps its banner above Today.
- [ ] Then the leading goal (the steering prepared event during its preparation, otherwise the first long-term goal,
      otherwise no card), This week (against the weekly values, or the 12-week average), Latest activity (with "2
      bests" when it set records), Readiness (or "Check in to see your readiness · Check in →"), Next event. Each card
      opens its page. *All activities →* and *All totals →* at the foot.
- [ ] Web: Today spans the width and the others sit in a two-column grid in that order. Phone: Today, Latest
      activity, leading goal, This week, Readiness, Next event.
- [ ] First visit: Today, one welcome card "Bring in your rides" (*Upload files*, *Import from Strava*, and on Android
      *Record a ride*), then "Add a goal to see how you're doing · Goals →". Auto off on the server: no session card.
- [ ] `HomeViewModel` and `HomeState`; every string in `app_en.arb` and `app_it.arb`; widget tests against the real
      server for the states above.

## Out of scope

- Plan, Progress and recorder pages (08–12): they keep working where they are, reached through the new navigation.

## Open questions

- None.

## Notes
