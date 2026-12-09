# RideDetailPage

Activity: one activity with everything read from its file. Route `/rides/:id`, `features/rides/detail/ride_detail_screen.dart`.

**Recorded choice (design first):** the bike is a **card**, not a menu entry. The page draws a Bike card with the bike's name, "Default" and its distance, and one **Change** action that opens a sheet of the rider's active bikes (plus "No bike"); the `⋯` menu does not mention the bike. The mock-up below already drew it this way, and the code agrees.

- The `⋯` menu holds editing the title and description (the [RideTextSheet](RideTextSheet.md)), the activity details (the [RideTypeSheet](RideTypeSheet.md)), Download original file, Download as FIT (only when the original is not a FIT file) and Delete (last, after a divider, in danger red). The owner only: a coach's view of the activity has no menu entries for the file.
- When an activity looks like an open training session from the day before or after, a card above the map asks "Was this your Thursday strong and steady?" with Yes (ticks it) and No (never asked again for this activity). The same question is in the inbox. With auto training off it never appears.
- The route map leads, then the numbers: four headline numbers, then every other number the activity has as tiles on one card, never loose on the page.
- The charts share one cursor; the zones card switches between heart rate and power. Laps, how the activity felt (RPE), the Bike card, and who looked follow. A ride with no bike and none on the account has no Bike card at all; a bike that has been archived is still offered on the activity that used it.

- **Kit order and sizes (Activity Detail):** header (parent caption, title, date and type), then **How hard was it?** right under it, then the map with its glass info card, then **Numbers**: the leading numbers at `kpi-mobile` (32/36) on a phone and `kpi` from 600 dp, a `hairline` inside the card, then the other figures at `stat`, the source notes, and last the telemetry charts. The Stitch sample's compact "Log effort" toggle, the sport and bike chips in the header and its own Change bike / Who looked / Edit modals are not copied: the effort chips stay open, and type, bike and visits keep their existing sheets and cards.
