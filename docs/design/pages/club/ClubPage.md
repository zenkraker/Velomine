# ClubPage

Club: the rider's club. Route `/club`, `features/club/club_screen.dart` and `features/club/widgets/`.

**Recorded choice (design first):** the club's name is written **once**. The page's `h1` is "Club" — the destination's own name, at every width and on both branches, with no `caption` above it, because Club is a destination and not a section's sub-page — and the club's name is the title of the first card, with the member's role badge and the member count beside it. The mock-up drew the name twice (as the `h1` and again on the card); the card keeps it. For a rider in no club the same `h1` opens [NoClubPage](NoClubPage.md), so the destination reads the same whether or not there is a club. Today's code titles the page with the club's name, with "Club" in a `caption` above it; this page is the change, and the code follows it.

- Under the club's name the hero card has one caption line: home base · discipline · how to join ("Vancouver, BC · Road · Open to join"), parts left out when empty.
- The header's `⋯` menu: **Edit club** for the owner (a sheet with home base, discipline and join policy; Cancel and Save), then, last and in `danger` and confirmed, **Leave club** for a member or **New code** for the owner (the owner cannot leave).
- Owner and coaches see the plan, the join code, join requests, members ("N members →" on the hero card opens the Members page: the club roster with initials, name, role badge and the day they joined, role changes in each row's menu, the owner's "Growing the club" prompt and "Copy invite link"), the location and the athletes; riders see the activities, the routes and what they share.
- Each card links to its full page: club activities, routes, athletes.
- The activities card draws each ride with the same `ClubRideRow` as the club's activities page: date block, title, time, place and pace, and its state as badges.
- Every count appears once: the member count on the hero card, the plan's "24 of 50" on the plan card. They are two different facts and neither repeats the other.
- States: a first load is a loading state; a failed load is an error state with a retry; a club with no upcoming activities, no routes or no members says so in that card rather than drawing an empty list.
