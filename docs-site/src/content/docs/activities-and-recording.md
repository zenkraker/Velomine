---
title: Activities and recording
description: Next, the Logbook, one activity in detail, and recording with the Android app.
---

**Activities** is the first entry of the menu. It has two pages: **Next** for what you can ride, and the **Logbook** for what you have ridden.

## Next

**Find it:** Activities › Next.

Next is one list of cards, one for each thing you can start today, in this order:

1. **Today's training session**, only when auto training is on.
2. **Club activities you joined**, on their day, with the meeting time and place, the pace and the route's name.
3. **Routes you chose** with *Ride this* on a route's page.
4. **Just ride**, always last: a plain recording with no plan.

On the Android app each card has **Start**, which opens the recorder with that plan or route attached. On the web and on an iPhone there is no recorder, so a card with a route offers **Download route** (a GPX file) instead, and a card with no route has no action.

Starting from a route remembers it as the route you followed for that activity. Only your own Start sets it, it is never guessed by comparing lines, only you can see it, and it is cleared if you delete the route. A club never learns from it that you recorded its activity.

## The Logbook

**Find it:** Activities › Logbook.

The Logbook lists your activities, newest first. Each card shows the title, the date, the type, and the numbers that activity has. Filter by text, date or type; a rider in no club sees a short line about joining one, which can be put away.

Add activities with **Upload activity**, or drop files or a whole folder on the page (web only). **Import from Strava** and Zwift are in the `⋯` menu. See [Getting activities in](/docs/getting-rides-in/).

## One activity

**Find it:** Activities › Logbook › an activity.

An activity page leads with the map, then four headline numbers and every other number the activity has. Charts share one cursor; the zones card switches between heart rate and power. Laps, how it felt (RPE), the bike and who looked follow.

- **Activities › Logbook › an activity › `⋯`** holds *Edit title and description* (both optional; an empty title becomes a name made from the time and type, such as *Morning gravel activity*), *Edit activity details* (surface, e-bike, indoor, outdoor or virtual, commute; every one optional), *Download original file*, *Download as FIT* and *Delete* (last, confirmed).
- **Activities › Logbook › an activity › Bike card › *Change*** picks one of your active bikes, or none.
- **W′ balance:** once Velomine has fitted your critical power and W′ from the last 90 days (Progress › Power), an activity with power shows how much of W′, your reserve above critical power, is left through it. It never goes below empty: an activity that needed more says so, because your real W′ is then bigger than the estimate.
- An indoor activity whose speed stays at 0 (a trainer without a speed sensor) counts the seconds you pedalled as moving time, so its load is not lost.
- With auto training on, Velomine may ask whether an activity was a planned session; *Yes* ticks it, *No* is never asked again for that activity.

## Recording with the Android app

**Find it:** Activities › Next › *Start* on a card, or *Just ride* in the page header (phone only). While recording, a banner above the menu bar returns you to the recorder from any page.

The recorder is on the **Android app only**. Its page has one big **Start**, the activity type, auto-pause and a heart-rate strap.

- **Heart-rate strap** (*Pair* on the start card): pair any strap that speaks standard Bluetooth LE. There is no vendor app and no ANT+, and a missing strap never blocks an activity.
- **Screen off:** it keeps recording while the phone is locked. When Android may still stop the GPS with the screen off, the recorder asks you to set Velomine's battery use to *Unrestricted* and opens the settings.
- **Live card:** the moving time is the largest number, with distance, speed, heart rate and GPS accuracy under it, and full-width **Pause** and **Stop and save**. Started from a route, the card also draws the route and your position. It is a reference only: there is no turn-by-turn and no off-route alert.
- **Recording settings** (the recorder's `⋯` menu) has an *E-bike* switch: the next activity counts as assisted.
- **On this phone:** activities recorded here with their upload state. A failed upload can be retried, uploaded again or deleted from the phone.

Recording on an iPhone is not built yet; use the web app in the browser to upload files.
