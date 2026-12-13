---
title: Picked routes can be listed, and today's event comes with its route
milestone: 0.3.0
area: routes
status: ready
value: rider
effort: 0.5 day
risk: low  # one flag, one filter and one more item in an existing answer
---

Blocked by: 03

## Story

As a rider, I want to see the routes I picked in one list, and to find my event's route in the recorder on the
event's own day, so that I can follow the right line when I ride.

## Acceptance criteria

- [ ] Each route in `GET /api/v1/routes` carries `picked` (the caller has a row in `routes.route_picks` for it).
- [ ] `GET /api/v1/routes?picked=true` lists only the caller's picks; the answer's count works with it.
- [ ] `GET /api/v1/next` (GetNext) adds the event on its own day, with its attached route (03). On any other day,
      including the preparation weeks, the event's route is not there.
- [ ] One test per new behaviour; another member's picks never show (the picks are per caller, so the existing route
      tests cover isolation unless the filter could leak: then one assertion).
- [ ] `Description(...)` declared; `just api-client` regenerated.

## Out of scope

- The recorder route row and the Picked filter in the app (12).

## Open questions

- None.

## Notes
