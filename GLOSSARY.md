# Velomine

A cycling analysis app for riders and their clubs. This glossary fixes the words for activities, routes and what others can see.

## Language

**Activity**:
What a rider recorded: a **Route** with data attached (time, speed, power, heart rate, altitude). Its route is optional, because indoor, virtual and GPS-less activities have none. The code, the API and the database call it a ride.
_Avoid_: Ride (in the app's text), workout

**Logbook**:
The rider's recorded **Activities**, newest first.
_Avoid_: History, rides list

**Next**:
What is planned for a rider and can be started from the phone: today's training session, a **Club activity** they joined, or a **Route** they chose to ride.
_Avoid_: Upcoming, plan

**Club activity**:
An **Activity** that a club's coach or owner plans for members to ride together, with a date, a meeting place, a pace and optionally a **Route**. Each member's recorded **Activity** of it is their own, and a club learns nothing of it from the member having started it.
_Avoid_: Club ride, outing, event

**Followed route**:
The **Route** a rider declared they were riding by starting an **Activity** from it. Only the rider sets it; it is never worked out by comparing lines.
_Avoid_: Matched route

**Route**:
A line on the map, with its distance and climbing, and nothing about when or how fast anyone rode it. An **Activity** may have one; a route can also exist with no activity at all. In Italian the app says *percorso*.
_Avoid_: Track, trace, path

**Route profile**:
What is measured about a **Route** once, when it is saved: how much of it lies at each gradient, its steepest and longest sustained climbs, whether it is a loop, and its estimated moving time at one fixed reference effort. It is the same for every rider and carries no real rider's time. Search compares routes by it.
_Avoid_: Route tags, route features

**Intent**:
A named wish in the route search (easy, hard, steep climbs, flat, rolling, short, long, loop, road, gravel), tied to a target in the **Route profile**. A sentence can carry several intents; conflicting ones are put to the rider to choose.
_Avoid_: Tag, mood, filter

**My routes**:
The routes a rider owns, whether or not they were made from an **Activity**. A route made from an activity is a privacy-trimmed copy.
_Avoid_: Route library (for the personal list)

**Shared route**:
A **Route** its owner has chosen to show to others: only their club, or everyone on the same Velomine. Whoever sees it sees its owner's display name. Only a rider shares a route; a club never does. The route stays with its owner when the share ends.
_Avoid_: Club routes, club library, route library

**Workshop**:
The rider's bikes, their parts, service log and maintenance reminders.
_Avoid_: Bikes (as the section's name)
