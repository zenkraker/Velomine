# RouteReportsPage

Reported routes: what riders reported about a shared route, and the routes a moderator hid. Route `/routes/reports`, `features/routes/route_reports_screen.dart`. It is opened from the `⋯` menu of [RoutesPage](../club/RoutesPage.html), and only a moderator is offered it: a club's admin sees the routes shared with their club, the server's admin the routes shared with everyone, and nobody sees another scope's.

- One card per route: its name, who added it and its audience, a count of reports, a "Hidden" badge while it is hidden, and each reporter's words. The page names no reporter.
- **Hide** takes the route out of lists, the map and search for everyone but its owner; **Show again** brings it back. Neither deletes anything: the owner keeps the route, sees on it who hid it, and is notified of both.
- A route can also be hidden from its own page, in the `⋯` menu, by the moderator of its audience. Any rider who can see a route can report it from the same menu, with a short reason; reporting twice changes nothing.
- Empty state: "Nothing has been reported."
