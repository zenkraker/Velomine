---
title: Velomine reads a goal from one sentence
milestone: 0.3.0
area: training
status: ready
value: rider
effort: 1 day
risk: low  # a pure parser beside RouteIntents, no stored data
---

Blocked by: 01

## Story

As a rider, I want to write what I want to reach in one sentence, in English or Italian, so that I don't have to
pick from a list of goal types and fill in a separate target field.

## Acceptance criteria

- [ ] `POST /api/v1/training/long-term-goals/read` takes `{ text }` and answers the chips the sentence holds, nothing
      more: each with its kind (`fitter`, `faster`, `endurance`) and, when the rider already has that goal, the target
      it would change to.
- [ ] The parser is modelled on `Features/Routes/RouteIntents` (same keyword approach, English and Italian, the same
      "couldn't use" handling): words it cannot plan for come back as `couldNotUse`, for example "lose some weight".
- [ ] A conflict is reported only when the sentence holds both sides: "I want to ride faster but with less time"
      answers the *Ride faster* chip and the conflict `faster_less_time`. "I want to ride faster" answers no conflict.
- [ ] A goal the rider already has is not offered as new: the chip offers to change its target ("Ride faster · change
      target 300 → 310 W" when a number is in the sentence, otherwise the suggestion of 01).
- [ ] With 3 goals already set, the answer says so (`full: true`) and offers no new goal.
- [ ] Unit tests cover English and Italian sentences, the conflict, `couldNotUse`, an existing goal and a full list.
- [ ] `Description(...)` declared; `just api-client` regenerated.

## Out of scope

- Saving: the app saves the chips the rider confirms through the endpoints of 01. Any app screen (09).

## Open questions

- None.

## Notes
