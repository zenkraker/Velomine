# 0003. "Activity" in the app, "ride" in the code and the API

Status: accepted.

## Why

"Ride" meant a recorded thing (the Rides list) and a planned thing (Club rides), and "route" sat beside both in one
menu. The owner chose one word for the app: **Activity** for what a rider recorded, and **Club activity** for what a
club plans, with **Logbook** and **Next** to keep past and future apart. The code, the database and the released API
keep `ride`: `/club/rides` and `Ride` cannot be renamed without breaking a released API version and renaming tables, and
the word is correct inside the code.

## Consequences

- Every user-facing string says "activity", in `app_en.arb` and `app_it.arb` (*attività*). Code names, endpoint paths,
  table names, test names and log messages keep "ride". A reviewer who sees `Ride` in code next to "Activity" on screen
  should not "fix" it.
- `GLOSSARY.md` lists both words, so the split is written down.
- A route is not a kind of activity: a route is a line with no time; an activity may have one. The Routes page is its
  own sidebar entry.
- New code and new strings follow the same split from the day this lands.
