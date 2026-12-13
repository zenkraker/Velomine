---
title: Owner decisions left by the Stitch alignment
milestone: 0.4.0
area: app
status: ready
value: rider
effort: 2 days once decided
risk: low  # each decision is small; none changes data
---

## Story

As the owner, I want the places where Stitch and the app still disagree settled, so that the design and the app stay one source of truth. The comparison is in `stitch-alignment-report.md` (owner's copy, "Proposed changes" 1, 6, 7, 9, 10, 11 and 12). The controls, the phone pill, motion, the auth toggle and the Progress states are done.

## Acceptance criteria

- [x] Stitch's DESIGN.md follows the Kit sheet (checked 2026-12-13: glass 0.82, blur 20, sheets 28, no `space-2xl`). Left: DESIGN.md's `opacity.disabled` is 0.5, the Kit and `tokens.json` say 0.4. `navbar.js` not checked.
- [ ] On the phone, `showSheet` forms and every confirmation open as centred dialogs, as Stitch draws them; wider windows keep what they do now.
- [ ] Phone headers follow Stitch: a plain large title on top-level pages, a back arrow and a small title on drill-down pages; the pinned collapsing title is gone from `PageScaffold`.
- [ ] Appearance reads System / Light / Dark (`themeSystem`, `themeLight`, `themeDark`), Italian Sistema / Chiaro / Scuro.
- [x] Stitch's "Download my data" opens no picker, Appearance reads System / Light / Dark, passwords say "At least 10 characters" (checked on Profile · App, 2026-12-13). Left: the diagnostics line still says "and usage data".
- [ ] Small wording alignment (Home first-visit lines, "Back to Training", Events form hints, the Record permission line, Activity detail card titles, Workshop part names, the sidebar account button) matches Stitch in `app_en.arb` and `app_it.arb`.

## Out of scope

- New features the decisions might lead to (diagnostics, an export picker, coach tiles): each becomes its own story.

## Decisions (owner, 2026-12-13)

- Kit sheet wins over DESIGN.md: glass 0.82, blur 20, sheet radius 28, password minimum 10 (the server's), no `space-2xl`. No app change.
- Phone forms and confirmations: centred dialogs everywhere, as Stitch draws them.
- Coach Athletes page: summary tiles and status filters are wanted (`coach-athletes-tiles-filters.md`); "Adjust plan" and the coach code are not.
- Profile: an Anonymous diagnostics switch, off by default (`phone-diagnostics.md`); one full export, no picker; Appearance worded System / Light / Dark.
- Headers: Stitch's plain root and drill-down headers.

Prompt for Stitch, DESIGN.md:

> Update DESIGN.md and navbar.js so they match the Kit sheets exactly; the Kit wins wherever they disagree. Glass is 0.82 alpha (not 0.85). The backdrop blur is 20 px (not backdrop-blur-xl / 24). The bottom sheet's top radius is 28 (not rounded-t-xl / 32). The sidebar's icons and labels are the ones on the Kit "Menus and navigation" sheet. Passwords need at least 10 characters: change every "min 8 characters" hint to "At least 10 characters". Remove `space-2xl`: use space-xl, the largest step. Replace literal values (11 and 10 px text, tracking-*, shadow-[0_8px_20px], opacity steps, px-1.5, py-0.5) with the named tokens. Change no screen layout.

Prompt for Stitch, Profile:

> On the Profile screen (Web and App), "Download my data" downloads the ZIP straight away (the browser's own download, no dialog, no email). Remove the dialog "Choose what to include in your Velomine archive (.zip)" and its three checkboxes: the archive always holds everything. Rename the Appearance options to System, Light and Dark. Keep the Anonymous diagnostics switch, shown off.

Prompt for Stitch, follow-up:

> In DESIGN.md, set `opacity.disabled` to 0.4, as the Kit draws a disabled switch, icon button or chip. On Profile (Web and App), change the Anonymous diagnostics line to "Help improve Velomine with crash reports. Nothing you record is included." (the app sends no usage data).

