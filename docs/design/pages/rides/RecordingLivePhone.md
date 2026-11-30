# RecordingLivePhone

Recording, live: the same Record page while an activity is in progress. `features/recording/recording_screen.dart` (`_LiveCard`).

- The moving time is the largest thing on the screen; distance, speed, heart rate and GPS accuracy under it.
- Pause and Stop and save are full-width; stopping is the main action. A paused activity shows Resume instead of Pause.
- **Started from a plan** (Next): when the activity has a followed route, the card draws the route's line and the rider's position on the map (`AppMap`), with the route glowing as on every map and a dot for the rider. There is no turn-by-turn, no off-route alert and no distance-to-go; the map is a reference only. A plan without a route (a training session, a club activity without one, Just ride) shows the card with no map.
