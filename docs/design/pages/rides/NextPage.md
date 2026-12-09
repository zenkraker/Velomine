# NextPage

Next: what the rider can start from the phone. Route `/next`, `features/rides/next_screen.dart`. It is the first page of Activities; the second is the Logbook ([RidesPage](RidesPage.md)).

**Recorded choice (design first):** Next is one list of **cards**, one per thing the rider can ride today, in this order:

1. **Today's training session**, only with auto training on: its name, its minutes and the one sentence the plan already gives it. No card when there is no session today.
2. **Club activities the rider joined, on their day**: the title, the meeting time and place, the pace, and the route's name when the activity has one. One card each.
3. **Routes the rider chose with "Ride this"** (on a route's own page): the route's name, its distance and climbing, and its surface.
4. **Just ride**, always last: a plain recording with no plan.

- Every card has the same parts as any card: a title, a `caption` line of facts, one `body` sentence, and one action at its foot. The action is **Start** on the phone (a text button, `accent-strong`). On the web and on iOS there is no recorder, so there is **no Start**: a card that has a route says **Download route** instead (the route as a GPX file, the same as on the route's page); a card without a route has no action.
- A card's title is `card-title`, its facts and sentence are 15 px `ink-muted`, and its Start sits at the start of the card on a phone and at its end from 600 dp. The empty-day sentence carries a **Browse routes** link (`accent-strong`) to Routes.
- The header has no action. **Just ride** is the last card (a plain recording with no plan) and carries the **Start** on the phone; where the phone cannot record, the same card says recording is for the phone app.
- Start opens the recorder with that item attached (see [RecordingLivePhone](RecordingLivePhone.md)). Only a card's Start starts with a plan; the header's Just ride starts with none.
- Nothing planned and no route chosen: one sentence in place of the cards, "Nothing planned for today. Pick a route in Routes and choose Ride this." The Just ride card still shows.
- On a phone the page carries the two Activities chips (Next, Logbook) above the title, as Progress does; from 600 dp the rail or the sidebar does that.
- A club never sees any of this. A club activity card shows the club's own plan and nothing about what the rider recorded.

**Don't**
- Show a Start on the web or on iOS, or a second main action.
- Show a training card when auto training is off, or a club activity on a day other than its own.
- Draw a route's line on this page: the map is on the route's page and in the recorder.

**Flutter:** `NextScreen`, `NextViewModel` and `NextState` in `features/rides/`; each item is an `AppCard`, and Start or Download route is a text button in its foot.

## Kit check (Section 4 redo)

Caption "Activities", title "Next", subtitle "What you can ride today.", the empty-day sentence with its Browse routes link, and the Just ride card with Start follow the kit's Next screens (web and app). The old header Just ride button and the separate phone-only empty state are gone. The kit has no picture to compare with (empty `screenshot` field), so this rests on the kit's HTML.
