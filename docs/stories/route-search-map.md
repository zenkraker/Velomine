---
title: I find routes on a map and see what each costs me
milestone: 0.3.0
area: routes
status: draft
value: rider
effort: 6 days
risk: medium  # a query across other riders' routes; the visibility filter must sit inside it
---

Blocked by: `routes-personal`, `route-profile`.

## Story

As a rider, I want to pan a map and see the best routes in view, with the time and effort each would take me, so I can choose where to ride.

## Acceptance criteria

- [ ] Routes holds My routes and a map search of routes I may see (mine, my club's, everyone's); panning or zooming runs the search for the visible area after the movement stops.
- [ ] The map shows at most 50 routes, best fit first, as start pins that open the line, with a list beside it; start points already follow the owner's privacy zones.
- [ ] The visibility rule is part of the same query: a route I may not see is never returned, ranked or counted. A test proves it for each audience and for a rider with no club.
- [ ] Exact controls sit beside the map: time or distance, surface, and "rideable at my easy effort". Each card shows my estimated time and effort, worked out from my FTP and weight at search time and never stored.
- [ ] A rider with no FTP or weight sees the reference estimate, labelled as such.
- [ ] Hidden routes (`routes-moderation`) are excluded once that story ships.
- [ ] The search is rate limited and its query text is never logged.

## Out of scope

- Typing a sentence (`route-search-intents`), popularity ranking, heatmaps.

## Open questions

- None.
