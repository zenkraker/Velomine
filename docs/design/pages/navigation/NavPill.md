# NavPill

The phone's main navigation: a floating glass pill with five destinations, Activities, Routes, Progress, Plan and Club, above the content and the safe area, the same five on every phone screen. The Workshop is not in it: Profile opens it with a row under its header, and the Workshop pages keep a back arrow to Profile and light no item. Plan holds Training (only with auto training on), Goals, My Condition and, for a club's coach, the Athletes.

**The consumer provides** the destinations (five) and the current one. A destination with sub-pages (Activities: Next and Logbook; Progress; Plan) opens its first page, and the sub-pages are a menu on the page title (`PageSectionSwitcher`: the title is a 48 high button with a chevron, the Plan pages under the caption "Plan"). A ride in progress shows as a banner above the pill.

**Do**
- `glass` (rgba, never an ad-hoc opacity) with `blur-glass` 20 and `shadow-float` (0 12 32; `floatShadowOf` in code, shared with the map info card), `radius-pill`, 64 px tall, at most 420 px wide, inset `space-md` from the edges.
- The selected item sits on `accent-soft` in `on-accent-soft`; icons filled when selected, outlined otherwise.
- The pill slides away while the page scrolls down and returns on scroll up; with reduced motion it stays.
- Pages leave room under their content so the last card clears the pill.

**Don't**
- Add any item beyond these five, or a floating action button beside it. Kit check: the kit's `renderMobile` draws Rides, Routes, Progress, Plan, Club on every screen, Workshop screens included (nothing lit there).
- Draw only the selected item's label, as Stitch's five-item pill does: Stitch shows icon-only unselected items, which with five destinations and Italian words leaves them unnamed on screen, so the app keeps every label (recorded choice, owner to confirm).
- Drop labels: with five items the labels stay and the row scales down as a whole when the window is too narrow for them at `nav-label` size; the pill keeps its 420 px maximum.

**Flutter:** `FloatingNavPill` in `home_shell.dart`; sizes in `AppNav`.
