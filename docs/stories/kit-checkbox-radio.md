---
title: Checkboxes and radios drawn to the Kit
milestone: 0.4.0
area: app
status: ready
value: rider
effort: 1 day
risk: low  # two shared widgets; Material's tiles are swapped call by call
---

## Story

As a rider, I want the checkboxes and radio buttons to look like the rest of the controls, so that the app reads as one design. The Stitch Kit sheet "Fields and toggles" draws them at 20 px (checkbox radius 8 with a 16 px check, radio ring 2 px with a 10 px dot) in 48 high rows. Material fixes its own at 18 px and cannot be themed to 20, so the controls alignment kept Material's sizes and only took the Kit's colours (`checkboxTheme`, `radioTheme` in `theme.dart`).

## Acceptance criteria

- [ ] Every checkbox and radio in the app is 20 × 20 with the Kit's radius, ring, check and dot, in its colours, on and off, in both themes.
- [ ] A row with a checkbox or a radio is one screen-reader node with its title as the label, one tab stop on web, and toggles with Space, the way `KitSwitchListTile` does.
- [ ] Sizes come from `AppControl` in `tokens.dart`, checked against `docs/design/tokens.json` by `design_tokens_test.dart`.

## Out of scope

- Switches (done: `KitSwitch`).

## Open questions

- None.
