---
title: Clubs and coaches
description: Join or start a club, plan activities, and what a coach can see.
---

You can ride on your own and join a club whenever you want. You can leave any time, and your activities stay yours. A rider in no club sees a quiet line above the Logbook, *Ride at your own pace*, with *See clubs* and *Not now* (which puts it away for good).

## Joining

**Find it:** Club (when you are in none). The menu entry is just *Club* until you join; afterwards it carries your club's name.

Three ways in, side by side:

- **With a code.** **Club › *Join with a code***. The owner shares a join code or a link; open it and you are in.
- **Clubs near you.** **Club › *Clubs near you***, or Activities › Logbook › *See clubs*. Sorted by distance from your position or a saved location, widened with the radius chips. Your position only sorts the list and is not kept. **› *Ask to join*** sends a request with an optional word for the owner. You can have one open request, shown as *Waiting for {club}* with *Cancel request*; asking another club withdraws it.
- **Start a club.** **Club › *Start a club***: a name, a location chosen on the map, and whether riders nearby can find it. On a self-hosted server this is available when `VELOMINE__ACCOUNTS__CLUBCREATIONENABLED` is on.

The owner decides each request (**Club › Join requests**). A new member joins as a rider.

## Your club's page

**Find it:** Club. The page shows the club's name with your role and the member count, and one card for each part, each linking to its full page: club activities, routes, athletes, and what you share. Owners and coaches also see the plan (for example *24 of 50* members), the join code, join requests, members and the location.

- **Club › `⋯`** holds *Leave club* for a member, or *New code* for the owner (the owner cannot leave). Both are confirmed.

## Roles

**Find it:** Club › Members. Each member row has a menu to change the role.

| Role | Can |
|------|-----|
| **Member** | See the club's activities, join them, share what they choose. |
| **Coach** | Also plan club activities and read what athletes share with them. |
| **Admin** | Also manage members and their roles, and moderate routes shared with the club. |

A club admin gets no access to a rider's data from their role.

## Club activities and routes

**Find it:** Club › Club activities.

- The page is the club calendar: each activity has a date, meeting time and place, a pace, and may have a route. It shows whether you are in, it is full, or it is cancelled.
- **Club › Club activities › *Plan an activity*** (owners and coaches) is a form with the details, pace, number of places and an optional route.
- **Club › Club activities › an activity › *I'm in* / *Take me out*** joins or leaves. The page also shows the pace, no-drop and places, the meeting point, the route, notes and who is in. Planners have `⋯` › *Edit activity* and *Cancel activity* (confirmed).
- An activity you joined appears on [Activities › Next](/docs/activities-and-recording/#next) on its day. What you record of it is your own; the club learns nothing from you starting it.
- **Club › Club activities › `⋯` › Calendar subscription** gives a private address your calendar app can follow. The address is shown once and is a secret: *Replace* ends the old one and *Stop* removes it.
- **Routes** is your own page in the menu, not the club's: riders choose to show a route to their club, and the club sees it with the rider's display name. See [Routes](/docs/routes/).

## Coaches and athletes

**Find it:** Plan › Athletes (for coaches; the Athletes card on the club page opens the same list).

A coach sees only what each rider shares, and only to read. The list shows the members who share with you; opening one shows chips for what is shared and a card for each part: activities, training, routes, wellbeing (scores and RPE, never notes). With activities shared and auto training on, a **Plan** card shows the goal and this week's sessions, planned beside done. **Athletes › an athlete › an activity** opens a shared activity; without a route grant it has no map.

Everything you open is recorded for the rider, who can read it. See [Privacy and sharing](/docs/privacy-and-sharing/).
