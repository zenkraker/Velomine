---
title: A rider sets their own critical power and W′
milestone: 0.3.0
area: progress
status: in-progress
value: rider
effort: 2 days
risk: low  # two nullable profile columns and one endpoint; the fit stays the default
---

Blocked by: 10, 11

## Story

As a rider who knows my critical power and W′ from a lab or field test, I want to set them myself, so that the W′ balance of my activities uses my real numbers. Today Velomine only fits them from the best 2, 5, 10 and 20 minutes of the last 90 days (`docs/training-models.md`, P7). Ordinary rides are rarely all-out, so the fitted W′ is usually too small, and activities often end with "This activity was harder than your estimated reserve…" (P8). GoldenCheetah lets the rider set both, and the research behind P8 recommends numbers measured for each rider.

## Acceptance criteria

- [ ] Plan › My Condition, under Power, has two fields, Critical power (W, 50 to 600) and W′ (kJ, 3 to 50). Like the other fields there, they save on their own, once both hold a valid value. Their source line is "Leave empty to use the fit: 250 W · 20.0 kJ" or "Set by you on {date}". Every number a rider sets lives in My Condition, so there is no second form.
- [ ] On Progress › Power, the Critical power card is read-only and has *Change →*, which opens My Condition at these fields. On the phone, *Change →* sits under the critical power figure of the FTP card.
- [ ] When the rider has set both, every W′ balance (activity page, chart, coach view) uses them instead of the fit, and the Critical power card shows "Set by you on {date}".
- [ ] When the rider has set nothing, or empties both fields, everything works as today, from the fit.
- [ ] A value outside the ranges is refused with a message in both languages and is not saved.
- [ ] The two values are in the member's data export and are deleted with the account.
- [ ] A coach with a grant sees which numbers were used, the same way they see the FTP's source.
- [ ] Every new string is in `app_en.arb` and `app_it.arb`; `docs/training-models.md` P7 and P8 describe the rider's own values.

## Design (Stitch, source of truth)

Project `16539697852826241870`, `stitch-v2` MCP: Plan — My Condition (Web/App) `screens/plan-condition-rework-rider-b-web/…`, `…-app/…`, and Progress — Power (Web/App) `screens/progress-power-rework-rider-b-web/…`, `…-app/…`.

## Out of scope

- A guided critical power test in the app.
- Fitting a recovery time constant for each rider (needs lab data).
- Changing the fit itself (P7).

## Open questions

- None.

## Notes

- Server half shipped: `PUT /api/v1/accounts/me/critical-power` (`{ criticalPowerW 50-600, wPrimeJ 3000-50000 }`, 204; 400 and nothing saved otherwise) and `DELETE` (204) set and clear `accounts.users.critical_power_w`, `w_prime_j`, `critical_power_set_at` (all three set or all null). `FitnessQueries.CriticalPowerAsync` returns the rider's own pair when set, else the fit, and every W′ balance follows it (activity, streams, coach ride and streams, rider card). Responses, additively: `PowerCurveResponse.riderCriticalPowerW`, `riderWPrimeJ`, `riderCriticalPowerSetAt` (its `criticalPower` stays the fit); `RideResponse.wPrimeSetByRider`; `RiderCardResponse.criticalPowerSetAt` (its `criticalPowerW` and `wPrimeJ` are the numbers in use, set date only when they are the rider's own). The profile export carries the three values; deletion needs nothing (they are columns on the user row). P7 and P8 in `docs/training-models.md` describe it. The app half (My Condition fields, Critical power card, strings) is still to do.
