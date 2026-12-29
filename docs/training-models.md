# Training and physiology models

Every number Velomine shows about training load, zones, power, heart rate or readiness must match this document. It is
normative: **MUST** and **MUST NOT** are requirements, and a deviation is a bug, not a preference.

The code is in `Features/Rides/TrainingLoad.cs`, `Features/Rides/Ingestion/{RideMetrics,PowerBests,EstimatedPower}.cs`,
`Features/Accounts/HeartRates.cs`, `Features/Analytics/`, `Features/Training/` and `Features/Routes/`.

## Rules for changing a model

1. A formula, constant or reference changes in this document, in the code and in its test in the same change.
2. Every formula has a test named `Subject_ShouldDoSomething_WhenCondition` against a hand-worked or published value.
   A test that repeats the implementation is not evidence; the expected number comes from the source.
3. Changing a number in the **stored** list of *Stored or computed* also raises `RideParserVersion.Current`, so older
   rides are read again.
4. A number Velomine defines itself (see *Where Velomine defines its own score*) MUST be named after Velomine in the
   UI and in code comments, and MUST NOT be attributed to a published method.
5. Constants that represent a published model are written with their source in a comment on the constant.
6. Custom zone bounds are the rider's fractions of the reference. They follow the FTP or the heart rate; only the
   stored TRIMP keeps the standard bounds (H6).

## Stored or computed

Decided once per number, so a chart that sums a range never recomputes it on every request:

- **Stored when a ride is read:** intensity factor, TSS, TRIMP, hrTSS, the power bests, estimated power, and L6's
  efficiency factor and decoupling — from the FTP, the maximum and threshold heart rates and the bike at the ride's
  first read, because the dashboard sums and compares them over a range.
- **Computed on read, never stored:** part wear, goals, an event's preparation weeks, share done and expected time (G3), a rider's own time for a route (S5), long-term goals' current value, percentage, trend and suggestion (G2), weekly, monthly and yearly totals (from each ride's local date
  and the member's first day of the week), zone seconds (from the current profile), the feel score from the rider's own
  rating, the effort score and its source (TSS, else hrTSS, else the feel score, else the estimated TSS), a session's
  planned effort score (L7) and its session score (L8), and a session's shape (W7: about how far, how much climbing,
  its effort target and its flat alternative) and what the plan used (G4).
- Fitness and fatigue follow L1's effort score for each day.
- A number that moves between those two lists raises `RideParserVersion.Current` (rule 3).

## Inputs that every load depends on

A wrong moving time makes TSS, NP and every average wrong, so these are part of the contract:

- **Pause.** A gap between samples longer than `max(30 s, 5 × median gap)` is a pause, and so is a FIT timer event.
  Pauses are left out of moving time, averages, distance and normalized power.
- **Stopped.** Speed below `0.5 m/s` is stopped. A ride that never goes above it, but has speed values (a trainer
  without a speed sensor records 0 all ride), is moving in the seconds whose power or cadence is above 0.
- **1 Hz resampling.** Signals are held at one value per second of riding; a sample's value lasts until the next
  sample. A second in a pause or in a gap is not emitted.
- **Speed.** The file's speed when most samples have it, otherwise from positions (or cumulative distance). A speed
  that needs more than `10 m/s²` from the last plausible one is a gap.
- **Elevation gain.** 5-sample median filter, moving average, then the sum of changes above `2 m`.
- **Max speed.** The maximum of 5-sample sliding medians over the plausible speeds.

## Power

### P1 — Normalized power (NP)

Resample power to 1 Hz over the ride's stretches. Take a 30-second rolling average, raise each average to the fourth
power, take the mean, then the fourth root. Include coasting zeros; leave pauses out. Null under 30 seconds of power.
The device's own NP wins when the file has one.

Source: Allen & Coggan, *Training and Racing with a Power Meter*; TrainingPeaks, "Normalized Power".

### P2 — Intensity factor (IF)

`IF = NP / FTP`, rounded to two decimals.

Source: Allen & Coggan.

### P3 — Training Stress Score (TSS)

```
TSS = movingS × NP × IF / (FTP × 3600) × 100
```

Null without NP, FTP or moving time. One hour at FTP is 100. Rounded to one decimal.

Source: Allen & Coggan; TrainingPeaks, "What is TSS?".

### P4 — Power zones

Seven zones by upper bound as a fraction of FTP; zone 7 is open-ended. 0 W is not training time and is not counted.

| Zone | Range |
|------|-------|
| Z1 active recovery | < 55 % |
| Z2 endurance | 55 – 75 % |
| Z3 tempo | 75 – 90 % |
| Z4 threshold | 90 – 105 % |
| Z5 VO2max | 105 – 120 % |
| Z6 anaerobic | 120 – 150 % |
| Z7 neuromuscular | > 150 % |

The watt limits shown are the bounds times the FTP, rounded to a whole watt with halves up: at 255 W, Z6 is 306 – 383 W and Z7
is above 383 W (1.5 × 255 = 382.5). The heart-rate limits are rounded the same way. Zone seconds do not use the rounded limits.

Source: Coggan/Allen (the seven-zone model). Not Friel's six-zone power table.

### P5 — Best mean maximal power

The best mean power over 1, 5, 15, 30 s, 1, 2, 5, 8, 10, 20, 30 and 60 minutes. A window MUST stay inside one
uninterrupted stretch; a pause or a gap ends the stretch, so a stop never creates an effort across it.

Source: Allen & Coggan.

### P6 — FTP from a test

| Test | FTP |
|------|-----|
| 20 minutes | 95 % of the best 20 min |
| 8 minutes | 90 % of the best 8 min |
| 60 minutes | the best 60 min (the definition of FTP) |

A 30-minute effort is not used: its factor has no authoritative source. Suggestions made before this rule keep the
`30min` method; no new one is made.

The power curve uses the 20-minute best, else the 8-minute one. The FTP a finished ride suggests uses the 20 or 60
minute best, whichever gives the higher result (a tie goes to the longer effort), and only when it is at least 3 %
above the FTP in use.

A suggestion comes only from a ride of the last **42 days** on the member's calendar, and never from an e-bike. Both
are Velomine's own rules, not Allen & Coggan's: `Features/Analytics/FtpSuggestion.cs` (`MaxAgeDays`, and the
`Assists.EBike` test).

Source: Allen & Coggan (20 min × 0.95, 8 min × 0.90, FTP ≈ 60 min); the window is Velomine's own.

### P7 — Critical power and W′

Fit `P(t) = CP + W′ / t` by ordinary least squares on `y = P`, `x = 1/t`, using the 2, 5, 10 and 20 minute bests; at
least three of the four. Reject the fit when `R² < 0.90`, `CP` is outside 50–600 W or `W′` is outside 3–50 kJ.

A rider who knows both numbers from a lab or field test sets them (`PUT /accounts/me/critical-power`, `CP` 50–600 W and
`W′` 3–50 kJ, always together). The rider's own `CP` and `W′` replace the fit everywhere (the W′ balance of an activity
and of a coach's view, the rider card); the fit is still worked out and shown next to them, and clearing the numbers goes
back to it. `FitnessQueries.CriticalPowerAsync` is the one place that decides which pair is in use.

