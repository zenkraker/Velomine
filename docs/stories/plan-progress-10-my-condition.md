---
title: Plan › My Condition holds every number Velomine calculates with
milestone: 0.3.0
area: plan
status: ready
value: rider
effort: 2 days
risk: medium  # numbers move out of Profile and Power; no column is dropped
---

Blocked by: 07

## Story

As a rider, I want one page with every number Velomine uses for me, each with where it came from, so that I change
FTP, heart rates, weight and year of birth in one place.

## Design (Stitch, source of truth)

Project `16539697852826241870`, `stitch-v2` MCP: Plan — My Condition (Web/App)
`screens/plan-condition-rework-rider-b-web/…`, `…-app/…`; Profile (Web/App) for what Profile keeps.

## Acceptance criteria

- [ ] My Condition is the second page of Plan. Fields save on their own; each has a source line.
- [ ] Power: FTP with W/kg, its source and *History →*. Without any ride with power: "No rides with power yet. Add
      your FTP if you know it." (Critical power and W′ come in 13.)
- [ ] Heart: maximum ("Estimated from your age: 186") and threshold ("Measured on a ride"); without a strap and a year
      of birth both are empty with "Optional · add if you know it".
- [ ] Body: weight and year of birth, moved here from Profile.
- [ ] Zones exactly as `docs/training-models.md`: power P4, seven zones from FTP ("Power · 7 zones from FTP 255 W":
      Z1 < 140 · Z2 140–191 · Z3 191–230 · Z4 230–268 · Z5 268–306 · Z6 306–383 · Z7 > 383 W); heart rate H5 from
      the threshold when it was typed or measured, otherwise H4 from the maximum ("Heart rate · 5 zones from threshold
      168 bpm": < 136 · 136–151 · 151–158 · 158–168 · > 168). No model codes in headings.
- [ ] Pending suggestions sit under their field ("Velomine suggests 268 W from your ride on 9 Dec · Use"), and nowhere
      else: the FTP reminder card on Power and the heart-rate suggestion card on Fitness are removed.
- [ ] Profile loses weight, year of birth, *How I ride* and the auto-training switch. Rider modes are no longer shown;
      their columns stay (migrations are additive).
- [ ] `MyConditionViewModel`/`MyConditionState`; every string in both ARB files; widget tests against the real server.

## Out of scope

- Critical power and W′ fields (13). Progress pages (11).

## Open questions

- None.

## Notes
