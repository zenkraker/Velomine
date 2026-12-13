---
title: An event can be prepared for and carry a route's numbers
milestone: 0.3.0
area: training
status: ready
value: rider
effort: 2 days
risk: medium  # new columns on training_events and a preparation window the planner will read
---

Blocked by: —

## Story

As a rider, I want to switch on *Prepare for this event* and attach the event's route, so that my plan builds up to
it with the right distance and climbing, without ever sending me to ride the event's own roads.

## Acceptance criteria

- [ ] `training_events` gets nullable or defaulted columns, added by an additive migration: `prepare` (bool, default
      false), `route_id` (a Velomine route), `longest_climb_m` and `expected_time_s`. The existing `distance_m` and
      `elevation_gain_m` stay.
- [ ] Attaching a route (`routeId` in the event request) fills distance, climbing and longest climb from the route.
      Without a route the rider types distance, climbing and expected time. A route the rider cannot see is refused
      with 404.
- [ ] Each event in `GET /api/v1/training/events` carries, when `prepare` is on: the preparation start date, the
      number of weeks (12 by default, shorter when the event is closer: "6 weeks to go"), the current week ("week 7 of
      12"), and the share done (Auto: share of planned sessions done in the preparation weeks; Manual: share of
      preparation weeks whose weekly values were met). The rules are written in `docs/training-models.md` first, with
      a test against known values.
- [ ] Only the nearest future event with `prepare` on is marked as the one that steers the plan (`steersPlan: true`);
      a second prepared event is listed as a goal but does not steer.
- [ ] Expected time without a typed one comes from the rider's usual speed on similar rides; this is the only place a
      speed is used.
- [ ] Another member can neither read nor change a rider's events (the existing test covers the new fields only if it
      would fail without them; add one assertion for `route_id` if not).
- [ ] The new columns are in the export; deletion already covers the row.
- [ ] `Description(...)` declared; `just api-client` regenerated.

## Out of scope

- The planner using the event (04); the app's event form (09); offering the event's route for training (never).

## Open questions

- None.

## Notes
