---
title: The sidebar is Activities, Routes, Training, Progress, Goals, Workshop and the club
milestone: 0.3.0
area: navigation
status: draft
value: rider
effort: 3 days
risk: medium  # every screen's entry point moves; the phone's bottom navigation must agree
---

Blocked by: `activity-wording`.

## Story

As a rider, I want past activities, routes and bikes in separate places, so I do not look for a route under "Rides" or for maintenance under "Bikes".

## Acceptance criteria

- [ ] The sidebar reads Activities ▾ (Next, Logbook), Routes, Training (only with auto training on), Progress ▾, Goals, Workshop, and the club ▾ (Members, Club activities, Sharing), as in `GLOSSARY.md`.
- [ ] Logbook is the list that was "All rides"; its address and behaviour do not change except the label.
- [ ] Routes is a top-level entry that is visible to a rider with no club.
- [ ] Workshop holds what Bikes held (bikes, parts, service log, reminders) and nothing else; its Italian label is *Officina*.
- [ ] The phone's bottom navigation and the sidebar show the same destinations; a test compares them.
- [ ] `docs/design/pages/navigation/Sidebar.md` and `NavPill.md` describe the new structure before the code does.
- [ ] A section that holds the current page opens by itself, as today.

## Out of scope

- Next's content (`next-and-start`) and the routes screens themselves.

## Open questions

- None.
