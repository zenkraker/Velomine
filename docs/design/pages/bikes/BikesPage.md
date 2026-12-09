# BikesPage

Workshop: every bike and what it needs, with its parts, service log and reminders. Route `/bikes`, the Workshop destination (also opened from Profile → My bikes), `features/bikes/bikes_screen.dart`.

- Add bike is the page's one action (a form sheet). Each bike card shows its kind, model, default or archived state, a service marker when a job is due, and its totals.

- **Kit check (Workshop, Stitch web and app, dark and light):** the page already follows the kit: caption "Profile", title Workshop, one Add bike action in the header, one card per bike with its kind and make, the Default badge and Distance, Activities and Moving time. The add-a-bike form (kind, brand, model, year, frame size, spec, wheel circumference with the typical sizes, weight, distance before Velomine, purchase date) is the existing sheet. The kit's 40 px controls are 48 dp here. Light differs from dark only in tokens (the modal backdrop and the menu shadow).
