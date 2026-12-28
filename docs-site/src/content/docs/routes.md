---
title: Routes
description: Your routes, routes others shared, and finding one by how you feel.
---

A **route** is a line on the map with its distance and climbing, and nothing about when or how fast anyone rode it. **Routes** is a page of its own in the menu, open to a rider with no club.

## My routes, Shared routes, Search the map

**Find it:** Routes, then the control at the top.

One control at the top picks the view:

- **My routes** is every route you own. Add one from an activity of yours or from a GPX file.
- **Shared routes** is what other riders showed to your club or to everyone on this server, with the display name of whoever added each.
- **Search the map** finds routes that start in the part of the map you are looking at (see below).

Filter by surface (road, gravel, mountain, mixed) and sort the grid. Each card draws the line on the map.

## Adding and sharing a route

**Find it:** Routes › *Add a route*, and Routes › a route › `⋯` › *Who can see it*.

A route made from an activity is a copy trimmed for privacy: your privacy zones and the hidden start and end are already applied, and the preview shows exactly what the people you share with will see.

**Who can see it** has three choices, and you can change it any time from the route's `⋯` menu:

- **Only me** (the default).
- **My club**, which is off until you join one.
- **Everyone** on this server. Your display name is visible to them.

It is always a single rider who shares a route, never the club. Choosing *Only me* later withdraws the route from others while it stays yours. Only the owner can edit or delete a route.

## A route's page

**Find it:** Routes › a route.

*Download GPX* is the one action. The page shows distance, climbing, surface, who can see it and an **estimated time** for you, and says what it comes from: the pace of your past activities, once you have at least three outdoors and without a motor in the last year; otherwise your FTP and weight; otherwise a reference rider (75 kg, easy effort at 65 % of FTP). A line with no elevation has no estimate. Choose **Ride this** to put the route on [Next](/docs/activities-and-recording/).

## Search the map

**Find it:** Routes › Search the map. The sentence box is *What do you feel like riding?* above the controls.

Pan or zoom, and the list under the map shows up to 50 routes that start in view, nearest the middle first. Every card shows your own time, such as *About 2 h 05 min for you, at the pace of your past rides*, worked out as on [a route's page](#a-routes-page) and never stored.

**Exact controls:** surface, the longest distance, the longest time, and *Rideable at my easy effort*: no step of the route falls under 6 km/h at 65 % of your FTP.

**What do you feel like riding?** Type a sentence in English or Italian, such as *a steep climb and I want to sweat* or *qualcosa di tranquillo*. Velomine reads it into wishes: easy, hard, steep climbs, flat, rolling, short, long, loop, road, gravel. Each wish is a chip you can drop; the wishes filter the routes and rank them nearest their target.

- Wishes that pull apart (easy and hard, flat and steep climbs, short and long) are shown as two chips: tap the one you meant.
- What Velomine cannot measure, like *scenic* or *quiet roads*, is named as *Couldn't use*, and the rest still applies.
- A word after *no*, *not*, *nothing*, *senza* or *niente* is dropped, so *nothing steep* does not ask for steep climbs. It does not yet keep steep routes out of the results.
- *Hard* also ranks routes by how many kilometres fall under 6 km/h. That ranking is experimental.

Behind the box is a small language model that runs in its own container on your server. Your sentence goes only to your own server and is never logged or stored. If the model is off or does not answer, a word list in both languages reads the sentence instead, and everything else works. See [Route search by feel](/docs/self-hosting/#route-search-by-feel) to run it, size it, or turn it off.

Routes are matched by a measured profile (how much of the line lies at each gradient, its steepest and longest climbs, whether it is a loop and its estimated time), never by their names or descriptions. Activities are never searched.

## Reporting and moderation

**Find it:** Routes › a route › `⋯` › *Report this route*. For moderators: Routes › `⋯` › *Reported routes*.

Any rider who can see a shared route can **report** it from its `⋯` menu with a short reason. A club's admin sees reports about routes shared with their club, and the server's admin sees those shared with everyone. A moderator can **hide** a route: it leaves lists, the map and search for everyone but its owner, who keeps it, is told who hid it and cannot share it again until it is shown. Nothing is deleted. The reports page lists what was reported and what is hidden.
