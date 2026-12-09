# RidesPage

Activities: the rider's list of activities, newest first. Route `/rides`, `features/rides/rides_screen.dart`.

- **Upload activity** is the page's one action. It opens a popover with two rows: "Drop files or folder here / or click to browse · .fit, .gpx, .tcx, .gz" (on a phone, "Choose files") and "Import from Strava". There is no `⋯` menu and no separate drop card; on the web a file dropped anywhere over the page is still taken, and the bulk-upload report card still shows its summary.
- From 600 dp the filters sit on the page in one row: search, a **Type: All ▾** dropdown (All, Road, Gravel, Mountain, Track, Indoor, Commute) and a labelled **Choose dates** pill. On a phone one **Filters** button (right-aligned, under the Next / Logbook switcher) opens a collapsible drawer with the search, the dates pill and the type chips. Below 900 dp the search sits on its own row above the buttons. Cards sit in a two-column grid on the web.
- A rider in no club sees [the solo line](SoloClubBanner.md) above the list, until they put it away.
- Each activity is a card: its title, "Sun 16 Nov · 08:42" ("16 Nov" on a phone) and a type badge, then up to six labelled facts (Distance, Moving time, Climbing, Avg speed, Avg power, Avg HR; three on a phone, short labels) in a three-column grid. An activity still being read shows "Reading the file…"; a failed one shows why.


## Kit check (Section 4 redo)

Checked against the kit's HTML structure for Logbook web and app (Night and Day); the kit's `screenshot` field is empty in this project, so there is no Stitch picture to overlay. Built: Upload popover, Type dropdown, Choose dates pill, Filters drawer, two-column cards with six labelled facts. Normalised power is no longer shown on a card (the kit has no such fact).