Source: the model is Monod & Scherrer (1965), reviewed in Poole et al., *Critical Power: An Important Fatigue
Threshold in Exercise Physiology*, Med Sci Sports Exerc 2016 (PMID 27031742). The four windows and the rejection ranges
are Velomine's own; the review does not prescribe them. Lab protocols use efforts of about 2 to 15 minutes (Leo et al.,
Eur J Appl Physiol 2022, doi 10.1007/s00421-021-04833-y). Bests from ordinary rides are rarely all-out, so the fit
usually underestimates W′: P8 says so when a ride needs more than it.

### P8 — W′ balance

Skiba's differential model, second by second. Above CP the balance falls by the work above it; below CP the deficit
closes in proportion to how far below CP the rider is and how empty the reserve is:

```
P > CP:   balance −= (P − CP)
P ≤ CP:   balance += (CP − P) × (W′ − balance) / W′
```

The balance stays between 0 and W′. A ride whose work above CP would take it below 0 stops at 0, and the ride says it
needed more than the W′ in use (`WPrimeRanOut`): when that W′ is the fit it underestimates the rider, not the rider
beating physiology. `CP` and `W′` are the rider's own when they set them (P7), otherwise the fit, and the ride says
which (`WPrimeSetByRider`). Pauses carry the balance over unchanged. The balance is worked out on every request, never
stored, so changing the numbers changes every ride at once and needs no re-read.

Why this form: the older integral model (Skiba et al. 2012, `τ = 546 × e^(−0.01 × (CP − P)) + 316`) recovers 2 to 5
times too slowly for trained riders, and among the published recovery equations the differential one predicted
exhaustion best (Welburn et al. 2025). It is GoldenCheetah's default. A recovery constant fitted to each rider is more
accurate still, but needs lab tests, so no published formula is better for Velomine's data today.

Sources: Skiba PF, Fulford J, Clarke DC, Vanhatalo A, Jones AM. *Intramuscular determinants of the ability to recover
work capacity above critical power.* Eur J Appl Physiol 2015;115(4):703-13 (the differential form); Skiba PF, Chidnok
W, Vanhatalo A, Jones AM, Med Sci Sports Exerc 2012;44(8):1526-32 (PMID 22382171, the integral form it replaces);
Welburn et al., Eur J Appl Physiol 2025;126:765 (doi 10.1007/s00421-025-05912-0).

### P9 — VO2max estimate

```
VO2max (ml/kg/min) = 10.8 × (W / kg) + 7
```

Source: Hawley & Noakes, *Peak power output predicts maximal oxygen uptake and performance time in trained cyclists*,
Eur J Appl Physiol 1992 (PMID 1505544). The equation was fitted on laboratory peak power from a maximal ramp test. Using
the best 5-minute power is an approximation and MUST be labelled as one.

## Heart rate

### H1 — Maximum heart rate when the rider has not set one

```
maxHR = 208 − 0.7 × age          age clamped to 10–100
```

Source: Tanaka H, Monahan KD, Seals DR. *Age-predicted maximal heart rate revisited.* J Am Coll Cardiol 2001 (PMID
11153730).

### H2 — Threshold heart rate when the rider has not set one

`threshold = 89 % of the maximum in use`, rounded. Never stored.

### H3 — Which zone model applies

The **threshold model** applies only when the threshold's source is `manual` or `measured`. Otherwise the **maximum
model** applies. The choice MUST be made from the source, never from the size of the numbers.

```
HeartRateZoneFor(max, threshold, maxBounds, thresholdBounds)
```

### H4 — Maximum model

Five zones by upper bound as a fraction of the maximum; zone 5 is open-ended.

| Zone | Range |
|------|-------|
| Z1 | < 60 % |
| Z2 | 60 – 70 % |
| Z3 | 70 – 80 % |
| Z4 | 80 – 90 % |
| Z5 | > 90 % |

The zone chart and the easy/moderate/hard split count from 0 %: a beat below the first bound is zone 1. Only the stored
TRIMP applies the 50 % floor.

Source: the conventional five-zone maximum-heart-rate model (ACSM; Polar).

### H5 — Threshold model

Five zones by upper bound as a fraction of the threshold; zone 5 is open-ended.

| Zone | Range |
|------|-------|
| Z1 | < 81 % |
| Z2 | 81 – 90 % |
| Z3 | 90 – 94 % |
| Z4 | 94 – 100 % |
| Z5 | > 100 % |

This is Friel's bike table with 5a/5b/5c merged into zone 5.

Source: Friel, *The Cyclist's Training Bible*; "Joe Friel's Quick Guide to Setting Zones" (bike zones by LTHR).

### H6 — Custom bounds

`accounts.users.heart_rate_max_zone_bounds` and `heart_rate_threshold_zone_bounds` hold four fractions each. They
replace the standard bounds in the zone charts and the three-zone split, and move with the FTP or the heart rate because
they are fractions of the reference. Only the stored TRIMP keeps the standard bounds.

### H7 — TRIMP

```
TRIMP = Σ(seconds in zone i × i) / 60      i = 1..5
```

Maximum model, 50 % floor, stored at the ride's first read. This is **Edwards' zone-weighted TRIMP**, not Banister's
exponential HR-reserve TRIMP. Code, API and UI MUST NOT call it Banister's. The short UI label `TRIMP` is allowed; the
help text under the number names Edwards.

Source: Edwards S, *The Heart Rate Monitor Book* (1993); reviewed in Halson, *Monitoring training load to understand
fatigue in athletes*, Sports Med 2014 (PMID 25200666).

### H8 — Heart-rate effort score (hrTSS)

```
hrTSS = Σ (HR / thresholdHR)² × dt / 3600 × 100
```

One hour at the threshold is 100, so it sits on the TSS scale. Leave out pauses, gaps over 30 s and a heart rate outside
40–230 bpm. Stored at the ride's first read from the threshold in use then.

**Where Velomine defines its own score.** TrainingPeaks' hrTSS is derived from TRIMP and its exact formula is not
published. Velomine's squared-intensity form is a design choice, not the published one. It MUST be presented as
Velomine's own value and MUST NOT be compared with hrTSS from another platform. The field keeps the name `hrTss`; every
comment and any help text says it is ours.

### H9 — Heart-rate values a ride suggests

- **Maximum** from the highest 5-second median, within 120–220 bpm, and only when no rise exceeds 10 bpm/s in the
  preceding 10 s. Rides older than 365 days are ignored.
- **Threshold** from Friel's 30-minute test: the 30-minute window with the highest mean, of which the last 20 minutes
  are averaged. A window with a pause, or under 90 % heart-rate coverage, is skipped. Rides older than 42 days are
  ignored. The threshold MUST stay below the maximum in use.
- A value the rider typed is only **suggested**. An estimated or previously measured value is replaced directly, and
  only by a higher number.

Source: Friel (30-minute threshold test).

## Load and form

### L1 — One effort score per ride

