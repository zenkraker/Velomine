---
title: Training › Goals reads one sentence, and Training › Events prepares for an event
milestone: 0.3.0
area: training
status: ready
value: rider
effort: 2 days
risk: low  # two settings pages on top of the endpoints of 01–03
---

Blocked by: 02, 03, 08

## Story

As a rider, I want to set my goals by writing what I want to reach, and to mark an event I am preparing for with its
route's numbers, so that my plan builds toward them.

## Design (Stitch, source of truth)

Project `16539697852826241870`, `stitch-v2` MCP:

- Plan — Goals (Web/App) `screens/plan-goals-rework-rider-b-web/…`, `…-app/…`
- Plan — Events (Web/App) `screens/plan-events-rework-rider-b-web/…`, `…-app/…`

## Acceptance criteria

- [ ] Goals and Events are settings pages of Training, reached from *Goals →* and *Events →* (and the Events tile).
      The old Goals and Events pages are removed.
- [ ] Goals: one sentence field, "What do you want to reach?", the same smart field as the route search. The sentence
      becomes chips (02) the rider confirms; an existing goal's chip offers to change its target; the conflict note
      shows only when both sides are in the sentence ("Faster and with less time pull apart"); "Couldn't use: …"; with 3
      goals "You have 3 goals. Remove one to add another."
- [ ] Each goal shows its full name, its measure, its starting value, the suggested target ("Your best 20 min is 262
      W. Aim for 280 W?") the rider can change, and *Remove* (confirmed). *Ride faster* without a power meter shows no
      percentage, only "Measuring speed needs a power meter. Until then, Fitness shows how you're improving →".
- [ ] Events list: next event first, days to go and its type (Race, Sportive, Tour, Other; Italian Sportive is
      *Granfondo*) on web and phone; a past event links its ride. Subtitle "Races, sportives and tours on a date. Switch
      on Prepare for this event to count one as a goal." No events: "You don't need an event to ride or build your
      week."
- [ ] Event form: name, date, type; *Attach a route* from Velomine's routes or a GPX file (filling distance, climbing,
      longest climb), otherwise typed distance, climbing and expected time; notes; *Prepare for this event* switch,
      off by default, with "Your plan builds up to this event, starting about 12 weeks before."
- [ ] A prepared event shows "Preparation started 25 Oct · week 7 of 12", or "Preparation starts on 2 Mar", or "6
      weeks to go: your plan makes the most of them".
- [ ] One ViewModel and State per routed page; every string in both ARB files (Italian names: *Essere più in forma*,
      *Andare più forte*, *Più resistenza*, *Prepararsi per questo evento*); widget tests against the real server.

## Out of scope

- A "Climb more" goal.

## Open questions

- None.

## Notes
