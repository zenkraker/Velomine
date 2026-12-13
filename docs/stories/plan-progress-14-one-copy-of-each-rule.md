---
title: Each rule of the rework is written once
milestone: 0.3.0
area: training
status: ready
value: rider
effort: 2 days
risk: medium  # refactors shared code under Home, Training, the coach view and the planner; behaviour must stay or become consistent
---

Blocked by: —

## Story

As a rider and as a coach, I want the same number to be worked out the same way on every page, so that Home, Training
and the coach view never disagree. The rework's first stories were written without the code index, and a duplication
audit found rules written two to six times.

## Acceptance criteria

- [ ] "This week against the plan" is computed in one place and Home, the rider's Training values and the coach view
      show the same numbers for the same rider and week (audit H3); a test proves rider and coach agree.
- [ ] The steering-event rule (G3/G4) has one query, used by `EventPreparation` and `PlanGoal`, and a request runs it
      and the usual-speed queries once (H1).
- [ ] `GoalSentenceReader` reuses `RouteIntents`' sentence reading, including its negation handling, so "I don't want
      to ride faster" no longer reads as *Ride faster*; its `shortcut:` comment goes; tests cover the negation (H2).
- [ ] Each medium finding M1–M15 of the audit is fixed by keeping one copy (the audit names which), or is left with a
      one-line reason in this story's Notes. M1's two identical ARB strings become one key in both languages.
- [ ] Behaviour that changes (a number that now agrees, a sort order, a unit conversion) is named in the commit and
      has a test; nothing else changes.

## Out of scope

- Files under `app/lib/features/plan/`, `profile/`, `progress/` and `rides/detail/`, and `FitnessQueries`: stories 10,
  11 and 13 are changing them at the same time. Findings there are listed in Notes for after those stories.
- The low findings, unless they fall out of a medium fix for free.

## Open questions

- None.

## Notes

- The audit is `duplication-audit.md` at the repository root (untracked), written 13 Dec 2026.
