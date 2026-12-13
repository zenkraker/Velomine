---
title: Summary tiles and status filters on the coach's Athletes page
milestone: 0.4.0
area: app
status: ready
value: coach
effort: 1 day
risk: low  # read-only, from what the coach already sees
---

## Story

As a coach, I want to see at a glance how many athletes are on track or behind this week, and to show only those, so that I can find who needs me first. Stitch draws both on "Plan - Athletes" (Web and App, Coach).

## Acceptance criteria

- [ ] The Athletes page opens with Stitch's summary tiles, counted from the athletes' cards the coach already gets. An athlete who shares nothing counts only as "not shared".
- [ ] Status filters (all, on track, behind, not shared) narrow the list, as Stitch draws them; the choice is kept in the address.
- [ ] No new server data: if a tile needs a number the coach cannot see today, it is left out and written under Open questions.
- [ ] Tests against the real server for the counts and for each filter.

## Out of scope

- "Adjust plan" and the coach code (owner: not wanted).

## Open questions

- None.