The first that exists: TSS, else hrTSS, else the feel score, else the estimated TSS. The score and its source are chosen
on read from the stored inputs and the rider's rating, so a later rating can change the source.

### L2 — Fitness, fatigue and form

One-pole exponential moving averages, started at zero 420 days (ten times the longer average) before the requested
range, so a day MUST have the same fitness, fatigue and form on every page, whatever range that page reads:

```
fitness += (load − fitness) × (1 − e^(−1/42))
fatigue += (load − fatigue) × (1 − e^(−1/7))
form     = fitness − fatigue
```

Source: Coggan/TrainingPeaks Performance Management Chart (CTL, ATL, TSB).

TrainingPeaks' form for today is yesterday's CTL minus yesterday's ATL. Velomine uses the same day; code and UI call
it form and MUST NOT call it TSB.

### L3 — Monotony and strain

Over the seven days ending today (or yesterday when today has no ride yet):

```
monotony = mean(daily load) / SD(daily load)
strain   = Σ(daily load) × monotony
```

A week with no load has neither. SD is the **population** standard deviation of the seven daily loads, not the sample
one. Monotony is capped at 7 when every day is equal. Monotony ≥ 2 is the warning. "Heavy week" is strain above 1.5 ×
the mean of the previous eight seven-day blocks that had load, needing at least four such blocks; that threshold is
Velomine's own.

Source: Foster C. *Monitoring training in athletes with reference to overtraining syndrome.* Med Sci Sports Exerc 1998
(PMID 9662690).

### L4 — Easy, moderate and hard

Seiler's three zones, from power when the ride has power and the rider an FTP, otherwise from the rider's heart-rate
model:

| Signal | Easy | Moderate | Hard |
|--------|------|----------|------|
| Power | < 75 % FTP | 75 – 105 % FTP | > 105 % FTP |
| HR from maximum | < 80 % | 80 – 90 % | > 90 % |
| HR from threshold | < 90 % | 90 – 94 % | > 94 % |

The power boundaries are a proxy for LT1 and LT2, not a measured threshold. A ride with neither signal adds nothing.

Source: Seiler & Kjerland, *Quantifying training intensity distribution in elite endurance athletes*, Scand J Med Sci
Sports 2006 (PMID 16430681); Seiler, *What is best practice for training intensity and duration distribution in
endurance athletes?*, IJSPP 2010 (PMID 20861519).

### L5 — Polarisation index and label

```
PI = log10(easy% × hard% / moderate%)
```

with the three shares as percentages of zone time. Null when moderate is under 0.1 % or hard is 0. The cut-off for a
polarised distribution is `PI > 2.00`.

Source: Treff G et al. *The Polarization-Index.* Front Physiol 2019 (PMID 31249533).

The labels (`polarised`, `pyramidal`, `threshold`, `hiit`, `base`, `mixed`) add thresholds on the shares beyond Treff's
cut-off. They are Velomine's own and MUST be documented as such.

### L6 — Efficiency factor and decoupling

After a 15-minute warm-up, on the seconds that have both power and heart rate (HR 60–220 bpm, power 50–2500 W):

```
EF = NP / mean(HR)
decoupling% = (EF_first_half − EF_second_half) / EF_first_half × 100
```

A ride needs at least 40 minutes after the warm-up. A ride is steady when `NP / mean(power) ≤ 1.05`; only steady rides
get a decoupling number. Positive decoupling means heart rate drifted up for the same power.

Source: Friel, *The Cyclist's Training Bible* (aerobic decoupling, Pw:HR).

### L7 — A planned session's effort score

P3's form over the blocks of a planned session, with each block's intensity factor instead of the ride's:

```
plannedScore = Σ(hours_block × IF_block² × 100)
```

`IF_block` is the middle of the block's % FTP band over 100. A block with no % FTP — the gentle base recipes, which are
ridden by feel — takes the middle of its feel band over 7, the same form as F1. A week's planned load is the sum of its
sessions' scores.

The published number is one intensity for one effort; a recipe gives a range, so using the middle of the band is
Velomine's own choice, and a session ridden at the top of the band scores a few points more than the middle.

Source: Allen & Coggan's TSS form (P3) applied to a plan; the band's middle is Velomine's own. Code:
`Features/Training/SessionPlan.cs` (`PlannedScore`), test `SessionPlanTests`.

### L8 — Session score

Velomine's own score for one planned session against the ride that was it, 0–100, computed on read and never stored:

```
time   = clamp(moving time / planned minutes, 0, 1)
effort = done / planned                 up to the plan: done is the ride's effort score (L1), planned the session's (L7)
       = 1                              from the plan to 1.5 times it
       = 1.5 × planned / done           beyond that
target = clamp(seconds inside the main set's target / the main set's planned seconds, 0, 1)

score = round(100 × (40 % × time + 40 % × effort + 20 % × target))   with the leading signal
score = round(100 × (50 % × time + 50 % × effort))                   without it
```

- The **leading signal** is power when the ride has power and every main-set block has a % FTP band (P4), else heart
  rate when the ride has it and every main-set block has a % threshold-heart-rate band (H5), else nothing.
- **Time in target** counts the seconds whose sampled value is inside any of the main set's own bands. A pause or a gap
  over 30 s is not time ridden.
- **A part the ride has no number for is left out, and its weight is shared among the others.** A ride with no effort
  score at all is scored on its time alone (`doneEffort` is then null), so a rider without sensors can still reach 100.
- A longer or harder ride does not pay for a block left out, and an effort beyond 1.5 times the plan's lowers the
  score: an easy day ridden hard is not the plan. The plan's effort is worked out at the middle of a block's band, and
  the top of the widest band is 1.44 times it, so a session ridden inside its bands never loses a point for effort.
- **The bands and the planned effort are the ones in use when the session is read**: watts from today's FTP (P6), heart
  rate from today's threshold (H3). A changed FTP therefore changes a finished session's score, on purpose.

The three weights, how a missing part shares its weight, the cap at the whole plan and the 1.5 are Velomine's own (owner, 24 Nov
2026). It MUST NOT be presented as another platform's execution or compliance score. It is the rider's private number: it
MUST NOT be shown to anyone but the rider, or compared between riders. Code: `SessionScore.cs`.

## Feel and readiness

### F1 — Feel score

The stored ride feel is the rider's RPE on a 1–10 scale. Foster's session RPE is **linear**: `duration × RPE`. Velomine
scales it to the TSS scale and squares the RPE:

```
feelScore = hours × (RPE / 7)² × 100
```

That squared form is Velomine's own, anchored so one hour at RPE 7 is 100. Code and UI call it the feel score, and it
MUST NOT be described as Foster's sRPE.

Source: Foster C et al. *A new approach to monitoring exercise training.* J Strength Cond Res 2001 (PMID 11708692).

### F2 — Readiness

A transparent sum, never machine learning:

```
score = clamp(50 + form + ramp + recent load + wellbeing + RPE, 0, 100)
```

