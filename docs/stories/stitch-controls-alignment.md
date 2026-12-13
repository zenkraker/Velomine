---
title: Controls, the phone pill, motion and the auth theme toggle match Stitch
milestone: 0.3.0
area: design
status: ready
value: rider
effort: 2 days
risk: medium  # shared controls change size everywhere; overflow and text-scale tests must stay green
---

## Story

As a rider, I want the app's controls to look and behave as the design system draws them, so that every page feels
like one product. The design tokens already match Stitch; the controls built on them do not. Source: the Stitch
alignment analysis of 13 Dec 2026 (`stitch-alignment-report.md` at the repository root, untracked), work items 2–5.

## Design (Stitch, source of truth)

Project `16539697852826241870`, `stitch-v2` MCP: Kit · Icon buttons, chips and segments; Kit · Fields and toggles;
Kit · Badges, avatars and progress; Kit · Menus and navigation (and the shared `navbar.js` the screens use); DESIGN.md
"Motion"; the 14 Auth screens (Web and App).

## Acceptance criteria

- [ ] Chip 36 high, `px 12`, pill, hairline, caption text (`chipTheme` and the shared chip widgets).
- [ ] Switch 48 × 28, thumb 20, padding 4; off: track + ink-muted thumb; on: accent + on-accent.
- [ ] Checkbox 20 × 20, radius 8, hairline on canvas, checked: accent fill with a 16 px on-accent check; radio 20 round,
      2 px ring (ink-muted, selected accent), dot 10 accent; rows 48 (new `checkboxTheme` and `radioTheme`).
- [ ] Badge 26 high, `py 4`, `px 8`, pill, caption text.
- [ ] Menu panel min 160, max 280 wide, rows 34 high, `px 12`, `py 8`, caption text.
- [ ] Segmented control segments `px 12` on the `track` ground (keep every label whole: "Mountain" must fit; if it
      does not at 390 px, say so instead of shrinking the padding).
- [ ] Phone nav pill as `navbar.js` draws it: 56 high, 16 from the bottom, padding 4, gap 4, items 48 with a 24 px
      glyph; only the selected item shows its label, in a row beside its icon on `accent-soft`; Progress uses
      `trending_up` and Club `group`. Glass and blur keep today's tokens until the owner decides between the token and
      `navbar.js` (see Open questions).
- [ ] Motion: an exit token (120 ms, `cubic-bezier(0.3, 0, 1, 1)`) and the layout curve from DESIGN.md exist in
      `docs/design/tokens.json`, `tokens.dart` and `motion.dart`, and surfaces that leave use the exit motion.
- [ ] Every Auth screen has the 40 px theme toggle where Stitch draws it, using the existing theme choice.
- [ ] Every value comes from `docs/design/tokens.json` through the theme (new tokens added there and to
      `design_tokens_test.dart`); `text_scale_test`, overflow tests and `ui_duplicates_test` stay green.

## Out of scope

- Stitch's own contradictions (work item 1), Profile (6), dialogs vs sheets (7), the coach Athletes page (9), wording
  (10), the header behaviour (11): each needs an owner decision first.

## Open questions

- Glass 0.82 and blur 20 (token) or 0.85 and 24 (`navbar.js`)? The owner answers; until then the token stays.

## Notes
