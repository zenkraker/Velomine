---
title: Training and bikes
description: Auto training, and the Workshop for your bikes, parts, wear and service.
---

Fitness, power and totals are on [Progress](/docs/progress/).

## Auto training (experimental)

**Find it:** Plan › Training › *Auto*. The page has two ways to work, *Manual* and *Auto*. You start in Manual, which plans nothing for you. A server whose operator turned auto training off has Manual only.

With *Auto*, Velomine plans your week from your own activities. It first says that the feature is experimental, then asks two things (**Training › `⋯` › Change days** asks them again):

1. **How many hours a week** you can ride, from 1 to 30.
2. **Which days you ride**, and which one is for the long ride. It asks for your year of birth if it does not know it.

What the week builds towards comes from your [goals and events](/docs/goals-and-wellbeing/#goals): an event with *Prepare for this event* on shapes the sessions. The targets come from your numbers in *Plan › My Condition*, and the page says which ones it used.

### The Training page

**Find it:** Plan › Training.

- **Goals and events** come first: how each goal is going, and the days to your next event.
- **Your values** are what you aim for in a week, a month and a year. You set them with *Edit values*. In Auto, the week is set by the plan.
- **Today** (Auto) shows the session with its targets, a rest day, or the day the plan starts. *Make today easy* is on the card, and *Restore planned ride* undoes it. When today changed, one line says why.
- **This week's sessions** (Auto) lists each session with its state. An activity counts as the session it was and is scored against the plan.
- **Training › `⋯`** (Auto) holds *Change days* and *Switch to manual* (confirmed): your plan for this week and later goes, your past sessions stay.

### One session

**Find it:** Plan › Training › a session.

It shows the session's shape, a target distance and climbing to look for on any road, the effort target (estimated numbers are marked) and, once ridden, how it went. **A session › `⋯`** has *Make today easy* (today only; *Back to the plan* undoes it), *Move* (pick a day) and *Skip* (with a reason if you like, and for the rest of the week if you need it).

Two hard days a week are kept apart from a long ride on your day, a lighter week comes every few, and load grows only after a week you finished.

It is new and still changing: tell us what feels wrong, with *Profile › `⋯` › Send feedback*. If you have a heart condition or have not exercised for a long time, check with a doctor first. A server's operator can disable the feature entirely with `VELOMINE__TRAINING__AUTOENABLED`.

## Workshop: bikes and parts

**Find it:** Profile › Workshop.

Workshop lists your bikes. Each card shows the kind and model, whether it is the default or archived, a marker when a service is due, and its totals.

- **Workshop › *Add bike*** opens a form.
- **Workshop › a bike** shows its parts grouped by drivetrain, wheels, brakes and so on. Each part has a wear bar that turns to a warning when it is getting worn and to danger when it is worn out, always with words. **Workshop › a bike › *Add part*** adds one from the shared parts catalogue or by hand.
- **Workshop › a bike › `⋯`** holds *Edit*, *Save as build template*, *Apply a build template*, *Make default*, *Archive* or *Restore*, and *Delete* (confirmed, last).
- The **default bike** is the one new activities use. An activity's own bike is changed on the activity ([Activities and recording](/docs/activities-and-recording/#one-activity)); an archived bike still shows on the activities that used it.

### Service reminders and the log

**Find it:** Workshop › a bike, under the parts.

Add service reminders by distance, time or both, mark one **Done**, and keep a **service log** of what was done and when. A bike with something due shows a marker on its card in Workshop, and a notification arrives (see [Goals and wellbeing](/docs/goals-and-wellbeing/#notifications)).
