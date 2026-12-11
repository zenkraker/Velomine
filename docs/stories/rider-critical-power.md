---
title: A rider sets their own critical power and W′
milestone: 0.3.0
area: progress
status: draft
value: rider
effort: 2 days
risk: low  # two nullable profile columns and one endpoint; the fit stays the default
---

## Story

As a rider who knows my critical power and W′ from a lab or field test, I want to set them myself, so that the W′ balance of my activities uses my real numbers. Today Velomine only fits them from the best 2, 5, 10 and 20 minutes of the last 90 days (`docs/training-models.md`, P7). Ordinary rides are rarely all-out, so the fitted W′ is usually too small, and activities often end with "This activity was harder than your estimated reserve…" (P8). GoldenCheetah lets the rider set both, and the research behind P8 recommends numbers measured for each rider.

## Acceptance criteria

- [ ] On Progress › Power, the Critical power card has a *Change* link that opens a sheet with two fields, Critical power (W, 50 to 600) and W′ (kJ, 3 to 50), the fitted values with where they came from, *Save* as the one main action, and *Use the fitted values again* when the rider has set their own.
- [ ] When the rider has set both, every W′ balance (activity page, chart, coach view) uses them instead of the fit; the Critical power card shows "Set by you on {date}".
- [ ] When the rider has set nothing, or clears them, everything works as today, from the fit.
- [ ] A value outside the ranges is refused with a message in both languages and is not saved.
- [ ] The two values are in the member's data export and are deleted with the account.
- [ ] A coach with a grant sees which numbers were used, the same way they see the FTP's source.
- [ ] Every new string is in `app_en.arb` and `app_it.arb`; `docs/training-models.md` P7 and P8 and `docs/design/pages/progress/PowerPage.md` describe the rider's own values.

## Design (Google Stitch)

The design comes first, in the Stitch project *Velomine Design System*, as "Progress — Power · Set critical power" in Web, Web · Light, App and App · Light. Brief to give Stitch:

> Velomine, dark theme, screen "Progress — Power · Set critical power". Match "Progress — Power" in this project: same navigation, `card` fills with no borders or shadows, Geist for text and numbers, Afacad Flux only for the page title, one volt accent for the one main action, sentence case, no emoji.
>
> Purpose: the rider types their own critical power (W) and W′ (kJ, their reserve above critical power), for example from a test, instead of the values Velomine fits from their best 2, 5, 10 and 20 minutes of the last 90 days.
>
> Behind: the Power page, dimmed, under a glass sheet (from the right on the web, from the bottom on the phone; the only floating surface). The Critical power card behind shows "262 W", "W′ 24.5 kJ", "Set by you on 11 Dec 2026" and "Change →".
>
> The sheet, top to bottom: title "Critical power and W′" with a close button; one sentence, "Velomine fits these from your best efforts. If you know yours from a test, set them here: the W′ balance of every activity will use them."; an inset block "Fitted from your rides · 250 W · 20.0 kJ · From your best 2, 5, 10 and 20 minutes in the last 90 days"; a field "Critical power" (suffix W, value 262, helper "50 to 600 W"); a field "W′" (suffix kJ, value 24.5, helper "3 to 50 kJ. Your reserve above critical power."); a volt pill "Save" and a quiet "Cancel"; a link "Use the fitted values again". Numbers in tabular figures, units in caption size in ink-muted with a thin gap.

## Out of scope

- A guided critical power test in the app.
- Fitting a recovery time constant for each rider (needs lab data).
- Changing the fit itself (P7).

## Open questions

- None.