| Factor | Effect |
|--------|--------|
| form | `−25 + 45 × clamp((form + 30) / 50, 0, 1)` |
| 7-day ramp | `ramp ≥ 0 ? −min(ramp, 10) : +min(−ramp, 5)` |
| today + yesterday load | `−5` when above 200 |
| wellbeing | `(mean − 3) × 10`, mean of mood, motivation, sleep, and `6 −` fatigue, soreness, stress |
| last RPE within 48 h | `−8` at RPE ≥ 8, `+4` at RPE ≤ 4 |

Bands: ≥ 75 hard, ≥ 55 normal, ≥ 35 easy, otherwise rest; `unknown` without history. The wellbeing items are adapted
from Hooper & Mackinnon's index, with the signs flipped so a higher number is better. The score is Velomine's own and
MUST be labelled a guide, not a medical measure.

Source: Hooper SL, Mackinnon LT. *Monitoring overtraining in athletes.* Sports Med 1995 (PMID 8571005).

## Goals

### G1 — Goal pre-selection

The setup opens with one of the five goals pre-selected and one line saying why; the rider's own choice always replaces
it. **The first rule that matches wins.**

| # | Condition, from the rider's own rides and events | Goal | Reason code | Support |
|---|---|---|---|---|
| 1 | Fewer than 4 calendar weeks of rides (the week of the first ride counts as one) | `aerobic` | `not_enough_riding` | Velomine's own; BC-BEG, WHO, Friel (a chart needs ~6 weeks of data) |
| 2 | Over the last 4 weeks: under 2 rides a week, or under 150 minutes a week, or 2 or more weeks with no ride | `aerobic` | `regular_riding` | WHO/ACSM's 150 minutes a week; the two-ride and empty-week thresholds are Velomine's own |
| 3 | An event in the next 20 weeks (140 days) | `event` | `event_soon` | Velomine's own; the goal is planned as `fitter` (the taper is a later story) |
| 4 | The last ride was 10 or more days ago | `fitter` | `after_break` | Velomine's own; TrainingPeaks on a 10–14 day break |
| 5 | 26 or more weeks of rides, and over the last 8 weeks 3 rides and 4 hours a week and a ride in 6 of the 8 weeks, and the rider set an FTP, and half their rides carry power | `faster` | `power_rides` | Velomine's own; Friel (advanced riders gain most from intensity), Laursen & Jenkins |
| 6 | Everything else | `fitter` | `regular_rider` | Velomine's own; pyramidal-leaning practice (BC-WIN, CTS-WEEK, Friel) |

Weeks start on the member's first day of the week and a ride counts on its local date. "Rides a week" is the count in the
window divided by the window's weeks; hours are moving time. "Stay fit with less time" (`keep`) is never pre-selected.

**Every rule and every threshold above is Velomine's own**; *Support* names the coaching practice behind it. The pick
MUST NOT be presented as a published method, a coaching guarantee or a medical assessment. Code:
`TrainingGoalSuggestion.cs`.

### G2 — Long-term goals

A rider keeps up to three long-term goals, one of each kind. Each reads one number from the rider's own rides, as of
today on the member's calendar:

| Kind | Reads | Unit | Now is |
|---|---|---|---|
| `fitter` (Get fitter) | `fitness` | CTL points | Fitness of L2 for today, null when it rounds to 0.0 (no ride with a load in the 42 days before the range and the 7 days of it) |
| `faster` (Ride faster) | `best_20min_power` | W | The best 20 min of P5 over the last 90 days, today included; null when no ride in them has power. It is never an average speed |
| `endurance` (Build endurance) | `longest_ride` | m | The longest distance of one ready ride in the last 90 days, today included; null when there is none |

- **Start.** The value Now had when the goal was added. A goal added without data (no power meter yet) starts at the first
  value Now has afterwards, which is stored the first time the goal is read. The target is the rider's own and may be
  empty.
- **Percentage** = (now − start) / (target − start), clamped to 0 to 100 and rounded to a whole number (halves up), so
  262 W → 300 W with 282 W now is 20 / 38 = 52.6, shown as 53, and 80 km → 120 km with 95 km now is 15 / 40 = 37.5,
  shown as 38. Null without a target, a start or a now, and when the target equals the start.
- **Trend** (only for a goal without a target) = Now minus the same number 90 days earlier (the window or the day that
  ends 90 days before today); null when either has no value. Longest ride up 15 km in 90 days is `+15 000`.
- **Suggested target**, from Now, null when Now is null:

| Kind | Suggestion |
|---|---|
| `faster` | Now × 1.07, rounded to the nearest 5 W, at least 5 W. Best 20 min 262 W gives 280.34, so 280 W |
| `endurance` | Now × 1.25, rounded to the nearest 5 km (halves up), at least 5 km. Longest ride 95 km gives 118.75, so 120 km |
| `fitter` | Now + 10, rounded to a whole number. Fitness 54.3 gives 64 |

**Every number in this table is Velomine's own**, a first guess at a next step the rider can reach. It MUST be presented as
a suggestion the rider can change, never a prediction. Only the start and the target are stored. Code:
`LongTermGoalReading.cs`.

### G3 — Preparing for an event

An event the rider switches *Prepare for this event* on for is a goal. **Every rule and every number is Velomine's own**
and MUST NOT be presented as a published method. Dates are the rider's local dates (`MemberClock`).

- **The day it was switched on** is stored (`prepare_started_on`) when `prepare` goes from off to on, and emptied when it
  goes off. Saving an already prepared event keeps it. Switching on is refused for an event dated today or earlier.
- **Window.** Preparation starts **12 weeks (84 days) before the event, or on the day it was switched on if that is
  later**. **Weeks** = (event date − start) / 7 rounded up, at most 12; the last week is shorter when the days do not
  divide by 7. The days that count are the start up to the day before the event.
- **Current week** = whole days since the start / 7, rounded down, plus 1, capped at the weeks; empty before the start and
  after the event day. Granfondo Bergamo on 17 Jan 2027, switched on 25 Oct 2026: 84 days, 12 weeks, and on Sat 12 Dec
  2026, 48 days in, week 48 / 7 = 6 plus 1 = **7 of 12**.
- **Share done** is a whole percentage (halves up), empty when there is nothing to count yet:
  - *Auto*: planned sessions in the window whose day has passed, or that are done, of which those done or made easy count
    as done. Skipped and missed are planned and not done. 7 of 11 is 63.6, **64**.
  - *Manual*: of the preparation weeks that have ended (7 days from the start, the last one ending the day before the
    event), the share in which **every weekly value** (`analytics.goals` with period week) was met. Empty without a weekly
    value. Today's weekly values are read for every week, because values keep no history.
- **Which event steers.** Of the rider's events with `prepare` on and a date today or later, the nearest (then the lowest
  id) steers the plan.
- **Expected time.** The rider's typed time, else distance divided by the rider's **usual moving speed**: total distance
  over total moving time of their ready rides of the last 90 days that are at least half the event's distance; with none
  of those, of all their ready rides; empty without rides or without a distance. Rounded to a whole second and shown as an
  estimate, never a promise.
- **Longest climb, distance and climbing** of an attached route (S2) are copied when the route is attached, and stay if
  the route is deleted.

