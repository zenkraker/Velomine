---
title: Clubs and coaches
description: Join or start a club, plan activities, and what a coach can see.
---

You can ride on your own and join a club whenever you want. You can leave any time, and your activities stay yours. A rider in no club sees a quiet line above their activities, *Ride at your own pace*, with *See clubs* and *Not now* (which puts it away for good).

## Joining

**Find it:** Club (when you are in none). The menu entry is just *Club* until you join; afterwards it carries your club's name.

The page is called *Join a club* and holds all three ways in. *Continue without a club* leaves it for Home. The header has *Browse* (the list in a sheet) and *Create*.

- **With a code.** Type the code in the form at the top and tap *Join*. The owner shares a join code or a link; open it and you are in.
- **Browse clubs.** Under the form, or Home › Activities › *See clubs*. The clubs within 200 km of your position or a saved location (tap *Within 200 km* to change the place), nearest first, up to 50. Search by name and filter by *Road*, *Gravel*, *Mountain* or *Track*. Each row shows the club's home base, its discipline, the riders, the club activities planned per week and the distance. Your position only sorts the list and is not kept. What the button says is the club's join policy: *Join* (open: you are in at once), *Request* (the owner decides; you can add a word, and the row then reads *Requested*) or *Join with a code* (no button: ask the owner for the code). A club that filled up, whose plan ended or that closed its door tells you so. You can have one open request. The club's row shows *Requested*; tap it and confirm to take the request back. Asking another club withdraws it. If a join fails, the box above the form says why (*This club is full.*, the plan has ended, or *You're already in a club.*); close it with the ✕.
- **Create a club.** **› *Create***: a name, a home base (optional, up to 100 characters), a main discipline (optional) and the join policy (*Open*, *Request* or *Code*; *Request* by default). You become its owner. The club is found by browsing once you set its location and turn on *Show this club to riders nearby* on its page. On a self-hosted server this is available when `VELOMINE__ACCOUNTS__CLUBCREATIONENABLED` is on.

The owner decides each request (**Club › Join requests**). A new member joins as a rider.

## Your club's page

**Find it:** Club. The page shows the club's name with your role and the member count, and under it a line with its home base, discipline and how to join (for example *Vancouver, BC · Road · Open to join*). For owners and coaches the member count opens the Members page. Then one card for each part, each linking to its full page: club activities, routes, athletes, and what you share. Owners and coaches also see the plan (for example *24 of 50* members), the join code, join requests, members and the location.

- **Club › `⋯`** holds *Edit club* for the owner (home base, discipline and how to join; *Cancel* or *Save*), then *Leave club* for a member, or *Regenerate join code* for the owner (the owner cannot leave). Leaving and the new code are confirmed.

## Roles

**Find it:** Club › *N members →* (owners and coaches). The *Club roster* lists each member with the role and the day they joined, and *N active*. For the owner, each row has a menu to make a rider a coach or a coach a rider, and *Copy invite link* (*Copy invite* on a phone) copies a link to join the club.

| Role | Can |
|------|-----|
| **Rider** | See the club's activities, join them, share what they choose. |
| **Coach** | Also plan club activities and read what athletes share with them. |
| **Owner** | Also manage the members, their roles and join requests, and moderate routes shared with the club. |

The owner gets no access to a rider's data beyond what the rider shares.

## Club activities and routes

**Find it:** Club › Club activities.

- The page is the club calendar: each activity has a date, meeting time and place, a pace, and may have a route. It shows whether you are in, it is full, or it is cancelled.
- **Club › Club activities › *Plan a club activity*** (*Plan* on a phone; owners and coaches) is a form with the details, pace, number of places and an optional route.
- **Club › Club activities › an activity › *I'm in* / *Take me out*** joins or leaves. The page also shows the pace, no-drop and places, the meeting point, the route, notes and who is in. Planners have `⋯` › *Edit activity* and *Cancel activity* (confirmed).
- An activity you joined appears on [Home](/docs/activities-and-recording/#home) on its day. What you record of it is your own; the club learns nothing from you starting it.
- **Club › Club activities › `⋯` › Calendar subscription** gives a private address your calendar app can follow. The address is shown once and is a secret: *Replace* ends the old one and *Stop* removes it.
- **Routes** is your own page in the menu, not the club's: riders choose to show a route to their club, and the club sees it with the rider's display name. See [Routes](/docs/routes/).

## Coaches and athletes

**Find it:** Club › Athletes (owners and coaches).

A coach sees only what each rider shares, and only to read. The list shows the members who share with you; opening one shows chips for what is shared and a card for each part: activities, training, routes, wellbeing (scores and RPE, never notes). With activities shared and auto training on, a **Plan** card shows the goal and this week's sessions, planned beside done. **Athletes › an athlete › an activity** opens a shared activity; without a route grant it has no map.

Everything you open is recorded for the rider, who can read it. See [Privacy and sharing](/docs/privacy-and-sharing/).
