# BikeDetailPage

Bike: one bike, its parts and their wear, and its service. Route `/bikes/:id`, `features/bikes/bike_detail_screen.dart`, `service_section.dart`.

- Add part is the page's one action. Edit, build templates, Make default, Archive and Delete (danger) are in the `⋯` menu.
- Parts are grouped (drivetrain, wheels, brakes…) with their wear as a bar: `warning` when getting worn, `danger` when worn out, always with the words.
- Service reminders with Done, then the service log.

- **Kit check (Workshop, My Bike, Stitch web and app, dark and light):** the order is the kit's: back arrow, Add part as the one action, `⋯` (Edit, Save as build template, Apply a build template, Archive, Delete confirmed), header with the Default badge, Totals, one card per part group with the wear word, make and limit, install date and the wear bar, Service with the common-job shortcuts, Service log with its filter and entries, and the add part, edit bike, reminder and service-entry forms. The wear and service numbers are the server's, unchanged. The kit draws the wear bar under the part's lines at 110 px; the app keeps it in a column beside them, and the kit's 40 px row menu button is 48 dp. Nothing in the kit lacks data in the app.
