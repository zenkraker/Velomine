---
title: Owner decisions left by the Stitch alignment
milestone: 0.4.0
area: app
status: draft
value: rider
effort: 2 days once decided
risk: low  # each decision is small; none changes data
---

## Story

As the owner, I want the places where Stitch and the app still disagree settled, so that the design and the app stay one source of truth. The comparison is in `stitch-alignment-report.md` (owner's copy, "Proposed changes" 1, 6, 7, 9, 10, 11 and 12). The controls, the phone pill, motion, the auth toggle and the Progress states are done.

## Acceptance criteria

- [ ] Each open question below has an answer recorded here, and Stitch or the app is changed to match it.
- [ ] Small wording alignment (Home first-visit lines, "Back to Training", Events form hints, the Record permission line, Activity detail card titles, Workshop part names, the sidebar account button) matches Stitch in `app_en.arb` and `app_it.arb`.

## Out of scope

- New features the decisions might lead to (diagnostics, an export picker, coach tiles): each becomes its own story.

## Open questions

- Kit vs DESIGN.md contradictions in Stitch (owner, with the designer): glass 0.82 or 0.85, blur 20 or 24, sheet radius 28 or 32, the sidebar icons, password minimum 8 or 10, `space-2xl`.
- Phone forms and confirmations: Stitch draws centred dialogs, the app opens bottom sheets. Which, per form? (owner)
- Coach Athletes page: are Stitch's summary tiles, status filters, "Adjust plan" and the coach code wanted? (owner)
- Profile: an Anonymous diagnostics switch, a content picker for Download my data, and System/Light/Dark vs Follow this device/Day/Night. (owner)
- Headers: keep the pinned collapsing title, or Stitch's plain root and drill-down headers? (owner)
