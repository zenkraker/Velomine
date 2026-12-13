---
title: A rider keeps up to three long-term goals
milestone: 0.3.0
area: training
status: ready
value: rider
effort: 2 days
risk: medium  # a new member-data table: export and deletion must follow in the same change
---

Blocked by: —

## Story

As a rider, I want to keep up to three long-term goals, each with a starting value and a target, so that Velomine can
show how far I have come and build my plan toward them.

## Acceptance criteria

- [ ] A new table (schema `training`) holds a rider's long-term goals: kind (`fitter`, `faster`, `endurance`), the
      measure it reads (fitness, best 20 min power in W, longest ride in m), the starting value, an optional target and
      when it was created. At most one goal per kind and at most 3 per rider, enforced in the database.
- [ ] `GET /api/v1/training/long-term-goals` lists the rider's goals, each with its starting value, target, current
      value and percentage, where percentage = (now − start) / (target − start), clamped to 0–100, and null when the
      goal has no target or no current value.
- [ ] *Get fitter* reads fitness (the CTL of `docs/training-models.md`); *Ride faster* reads the best 20 min power of
      the last 90 days; *Build endurance* reads the longest ride of the last 90 days. A goal without its data (no
      power meter for *Ride faster*) has a null current value and null percentage, never average speed.
- [ ] Each goal in the list carries a suggested target from the rider's history (for *Ride faster*: the best 20 min
      plus 7%, rounded to 5 W; for *Build endurance*: the longest ride plus 25%, rounded to 5 km; for *Get fitter*:
      fitness plus 10, rounded), so the app can say "Your best 20 min is 262 W. Aim for 280 W?". The rules are written
      in `docs/training-models.md` first, as Velomine's own, with a test against known values.
- [ ] A goal without a target carries its 90-day trend (for example "longest ride ↑ 15 km in 90 days") as a number.
- [ ] `POST` adds a goal (its starting value is the current value at that moment), `PUT /{id}` changes its target,
      `DELETE /{id}` removes it. A fourth goal, or a second goal of the same kind, is refused with 409 and a
      ProblemDetails the app can name.
- [ ] Another member can neither read nor change a rider's goals (test).
- [ ] The goals are in the member's data export and are deleted with the account.
- [ ] Every endpoint declares what it accepts and returns with `Description(...)`; `just api-client` regenerated.

## Out of scope

- The goal sentence reader (02), the planner using the goals (04), any app screen (07–09).
- The existing `analytics.goals` (weekly, monthly and yearly values) stay as they are.

## Open questions

- None.

## Notes
