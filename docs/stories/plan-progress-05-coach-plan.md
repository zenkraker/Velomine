---
title: A coach sees an athlete's goals and values beside this week's sessions
milestone: 0.3.0
area: coach
status: ready
value: club
effort: 1 day
risk: medium  # member data read by someone else: grant, view log and club isolation must hold
---

Blocked by: 04

## Story

As a coach with a training grant, I want to see my athlete's goals and values beside this week's sessions,
read-only, so that I can follow their plan without asking.

## Acceptance criteria

- [ ] The existing `GET clubs/{clubId}/athletes/{userId}/plan` (`Features/Coach/CoachPlan.cs`) keeps its grant (rides,
      coaches audience), its view log entry and its 404s, and adds, additively: the athlete's long-term goals with
      their percentages (01), their weekly, monthly and yearly values with what is done, what the week is built for
      (04), and for each ridden session the ride's distance and climbing.
- [ ] A Manual athlete (plan off) no longer answers 404 when they have goals or values: the answer carries those and
      no sessions. No goals, no values and no plan still answers 404, as today.
- [ ] A session made easy carries `madeEasy: true`. The make-easy reason (`EasyReason`) is returned only when the
      athlete also shares wellbeing; free-text notes and the readiness score are never returned.
- [ ] Tests: the new fields for a granted coach; the reason hidden without the wellbeing grant; a coach of another
      club gets nothing (extend `CoachPlan` tests if one already proves it, do not repeat).
- [ ] `Description(...)` declared; `just api-client` regenerated.

## Out of scope

- The coach's athlete screen (12).

## Open questions

- None.

## Notes
