---
title: The planner follows goals and the prepared event, and each session has a shape
milestone: 0.3.0
area: training
status: ready
value: rider
effort: 3 days
risk: high  # changes how weeks are built; docs/training-models.md must change first and the code match it
---

Blocked by: 01, 03

## Story

As a rider on Auto training, I want my week built for my goals and my prepared event, and each session to tell me
the shape of the ride (time, about how far, about how much climbing, how hard), so that I can train where I live for
an event that may be far away.

## Acceptance criteria

- [ ] `docs/training-models.md` is updated first: how the plan's goal is derived, the session shape, effort in words,
      the flat-area alternative. The code matches it, and each rule has a test against known values.
- [ ] The plan's goal is derived on the server: the prepared event that steers the plan (03) wins (`event`);
      otherwise the long-term goals decide (*Ride faster* → `faster`, *Get fitter* → `fitter`, *Build endurance* →
      `aerobic`, none → `keep`). `goal` in `SaveTrainingPlanRequest` becomes optional (additive): when it is sent it
      is still honoured for older apps.
- [ ] The week response says what it is built for: the event's name and "week N of M", or the goal kinds.
- [ ] Each session of the week carries its shape: minutes (as today); `aboutDistanceM` and `aboutClimbingM` on the
      long ride and climbing sessions, where climbing follows the event's own ratio (2,140 m over 122 km ≈ 17.5 m per
      km) and distance follows the rider's usual pace on similar rides; with no event, the long ride heads toward the
      *Build endurance* target.
- [ ] Effort is the only target: a power range with a power meter, a heart-rate range with only a strap, otherwise an
      effort code the app turns into words ("Easy enough to talk in full sentences"). No session carries a speed or a
      route.
- [ ] A climbing session carries the flat-area alternative: intervals at climbing effort (for FTP 255 W: 3 × 12 min at
      204–230 W) on the flat or indoors.
- [ ] The week response carries what the plan used: FTP, weight, threshold heart rate, and which of them are estimated
      or missing. Missing data never blocks the plan.
- [ ] The long-ride day must still be one of the riding days, as today.
- [ ] Existing planner tests still pass or are updated with a worked-out reason in a comment.
- [ ] `Description(...)` declared; `just api-client` regenerated.

## Out of scope

- The app's Training and session pages (08). The coach view (05).

## Open questions

- None.

## Notes
