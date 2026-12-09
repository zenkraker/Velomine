# ProgressPhone

The Progress overview on a phone (under 600 dp): the same cards as on the desktop in one column, the sub-pages in a menu on the title, and the glass nav pill floating over the bottom.

**The consumer provides** the rider's numbers for the chosen sport.

**Layout**
- Title row: a `caption` "Progress" above the title, which is a 48 high button with a chevron (the shared `PageSectionSwitcher`); the sport as one chip that opens a sheet ("Sport: Road ▾"), and the `⋯` menu.
- The title button opens a small menu (`card-raised`, `radius-lg`, `shadow-float`, 210 wide) of Overview, Fitness, Power, Totals, Wellbeing: each entry 48 high with `radius-md`, the current one on `accent-soft` with `on-accent-soft` text. Esc or choosing an entry closes it. Activities uses the same switcher for Next and Logbook. From 600 dp there is no switcher: the sidebar or the rail holds the pages.
- With auto training on, the slim Today strip first (as on the desktop), linking to Training.
- Readiness full width; Form and This week side by side (smaller `kpi`, no link: the whole card opens its page); Next event; Distance per week with its period control.
- Bar labels every third week. Page padding `space-lg`; room under the last card for the pill.
