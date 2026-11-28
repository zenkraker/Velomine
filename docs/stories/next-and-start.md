---
title: Next shows what I can ride and starts the recorder
milestone: 0.3.0
area: activities
status: draft
value: rider
effort: 6 days
risk: medium  # the recorder is Android-only and has no map of its own yet
---

Blocked by: `navigation-regroup`, `routes-personal`.

## Story

As a rider, I want one place that lists what I can ride today and a Start button on each, so I begin recording with the right plan or route in front of me. There is no bike-computer link yet, so the phone is the recorder.

## Acceptance criteria

- [ ] Next lists today's training session (only with auto training on), club activities I joined (on their day), and any route I choose with "Ride this"; a plain "Just ride" is always there.
- [ ] Start on an item opens the phone recorder with that item attached: ride type set, and for a route its line and my position shown while I ride. There is no turn-by-turn and no off-route alert.
- [ ] An activity started from a route stores that route as its followed route; it is set only by that start, never inferred, private to the rider, and cleared when the route is deleted.
- [ ] A club never learns from this link that a member recorded an activity of a club activity.
- [ ] Training sessions keep their existing automatic matching.
- [ ] The recorder's live card draws the route's line and the rider's position on `AppMap`; today it shows numbers only, so this is the first task. The Android service and the `Recorder` interface accept an optional route and plan to attach to the start.
- [ ] On the web and on iOS, where the recorder answers `unsupported`, Next shows the plan with Download route where it applies, and no Start button.
- [ ] The migration is additive; the followed-route column is in the data export and the deletion cascade.
- [ ] `docs/design/pages/rides/` has the Next page before the code does.

## Out of scope

- A rider planning an activity of their own for a later day, cycle-computer integrations, navigation.

## Open questions

- None. (Checked 28 Nov: the live card has no map, `Recorder.start` takes no route, and iOS answers `unsupported` because only the `velomine/secure_storage` channel exists there. Start is Android-only until an iOS recorder is its own story.)
