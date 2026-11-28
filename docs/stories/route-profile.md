---
title: Every route is measured once into a profile
milestone: 0.3.0
area: routes
status: draft
value: rider
effort: 6 days
risk: medium  # new formulas that docs/training-models.md must match, and a version that triggers re-measuring
---

Blocked by: `pgvector-postgres-image`.

## Story

As the system, I want each route measured once when it is saved, so search can compare routes by what they are. See `docs/adr/0002-route-search-by-profile-vector.md`.

## Acceptance criteria

- [ ] Saving a route stores its profile: distance at each gradient band, climbing per kilometre, steepest sustained gradient, longest steady climb, loop or out-and-back, bounding box, and an estimated moving time at one fixed reference effort, as a vector plus ordinary columns for the exact filters.
- [ ] The profile is the same for every rider and holds no real rider's time, power or heart rate; a route made from an activity uses only that activity's line and elevation.
- [ ] A route-analysis version is stored with the profile, and a worker re-measures routes whose version is old after it is raised, only where `VELOMINE__BACKGROUND__ENABLED` is `true`.
- [ ] The same function measures a ride's line, so a ride can be compared with routes; rides are never stored as vectors.
- [ ] S1 to S3 of `docs/training-models.md` (reference time, easy and hard, the 18-number vector) are implemented as written, each with a test against its worked values (flat 28.4, 5 % 9.6, 8 % 6.3, 10 % 5.1 km/h, within 0.1).
- [ ] A line with no elevation gets a profile without gradient fields, and search treats it as unknown, never as flat.
- [ ] A route's estimated time is shown on its page as an estimate, with the effort it assumes.

## Out of scope

- Search, the map and intents (the next stories).

## Open questions

- None. (Approved 28 Nov by the owner and written in `docs/training-models.md` S1–S3: the reference rider and effort, the 6 km/h floor, the 200 m and 500 m windows, the eight gradient bands and the vector's caps.)
