---
title: Progress reads what happened, with no forms
milestone: 0.3.0
area: progress
status: ready
value: rider
effort: 2 days
risk: low  # mostly removals and read-only cards; wellbeing consent rules stay as they are
---

Blocked by: 10

## Story

As a rider, I want Progress to show what happened, and to change any number in My Condition, so that I never wonder
which form is the real one.

## Design (Stitch, source of truth)

Project `16539697852826241870`, `stitch-v2` MCP:

- Progress — Totals (Web/App) `screens/progress-totals-rework-rider-b-web/…`, `…-app/…`
- Progress — Fitness (Web/App) `screens/progress-fitness-rework-rider-b-web/…`, `…-app/…`
- Progress — Power (Web/App) `screens/progress-power-rework-rider-b-web/…`, `…-app/…`
- Progress — Power · No power meter (Web/App) `screens/progress-power-rework-no-power-web/…`, `…-app/…`
- Progress — Wellbeing (Web/App) `screens/progress-wellbeing-rework-rider-b-web/…`, `…-app/…`
- Progress — Wellbeing · Before consent (Web/App) `screens/wellbeing-before-consent-web/…`, `…-app/…`

## Acceptance criteria

- [ ] Progress opens on Totals. Every Totals row adds up the activities of its week; the dashed line is the rider's
      value for the period shown when one is set, otherwise the average, labelled either way. No label on the current
      bar.
- [ ] Fitness as now, plus Aerobic efficiency over 8 weeks (from the existing efficiency data; if no series endpoint
      exists, add one in the same change with its test). Without a strap or power meter it says what appears later and
      keeps "Add numbers in My Condition →".
- [ ] Power: the FTP and critical power cards are read-only with *Change →* to My Condition; FTP keeps *Use 268 W*.
      Then VO2max, the power curve and Best efforts linking to their rides. The "Your numbers" card and the Whole rider
      card sheet are removed. Phone: the FTP card keeps its figures for critical power, VO2max and Peak 5 s.
- [ ] Power · No power meter: one empty state, "Power needs a power meter", "Your bests, power curve and critical
      power appear after your first ride with one.", "Know your FTP from somewhere else? Add it in My Condition →". An
      FTP set by hand still shows its read-only card.
- [ ] Wellbeing: its ⋯ menu has *Manage consent →* to Profile › Privacy & sharing, only once consent is given.
- [ ] Wellbeing · Before consent: the consent card replaces the page ("Wellbeing check-ins" and its sentence), with
      *Agree and enable check-ins*; nothing is saved before it; no form, readiness, trend or *Manage consent →*.
- [ ] Every string in both ARB files; widget tests against the real server for the two states.

## Out of scope

- Critical power fields and "Set by you on" (13).

## Open questions

- None.

## Notes