Code: `EventPreparation.cs`.

### G4 — Which goal the plan follows

On Auto the plan follows what the rider keeps. **Every rule here is Velomine's own** and MUST NOT be presented as a
published method. **The first rule that matches wins** (`PlanGoal.Derive`):

| # | The rider keeps | The plan's goal |
|---|---|---|
| 1 | an event that steers the plan (G3: the nearest prepared event dated today or later) | `event` |
| 2 | a *Ride faster* goal | `faster` |
| 3 | a *Get fitter* goal | `fitter` |
| 4 | a *Build endurance* goal | `aerobic` |
| 5 | none of those, and a goal chosen by an older app (see below) | that goal |
| 6 | nothing | `keep` |

Among long-term goals the one that asks the most of the week's hard days wins. Only the goal kinds decide, never their
targets.

- **Older apps** may send a `goal` in the setup: it is stored and `goal_chosen` is set (rule 5). The first steering event
  or long-term goal overrides it for good and clears `goal_chosen`. A setup without a goal never changes the plan's goal.
- **Stored:** every planning of the week derives the goal and writes it to `training.plans.goal`, for the coach view and
  the export; `goal_set_on` moves to today when it changed.
- **A change of goal builds the week again.** Any change to a long-term goal or an event ends in one check
  (`PlanGoal.ReplanIfChangedAsync`): when the plan is on and the derived goal is no longer the stored one, the week is
  written again from today. A session already ridden, done, made easy, moved or skipped stays, and so does every past day.
  An edit that leaves the goal as it was builds nothing again. The nightly sweep catches a missed check.
- **`builtFor`** in the week response: the stored goal, the kinds of the rider's long-term goals and, when an event steers,
  its name, date, week and weeks (G3).
- **`used`** in the week response: FTP, weight, threshold and maximum heart rate, each with where it came from: `set` (the
  rider typed it, or an FTP from before history was kept), `measured` (from a ride), `estimated` (an FTP adopted from the
  estimate, a heart rate from H1 or H2) or `missing`. Missing data never blocks the plan.

### G5 — What a Manual rider can aim at for an event

One suggestion for the event that steers the plan (G3), when it has an expected time. **Every number here is Velomine's
own**: a suggestion the rider can change, never a published method or a requirement.

- **The long ride** is 85 % of the event's expected time, rounded down to a whole hour (at least 1 h).
- **The week** is 1.75 times the long ride, rounded up to a whole hour.

An event expected to take 5 h gives one ride over 4 h and about 7 h a week; one of 8 h 30 gives 7 h and 13 h a week. There
is no suggestion without an expected time, when the long ride would round to under an hour, or once the rider's weekly time
value is at or above it. Code: `EventPreparation.Aim` (`aimWeeklyMinutes`, `aimLongRideMinutes`).

## Session recipes

Every planned session is one of these fifteen recipes, scaled to the day. Each block has a length, a % FTP band (P4), a
% threshold heart-rate band (H5) and a feel band (F1); a `–` is a block that has no target in that signal. The
rider-facing names are approved by the owner. Code: `Recipes.cs`, `SessionPlan.cs`, `SessionTargets.cs`.

| Code | Coaches call it | Rider sees (English · Italian) | Least | Quality | Blocks: minutes @ % FTP · % threshold HR · feel | Goals |
|------|-----------------|-------------------------------|-------|---------|--------------------------------------------------|-------|
| R01 | Easy spin (recovery) | Easy spin · Giro defaticante | 30 | no | 30 @ 40–55 · 60–80 · 1–2 | all five |
| R02 | Endurance | Easy ride · Giro tranquillo | 45 | no | 10 @ 45–60 · 70–80 · 2–3; 50 @ 56–75 · 81–89 · 3–4 | all five |
| R03 | Long ride | Long ride · Uscita lunga | 60 | no | 10 @ 45–60 · 70–80 · 2–3; 90 @ 56–75 · 81–89 · 3–4; 20 @ 70–80 · 88–93 · 4 | all five |
| R04 | Tempo | Steady pace · Ritmo costante | 60 | no | 15 @ 45–65 · 75–85 · 2–3; 40 @ 76–90 · 90–93 · 4–5; 5 @ 40–55 · 70–80 · 2; 10 @ 40–55 · 70–80 · 2 | fitter, event |
| R05 | Sweet spot | Strong and steady · Forte e costante | 60 | yes | 15 @ 55–70 · 80–88 · 3; 40 @ 88–94 · 91–97 · 5–6; 5 @ 40–55 · 70–80 · 2; 10 @ 40–55 · 70–80 · 2 | fitter, faster, event |
| R06 | Threshold | At your limit · Al limite | 50 | yes | 15 @ 65–80 · 85–92 · 4; 30 @ 95–105 · 94–102 · 6–7; 10 @ 40–55 · 70–80 · 2; 10 @ 40–55 · 70–80 · 2 | faster, event |
| R07 | Climbing repeats | Hill repeats · Ripetute in salita | 70 | yes | 15 @ 65–80 · 85–92 · 4; 25 @ 95–105 · 94–102 · 6–7; 20 @ 40–55 · 70–80 · 2; 10 @ 40–55 · 70–80 · 2 | faster |
| R08 | VO2max 4–5 min | Hard efforts · Sforzi duri | 55 | yes | 20 @ 60–80 · 80–90 · 3–4; 20 @ 106–120 · 94–100 · 8–9 (5-minute efforts); 20 @ 40–55 · 70–80 · 2; 10 @ 40–55 · 70–80 · 2 | fitter, faster |
| R09 | 30/15 | On and off · Acceso e spento | 50 | yes | 20 @ 60–80 · 80–90 · 3–4; 10 @ 115–125 · 94–100 · 8–9 (30-second efforts); 10 @ 40–55 · 70–80 · 2 (15-second recoveries); 10 @ 40–55 · 70–80 · 2 | fitter, faster |
| R10 | Anaerobic capacity | All-out bursts · Scatti al massimo | 45 | yes | 20 @ 60–80 · 80–90 · 3–4; 4 @ 120–130 · – · 9 (60-second efforts); 12 @ 40–55 · 70–80 · 2; 10 @ 40–55 · 70–80 · 2 | faster, event |
| R12 | Cadence | Quick legs · Gambe agili | 45 | no | 60 @ 56–75 · 81–89 · 3–4 | all five |
| R14 | Easy start | First rides · Primi giri | 30 | no | 30 @ – · – · 3–4 | aerobic |
| R15 | Steady build | A little faster · Un po' più veloce | 45 | no | 10 @ – · – · 2–3; 20 @ – · – · 4–5; 5 @ – · – · 2; 10 @ – · – · 2–3 | aerobic |
| R16 | Long and easy (base) | Longer, still easy · Più lungo, sempre facile | 60 | no | 75 @ – · – · 3–4 | aerobic |
| R17 | Keep-it | Keep it going · Mantieni il ritmo | 45 | yes | 10 @ 60–75 · 80–88 · 3; 20 @ 88–94 · 91–97 · 5–6; 5 @ 40–55 · 70–80 · 2; 10 @ 40–55 · 70–80 · 2 | keep |

