# RouteSearchPage

Search the map: the third choice on [RoutesPage](../club/RoutesPage.html) (My routes, Shared routes, Search the map). It finds the routes the rider may see (their own, their club's, everyone's on this server) that start in the part of the map on screen. `features/routes/route_search_view.dart`.

- A map and a list. From 900 dp the list is beside the map (map 3 parts, list 2); under that the list is under the map. The map is [AppMap](../maps/) with the tiles dimmed; every route is a **start pin** (`accent`), the chosen one larger and `accent-strong` with its line drawn over the map. Pins and cards choose a route; the card's "Open route →" opens its page.
- Panning or zooming asks again once the map has been still for half a second. The server answers at most **50** routes, those starting nearest the middle of the view first; "There are more routes here. Zoom in to see them." says when there are more. Start points are the owner's stored line, so privacy zones and trimming already apply.
- **Exact controls** above the map: surface chips (All surfaces, Road, Gravel, Mountain, Mixed), the longest distance (Any, up to 30, 60, 100 km), the longest time (Any, up to 1, 2, 3 h) and "Rideable at my easy effort" (at 65 % of the rider's FTP no step of the route falls under 6 km/h; a line with no elevation is neither easy nor hard, so it never matches).
- Each card shows the route's distance and climbing, who added it (or "Yours"), and **the rider's own time**: "About 2 h 05 min for you, at 122 W." It is worked out from the rider's FTP and weight for this search and never stored. A rider with no FTP or no weight sees the reference rider's time, labelled "for a reference rider", with a sentence to add their FTP and weight. A line with no elevation has no time.
- Hidden routes are not found, except by their owner. The search is rate limited; what was typed on the map is never logged.
- Empty: "No routes start here. Move the map, or loosen the controls."
