# RouteDetailPage

Route: one route. Route `/routes/:id`, `features/routes/route_detail_screen.dart`.

- Download GPX is the page's one action. Edit (for the member who added it, on [EditRoutePage](../routes/EditRoutePage.html)), **Who can see it** (a sheet with the same Only me, My club, Everyone control as the add page; choosing saves, with the "Saved." badge, and Only me withdraws the route while it stays with its owner), then Delete for good (danger, confirmed) are in the `⋯` menu, for the member who added the route. A route someone else added has no menu: only its owner changes it.
- A rider who can see a route and did not add it has a `⋯` menu with **Report this route**: a sheet with one short reason, sent to the admins who look after the route's audience. The moderator of the audience (the club's admin for a club route, the server's admin for a route shared with everyone) also has **Hide from the people it is shared with**, confirmed. When an admin hid the route, its owner reads who hid it in a card at the top and cannot share it again until it is shown.
- The route card names who can see it beside the distance, climbing and surface. Whoever sees a shared route sees its owner's display name under the title, never an email address. Opening a shared route is not a view of anyone's data, so it is not written to the sharing view log.
