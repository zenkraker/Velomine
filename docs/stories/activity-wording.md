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

- [ ] No user-facing string in `app_en.arb` says "ride" for a recorded or planned thing; they say "activity", "Club activities" and "Logbook" as `GLOSSARY.md` defines them.
- [ ] `app_it.arb` carries the same change (*attività*, *Attività del club*, *Diario*), and a test fails when a key exists in one file and not the other.
- [ ] A recorded activity with no route still reads as an activity everywhere (list, detail, share view), never as a route.
- [ ] The design pages under `docs/design/pages/rides/` and `club/` use the new words, and `docs/design/values.md` and `README.md` do too.
- [ ] No endpoint path, DTO, table or code identifier changes, and `just api-client` produces no diff.
- [ ] Notifications and emails that name a ride use "activity" in both languages.

## Out of scope

- Renaming `Ride` in code, the API or the database (ADR 0003).
- The sidebar structure (`navigation-regroup`).

## Open questions

- None. (Answered 28 Nov by the owner: *Diario* for Logbook and *Prossime* for Next.)
