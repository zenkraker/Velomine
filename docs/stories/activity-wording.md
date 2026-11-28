---
title: The app says "activity" where it said "ride"
milestone: 0.3.0
area: app
status: draft
value: rider
effort: 2 days
risk: low  # strings, route names in the design docs and tests; no API or database change
---

## Story

As a rider, I want one word for what I recorded and what my club plans, so "ride", "route" and "club ride" stop meaning different things on the same screen. See `docs/adr/0003-activity-in-the-app-ride-in-the-code.md` and `GLOSSARY.md`.

## Acceptance criteria

- [x] No user-facing string in `app_en.arb` says "ride" for a recorded or planned thing; they say "activity", "Club activities" and "Logbook" as `GLOSSARY.md` defines them.
- [x] `app_it.arb` carries the same change (*attività*, *Attività del club*, *Diario*), and a test fails when a key exists in one file and not the other.
- [ ] A recorded activity with no route still reads as an activity everywhere (list, detail, share view), never as a route.
- [x] The design pages under `docs/design/pages/rides/` and `club/` use the new words, and `docs/design/values.md` and `README.md` do too.
- [x] No endpoint path, DTO, table or code identifier changes, and `just api-client` produces no diff.
- [x] Notifications and emails that name a ride use "activity" in both languages.

## Out of scope

- Renaming `Ride` in code, the API or the database (ADR 0003).
- The sidebar structure (`navigation-regroup`).

## Open questions

- None. (Answered 28 Nov by the owner: *Diario* for Logbook and *Prossime* for Next.)

## Notes

- Not yet verified: the route-less activity criterion. The strings that mention a route appear only when a route exists, but no screen for an activity without a route was checked in the list, the detail or the share view. Check it in the running app.
- Left as they are, outside this story's ARB and design scope: the server's training session names (`Easy ride` and `Giro tranquillo` in `src/Velomine.Server/Features/Training/Recipes.cs`), and the `ride` log messages, which are code.
- Server sentences the app shows as they arrive (ProblemDetails messages about a ride, and the goal and sharing validation messages) were reworded as well.
