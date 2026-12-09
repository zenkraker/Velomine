---
title: Training and bikes
description: Auto training, and the Workshop for your bikes, parts, wear and service.
---

Fitness, power and totals are on [Progress](/docs/progress/).

## Auto training (experimental)

**Find it:** Plan › My Condition › Training setup › *Auto training (experimental)* switch. **Plan › Training** is always there; with auto training off it says so and *Set up auto training* opens the same setup. Once it is on, the page shows your week.

Velomine plans your week from your own activities, after three questions (**Training › `⋯` › Change setup** asks them again, filled with your last answers):

1. **Your goal.** Ride more regularly, get fitter, get faster, get ready for an event on a date, or stay fit with less time. One is suggested, with its reason. *An event on a date* lets you pick from your events or add one.
2. **When you ride.** Your free days, hours per week (1 to 30), and a day for the long ride (*Velomine picks* by default).
3. **Your heart rate.** A maximum you type, or "I don't know": it is estimated from age and learned from activities.

### The Training page

**Find it:** Training.

- **Today** shows the session with its targets in watts, heart rate and feel, a rest day, or the day the plan starts. *Make today easy* and *Open session →* are on the card. When today changed, one line says why.
- **This week** lists one row per day with its state: planned, done with a score, easy instead, moved, skipped or missed.
- **Training › `⋯`** holds *Change setup*, and *Turn off auto training* (confirmed): your plan for this week and later goes, your past sessions stay.

### One session

**Find it:** Training › a day › *Open session*.

It says why this session, the blocks with their targets (estimated numbers are marked), and, once ridden, how it went. **Training › a session › `⋯`** has *Make today easy* (today only; *Back to the plan* undoes it), *Move* (pick a day) and *Skip* (with a reason).

Two hard days a week are kept apart from a long ride on your day, a lighter week comes every few, and load grows only after a week you finished. An activity ticks the session it was and scores it against the plan; **Activities › Logbook › an activity** may ask *Was this your Thursday strong and steady?* and *Yes* ticks it.

It is new and still changing: tell us what feels wrong, with *Account menu › Send feedback*. If you have a heart condition or have not exercised for a long time, check with a doctor first. A server's operator can disable the feature entirely with `VELOMINE__TRAINING__AUTOENABLED`.

## Workshop: bikes and parts

**Find it:** Workshop (the sidebar, or the row at the top of Profile; on a phone the pill has no Workshop item, so use Profile).

Workshop lists your bikes. Each card shows the kind and model, whether it is the default or archived, a marker when a service is due, and its totals.

- **Workshop › *Add bike*** opens a form.
- **Workshop › a bike** shows its parts grouped by drivetrain, wheels, brakes and so on. Each part has a wear bar that turns to a warning when it is getting worn and to danger when it is worn out, always with words. **Workshop › a bike › *Add part*** adds one from the shared parts catalogue or by hand.
- **Workshop › a bike › `⋯`** holds *Edit*, *Build templates*, *Make default*, *Archive* and *Delete* (confirmed, last).
- The **default bike** is the one new activities use. An activity's own bike is changed on the activity ([Activities and recording](/docs/activities-and-recording/#one-activity)); an archived bike still shows on the activities that used it.

### Service reminders and the log

**Find it:** Workshop › a bike, under the parts.

Add service reminders by distance, time or both, mark one **Done**, and keep a **service log** of what was done and when. A bike with something due shows a marker on its card in Workshop, and a notification arrives (see [Goals and wellbeing](/docs/goals-and-wellbeing/#notifications)).
