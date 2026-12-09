# PowerPage

Progress → Power answers "What is my power profile?": the numbers riders train by on top, the power curve and best efforts under them.

**The consumer provides** the rider card, the FTP with where it came from and today's estimate, critical power and W′, the VO2max estimate, and the best power per duration for the chosen range.

**Layout**
- Title row: "Progress" caption, `page-title` and the `⋯` menu. The range control sits in the title row of the power curve card, as `controls/Controls.md` says.
- First, full width: **Your numbers** (the rider card of Pack 2): only what no other card on this page shows, each with where it came from: maximum heart rate, threshold heart rate, FTP as W/kg, and peak power, the best 5 seconds of the last 90 days (the same number as the curve's 5 s point). Wide windows only. Its link "Whole rider card →" opens the full card in a sheet (every number with its source: FTP and W/kg, critical power, W′ and peak, the 90-day bests with their rides, both heart-rate numbers, eight weeks of efficiency, the 90-day totals, today's fitness and form, the next event); a best effort in the sheet opens its ride.
- Row 1, three cards: **FTP** with W/kg and where it came from; when the estimate differs from the FTP in use, the card shows it with an "Use 2xx W" button. **Critical power** with W′. **VO2max estimate** with what it was computed from.
- Row 2, two thirds and one third: **Power curve** on a log time axis (1 s to 1 h), a faded area under an `accent-strong` line, the FTP as a dashed `ink-muted` line; **Best efforts** as a table (duration, watts, W/kg) with a link to all durations.

**Phone (below 600 dp):** two cards instead of the five, and no *Your numbers* card (the FTP card's *Peak 5 s* is its peak power). **FTP** carries the number (with where it came from and its date), today's estimate with "Use FTP", and Critical power, VO2max and Peak 5 s as three figures. **Power profile** has a Chart | Table switch beside its title, the range control under it, and shows the curve or the best-efforts table with its link to all durations. The curve's duration axis marks 1 s, 5 s, 30 s, 1 m, 5 m, 20 m and 1 h; a mark whose text would end less than `space-xs` before the next is left out on a narrow chart (the hour always stays), and the last label may reach the chart's right edge.

**Don't** show the power curve without enough rides: show the empty state with what is missing ("Record rides with a power meter to see your curve").
