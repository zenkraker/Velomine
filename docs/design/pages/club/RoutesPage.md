# RoutesPage

Routes: the rider's own routes and the ones other riders shared. Route `/routes` (an address kept from `/club/routes` still opens it), `features/routes/routes_screen.dart`. It is a destination of its own in the navigation, open to a rider with no club.

- Add a route is the page's one action. A two-way control at the top picks **My routes** (the default) or **Shared routes** (what other riders shared with the club or with everyone on this server, the rider's own included). Surface filter chips and the sort sit under it, above a grid of route cards, each with the line drawn on the dimmed map.
- A card in Shared routes says who added it, by display name. My routes has the Add a route button in its empty state; Shared routes has none.
- There is no caption above the title: Routes is not a page of the club.
