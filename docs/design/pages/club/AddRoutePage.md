# AddRoutePage

Add a route: a full-page form. Route `/routes/new`, `features/routes/route_forms.dart`. Once added, its name, description and surface are changed on [EditRoutePage](../routes/EditRoutePage.html) (`/routes/:id/edit`); the line is fixed when the route is added.

- The line comes from one of the rider's activities or a GPX file, with privacy zones already applied; the preview shows exactly what everyone the route is shared with will see.
- A card titled "Who can see it" holds a [segmented control](../controls/Controls.html) of **Only me** (the default), **My club** and **Everyone**, with one sentence under it saying what the choice means. My club is off for a rider in no club, and the sentence says to join one. The rider can change the choice at any time from the route's `⋯` menu. A rider with no club can add a route.