**Scaling.** A recipe fills the day's minutes: its warm-up and cool-down keep their length, and its work, recovery and
steady blocks grow or shrink in proportion, the longest of them taking the minute that rounding leaves over. A day too
short for those fixed blocks scales the whole session. A day shorter than the recipe's least length gets **R02** instead,
scaled to that day, except for the three gentle base recipes (R14–R16): they scale to whatever the day holds, because R02
would bring the watt and heart-rate targets they deliberately have none of.

**Targets.** A block's watts are its % FTP band against the FTP in use (P6), its heart rate its % threshold band against
the threshold in use (`HeartRates.For`, H2 and H3), and its feel is F1's band. A session stores its recipe and its
percentages, never watts. Without an FTP there is no watt target; the 2.5 W/kg stand-in is never one. Heart rate is no
target on an effort of 2 minutes or less, where it lags. Every heart-rate number is marked estimated when the threshold in
use is H2's estimate.

**A quality session** is one whose main set **starts** at 88 % FTP or more, the sweet-spot floor (P4's Z4 floor is 90 %):
R05–R10, and R17's short strong block. A recipe whose band merely runs into 88 % (R04) is not one. The long ride is load,
not intensity, and is never a quality session: R03, or R16 in the gentle base block.

**The numbers' sources.** Coggan's power levels (TrainingPeaks, "Cycling Power Zones Explained"), Friel's
threshold-heart-rate zones ("Joe Friel's Quick Guide to Setting Zones"), sweet spot 88–94 % FTP (TrainingPeaks, "How to
Train at Your Sweet Spot"; British Cycling, "Understanding intensity 3"), the hard-effort structures of the interval
trials (Seiler 2013, PMID 21812820; Rønnestad 2020, PMID 31977120), the maintenance finding behind R17 (Spiering et al.
2021, PMID 33629972) and the talk test for the easy bands. Velomine's own, and never attributed to a published session: the
warm-up, recovery and cool-down bands; R01's 40 % floor; **R08 and R09's ceiling of 100 % of the threshold**, because a
figure above it could exceed a rider's maximum on the maximum model; **R10's 130 % FTP**; **R03's closing block as a scaled
main block**; the gentle base recipes' feel-only targets; and the fifteen recipes themselves.

## The planned week

Auto training fills the rider's own riding days with the recipes above, one week at a time. The rules are pure functions
(`WeekPlanner.cs`): the setup, the last weeks and today go in, the sessions come out.

- **The week** runs from the member's first day of the week (`MemberClock`). A session is written for each riding day from
  today to its end. The minutes are the rider's hours per week, less what the week already carries; a week planned for the
  first time mid-week is scaled to the days left.
- **The long ride** takes two shares of the week's minutes and every other riding day one: `2 / (days + 1)` of the week. Its
  day is the rider's own choice, else the last free weekend day (Sunday, else Saturday), else the last free day. There is no
  second one when it is already ridden, and none when every remaining day sits next to a hard day the rider already has.
- **Floors and ceilings.** A day is never shorter than its recipe's least length: the easy days give the minutes up, down to
  a floor of 20 minutes. The rider's hours are the ceiling, and a day holds 1440 minutes. Hours that cannot give every day
  its floor keep fewer days; hours that cannot hold one day's floor add nothing to the week.
- **What goes first.** A week too long for its hours or its cap drops its easy days, then its hard days, and never the long
  ride.
- **Stored:** a session's recipe, its block percentages and the day's minutes. Its planned score is L7's, computed on read.
- **A week's planned load** is the sum of its sessions' scores plus what the week has already spent: a day ridden without a
  planned session, today included, is load the week carries and is not planned again.

The order of a goal's hard-day recipes, the gentlest that fits the day first: `R05 → R08 → R09` for `fitter`,
`R05 → R06 → R07 → R08` for `faster` and `event`, `R17` for `keep`, and none for `aerobic`.

### W1 — Two hard days and three loaded days

A **hard day** is a quality session (see *Session recipes*); the rider never reads the word quality. A week has **two** of
them, **one** under 4 hours a week, **never on consecutive days**, **never the day before or after the long ride**, and
never next to a hard day the week already has. When the rider's days cannot keep that apart, the second hard day goes, and
then the first: a week with no hard day is a correct week.

A **loaded day** is a hard day, or the long ride when it carries **more than 35 %** of the week's planned load. A week has
**three loaded days at most, never on consecutive days**. The long ride never spends one of the two hard-day slots. The
planner and a move both judge it with `WeekPlanner.IsLongRideLoaded`, over the same load, so a week never has two answers.

Source: CTS's "two hard days a week, never back to back" (coaching practice); the 88 % sweet-spot boundary and the 35 %
share are Velomine's own.

### W2 — The build cycle

Three weeks are built and the fourth is lighter; from the year of birth 50 the cycle is two and one. The count is the weeks
that carry sessions since the **last lighter week**, which the plan records. A week once recorded as lighter **stays
lighter**.

An **early lighter week** follows **three completed days in a row in F2's rest band** (below 35). Today's own readiness is
not part of it, because the week is planned in the morning.

Source: 3:1 is coaching practice (the recovery week of the British Cycling beginner plan, Rutberg's week 4 of 8,
TrainingPeaks and CTS); 2:1 is Friel's "older athletes need longer recovery", with the 50 cut as Velomine's own; the three
rest-band days are Velomine's own.

### W3 — The lighter week

A lighter week carries **65 % of the last normal week's load at most**, on the same riding days, and keeps **one short hard
day, at most 60 minutes**, unless the cap cannot hold it. It never counts towards W4's mean.

Source: no source gives a verified figure for how much lighter, so the 65 % is Velomine's own; the short hard day is
Friel's "two or three days of short, higher-intensity sessions".

### W4 — The ramp

A week grows by **10 %** past the **mean of the last four normal weeks**, and **only after a week where everything planned
was done** (every session `done`, or `easy` and ridden); otherwise it is held to that mean. It is never above the rider's
hours.

A **normal week** is a completed week that has a ride and was not made lighter. Without a normal week there is no ramp.

When the cap binds, the days shrink together: a capped week is a **shorter** week and never a harder one. If even the
20-minute floor is over it, the last easy day goes, then a hard day, and never the long ride.

Source: the 10 % cap is a conservative default with no trial behind it (the one randomised trial of a 10 % rule found no
benefit, PMID 17940147); measuring it against the normal weeks only is Velomine's own. Velomine MUST NOT present the 10 %
as a safety fact.

### W5 — The gentle base block

With fewer than **4 weeks of rides** (G1's first rule) or **back from a break** (G1's 10 days without a ride) the week is
the gentle base block: **R14, R15 and R16 only**, feel targets only, **no intervals**, **no feel number above 6**, and **no
ramp**. Back from a break the week is no longer than the hours the recent normal weeks really took, however far back the
last of them was, whatever the setup now says. A rider with no recent weeks gets their own hours. The block is never named
to the rider.

Source: Velomine's own (G1).

### W6 — Making today easy

**The triggers.** A check-in that answers F2's worst on one of its items (**sleep 1**, **fatigue 5** or **soreness 5**) or a
**readiness below 35**, F2's rest band, makes **today's hard session** an endurance one as soon as the check-in is saved.
Without a check-in, or without the wellbeing terms accepted, **L2's form below −30** makes the next hard day easy in the
night's own run. The one reason given is sleep first, then fatigue, then soreness.

**The replacement.** The hard session becomes **R02** (56–75 % FTP in its main set, **feel 3–4**) at the same length or
shorter, never longer.

**Where the hard work goes.** It moves to the first **later free riding day** of the week where W1 still holds: not beside
another hard day or the long ride, and **three loaded days at most**. When no day fits, it is **dropped**, never piled onto
another day.

**By hand.**
- *Make today easy* applies to today's session only. *Back to the plan* undoes it the same day and takes back the copy a
  check-in had moved.
- *Move* takes a session to any day left this week. A hard day is refused beside another hard day or the long ride, and the
  refusal names the nearest day that works. A session the rider moved is never rewritten at night.
- *Skip* takes an optional reason and leaves the session on its own day; nothing moves to a later day.

**A ticked session is never undone.** *Back to the plan* refuses once a ride has answered the session, and the night's
planning never removes a ticked session, whatever its state says.

**A change that loses its row answers 409.** The night replaces every planned session of today and later with new ids, so
an easy, a move or a skip issued at that moment updates no row; each endpoint catches that and answers 409.

**A check-in's answers are never returned to anyone but the owner through the plan:** the owner-only week endpoint carries
the reason code and nothing else.

The trigger set, the endurance replacement and the rule that the hard work moves rather than piles up are Velomine's own.
Code: `SessionAdaptation.cs`, `TrainingPlanSweeper.cs`, `Features/Wellbeing/SaveCheckIn.cs`.

### W7 — A session's shape

How long, **about** how far and how much climbing (the long ride and the climbing session only), and how hard; never a
route, a speed or a pace. All of it is computed when the week is read and never stored. **Every rule and every number is
Velomine's own.** Code: `SessionShape.cs`.

**About how far.** Only the long ride (R03 or R16) and the climbing session (R07) carry a distance: the session's minutes at
the rider's **usual moving speed** (G3's `EventPreparation.UsualSpeedMs`; with no event, every recent ride counts), **rounded
to the nearest 5 km** (halves up, at least 5 km), and empty without a ride to read a speed from. With no steering event and a
*Build endurance* goal that has a target, the long ride is never longer than that target. Example: 100 km ridden in 4 h is
25 km/h, a 195-minute long ride is 81.25 km, shown as **80 km**.

**About how much climbing.** The distance (before rounding) times a **climbing ratio**, rounded to the nearest 50 m. The
ratio is the steering event's own when it has a distance and a climbing: Granfondo Bergamo, 2,140 m over 122 km, is 17.5 m
per km. Otherwise it is the rider's own over the last 90 days, counting only rides that have climbing recorded; empty when
none has, so a rider is never told "0 m climbing" for lack of data. 81.25 km at 17.5 m per km is 1,421.9 m, shown as
**1,400 m**.

**How hard.** The effort of the session's **longest main block** (the first on a tie), in the first of these that the
rider's data allows:

1. **A power range** when the rider has an FTP: the block's % FTP band (P4). FTP 255 W, R03's 56–75 %: **143–191 W**.
2. **A heart-rate range** when the rider has a heart-rate monitor (a ready ride with heart rate, or a maximum or threshold
   the rider set or a ride measured), and the block has a heart-rate target and is longer than two minutes: the block's
   % threshold band (H5) of the threshold in use (H3), marked estimated when that is H2's.
3. **An effort code** otherwise, from the middle of the block's feel band (F1): under 2.5 `very_easy`, under 4.5 `easy`,
   under 6 `steady`, under 8 `hard`, else `very_hard`.

**The flat-area alternative.** A climbing session (R07) also says how to ride it on the flat or indoors: **3 repetitions**,
each **(the session's minutes − 35) / 3 minutes** (the 15-minute warm-up, the 10-minute cool-down and two 5-minute
recoveries are the rest), rounded, at most 20, at **80–90 % FTP**, else **90–94 % of the threshold** (H5's zone 3), else the
effort code `steady`. A 70-minute session at FTP 255 W is 3 × 12 minutes at **204–230 W** (0.8 × 255 = 204, 0.9 × 255 =
229.5, which rounds to the even 230).

**Missing data never blocks the plan:** the session still has its minutes, its recipe and an effort code, and leaves the
numbers it cannot work out empty.

## Estimated power

For a ride with no power at all, outdoors or unknown, not an e-bike, with a rider weight:

```
F = m·g·(Crr·cos θ + sin θ) + ½·ρ·CdA·v² + m·a
P = clamp(F·v, 0, 2000 W)
```

| Constant | Value |
|----------|-------|
| `g` | 9.81 m/s² |
| `ρ` | 1.225 kg/m³ (15 °C, still air, no altitude correction) |
| `v` | 5-sample median speed; below 0.5 m/s the sample is 0 W |
| `a` | `(v − v_prev)/dt`, clamped to ±1.5 m/s² |
| grade | altitude change over ±5 s ÷ distance, at least 5 m, clamped to ±25 % |
| `m` | rider weight + bike weight (the bike's own, else the kind's default) |

| Kind | Crr | CdA (m²) | Bike kg |
|------|-----|----------|---------|
| road | 0.004 | 0.32 | 8.5 |
| timetrial, track | 0.004 | 0.25 | 9 |
| gravel | 0.008 | 0.36 | 9.5 |
| mountain | 0.012 | 0.45 | 13 |
| city | 0.008 | 0.55 | 15 |
| other | 0.006 | 0.40 | 11 |

No drivetrain loss is applied. The estimated TSS uses the FTP at read, or `2.5 W/kg` when the rider has none; the
stand-in is never stored. Estimated watts MUST NOT feed power bests, the power curve, FTP suggestions, records, critical
power, W′ balance, decoupling or power zones. They MAY feed the effort score only through L1's last fallback.

Source: Martin JC et al. *Validation of a mathematical model for road cycling power.* J Appl Biomech 1998 (PMID
28121252); Strava's published description of its estimate.

## Route profile and search

A route has no time and no sensor data (`docs/rules/app.md`, *Words*). What search compares is measured once, when the route is saved,
from its line and elevation, and is the same for every rider. A
rider's own time and effort are computed when they search and never stored on the route. A change to anything in this
section raises the route-analysis version, and routes are measured again, as rule 3 does for rides.

### S1 — Reference rider and estimated moving time

The estimated moving time of a route is the time one fixed reference rider needs at one fixed effort, using the
*Estimated power* force balance with `a = 0` solved for speed at constant power.

| Item | Value |
|------|-------|
| Rider and bike | 75 kg rider, 8.5 kg bike (the road row), so `m` = 83.5 kg; `Crr` 0.004, `CdA` 0.32 m² |
| FTP | 2.5 W/kg × 75 kg = 187.5 W (the stand-in used when a rider has none) |
| Effort | 65 % of FTP = 121.9 W, the middle of P4's zone 2 |
| Steps | The line is cut into 100 m steps; each step's grade is the elevation change over the 200 m centred on it, clamped to ±25 % |
| Descents | Speed is capped at 50 km/h |
| Moving time | Σ step length ÷ step speed; no stops are added |

Worked values (hand-solved, `g` = 9.81, `ρ` = 1.225; tests allow 0.1 km/h): flat 28.4 km/h; 5 % 9.6 km/h; 8 % 6.3 km/h;
10 % 5.1 km/h.

A line with no elevation has no grade, so it gets no estimated time; it is "unknown", never flat.

### S2 — Easy, hard and the measured climbs

- **Sustained grade**: a grade over 200 m, as in S1. The *steepest sustained grade* is the largest of them.
- **Steady climb**: at least 500 m at 3 % or more, bridging dips shorter than 100 m. The *longest steady climb* is its
  length.
- **Loop**: the start and the end are within 300 m of each other.
- **Easy for a rider**: at 65 % of their FTP (2.5 W/kg when they have none), with their weight and the road bike's
  constants (reference weight 75 kg when they have none), their speed on every step of the route is at least **6 km/h**.
  For the reference rider that means no sustained grade above about 8.5 %.
- **Hard for a rider**: the route is not easy for them. The further and longer it falls under 6 km/h, the harder it
  ranks.
- A route with no elevation is neither easy nor hard.

### S3 — The profile vector

Eighteen numbers, each between 0 and 1. Every cap is fixed, never taken from the data, so a stored vector stays valid
as routes are added.

| Part | Count | How |
|------|-------|-----|
| Share of the distance at a grade | 8 | Bands ≤ −6, −6 to −2, −2 to 2, 2 to 4, 4 to 6, 6 to 8, 8 to 10, over 10 % |
| Distance | 1 | `ln(1 + km) ÷ ln(1 + 200)` |
| Climbing per km | 1 | m/km ÷ 40 |
| Steepest sustained grade | 1 | % ÷ 20 |
| Longest steady climb | 1 | km ÷ 20 |
| Estimated moving time | 1 | hours ÷ 8 |
| Loop | 1 | 0 or 1 |
| Surface | 4 | One value each for road, gravel, mountain, mixed |

Each value is clamped to 1. The exact filters (distance, climbing, surface, bounding box) are also stored as ordinary
columns.

### S4 — Intents

An intent has **limits**, which filter in SQL, and a **target**, which the vector ranks by.

| Intent | Limit | Target |
|--------|-------|--------|
| easy | steepest ≤ 8 %, climbing ≤ 12 m/km | 6 m/km, steepest 4 % |
| hard | steepest ≥ 8 % or climbing ≥ 20 m/km | 25 m/km, steepest 10 % |
| steep climbs | steepest ≥ 8 % | steepest 10–12 % |
| flat | climbing ≤ 5 m/km, steepest ≤ 3 % | 2 m/km |
| rolling | climbing 8–18 m/km, steepest ≤ 8 % | 12 m/km |
| short | distance ≤ 30 km | 20 km |
| long | distance ≥ 60 km | 90 km |
| loop | loop | none |
| road, gravel | surface is it; "mixed" matches either | none |

A rider's own "rideable at my easy effort" control uses S2 and not these limits. Easy and hard together, flat and
steep climbs together, or short and long together, conflict and are put to the rider.

**Reading a sentence.** A negation word (no, not, nothing, never, without, "don't" and its kin, non, mai, senza, niente,
nessun) drops itself and the two words after it, up to a "but" or "ma"; the goal sentence of G2 drops four words. So
"something to unwind, nothing steep" asks only for easy. A phrase that is a wish of its own ("no hills", "senza salite")
stays. With the model, a clause becomes an intent only when its closest phrase scores at least 0.84 and beats the next
intent by at least 0.01. Both are a first guess from 42 clauses (30 Nov 2026), few of them Italian: this model scores every
clause between 0.73 and 0.97, so a lone threshold rejects nothing.

**Hard, experimental.** When hard is asked, the ranking adds how far the route falls under 6 km/h, approximated by the share
of the distance over 8 % (the last two bands of S3) times the distance, in kilometres, capped at 10, aimed at the cap. It is
a first guess, switchable in code (`RouteIntents.ExperimentalHardRanking`) until the owner has seen how it works out.

Source: the force balance is *Estimated power*'s (Martin et al. 1998). The reference rider, the 6 km/h floor, the 200 m
and 500 m windows, the vector and the intents are Velomine's own.

### S5 — A rider's own time for a route

How long a route takes the rider who looks at it, computed on read and never stored. Climbing counts as extra flat
distance, so one pace covers flat and hilly rides:

```
flat metres = distance + 20 × climbing
pace        = median over past rides of (flat metres / moving time)
time        = flat metres of the route / pace
```

- The rides are the rider's newest 20 of the last 365 days: outdoors, without a motor, at least 5 km, with a moving
  time and climbing. With fewer than 3 there is no pace.
- Without a pace the time is S1's formula with the rider's own FTP and weight, and without those it is the reference
  rider's. The page says which of the three it shows.
- It is moving time, like S1's; no stops are added. A line with no elevation has no time.

The 20 and the median are Velomine's own, chosen on the demo's real rides (`Features/Demo/Rides`), each ride against the
ones before it: 39 of 43 within 15 %. S1 with the rider's FTP gave 27 (28 Dec 2026). Any value from 18 to 40 does about
as well. Code: `RiderPace.cs`, test `RiderPaceTests`.

## Where Velomine defines its own score

These are legitimate, but they are Velomine's and must never be presented as a published method or compared with
another platform's number:

- hrTSS (H8) — squared heart-rate intensity.
- feel score (F1) — squared RPE.
- readiness (F2) — the weighted sum above.
- the intensity labels (L5) — thresholds added to Treff's PI.
- "heavy week" (L3) — 1.5 × the usual strain.
- the planned effort score (L7) — P3's form with the middle of a recipe's band as the block's intensity.
- the session score (L8) — time 40 %, effort 40 % and time in target 20 %, or time and effort 50/50 without the leading
  signal, and 1.5 times the plan before an effort is too much.
- the long-term goals' suggested target (G2) — the 7 %, 25 % and 10 steps and their rounding.
- the planned week (W1–W5) — the hard-day and loaded-day limits, the cycle, the 65 % lighter week, the 10 % ramp and the
  gentle base block. The coaching practice behind their shape is cited, but no published algorithm plans a week this way,
  so none of it is presented as one.
- the route profile, easy and hard for a rider, the intents and a rider's own time (S1–S5) — the reference
  rider, the 6 km/h floor, the
  windows, the vector and the targets.
- making today easy (W6) — the trigger set, the endurance replacement and the rule that the hard work moves to another
  day or goes. Its pieces are F2's band, L2's form floor and W1's spacing, but the adaptation itself is Velomine's own.
