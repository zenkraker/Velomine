# Velomine architecture

How Velomine is shaped: one application, one database, clubs and members, and how it is deployed. This document describes the system at a high level and records the decisions behind it. The code rules that implement it are in [`AGENTS.md`](../AGENTS.md), the product rules in [values](design/values.md), what works today on the [Features page](../site/features/index.html).

It describes only what is decided. Features that are not built yet are on the Features page, not here.

## 1. Goals and constraints

- **Simple to run.** Two images (the server and the web app) and one PostgreSQL database, for the cloud and for a self-hosted club alike. No microservices, brokers, caches or extra services; scale by running more instances behind a proxy.
- **Cycling first.** Every model, screen and metric is about bikes and rides today. Another sport is a product decision first (`docs/design/values.md`) and would get models and metrics of its own.
- **Private by default.** Nothing a member records is visible to anyone else until the member shares it, and every share can be revoked.
- **Members own their data.** Full export (original files and JSON) and complete deletion, whether or not they belong to a club.
- **Small clubs.** A club has up to about 1,000 members; a cloud deployment serves many such clubs.
- **Official before community.** .NET, ASP.NET Core, EF Core and official libraries first (the rule is in `docs/rules/server.md`).

## 2. System context

```mermaid
flowchart LR
  M[Flutter phone app] --> HOST[Deployment host]
  B[Browser] --> HOST
  U[Bike computer files] --> HOST
  HOST --> WEBIMG

  subgraph WEBIMG["Web image: nginx"]
    WEBAPP[Flutter web app]
  end

  SITE[Presentation site<br/>GitHub Pages] --> B

  WEBIMG -->|/api, /health, /openapi| APP

  subgraph APP[".NET 10 application, server image"]
    API[REST API /api/v1]
    BG[Background services]
  end

  APP --> PG[(PostgreSQL<br/>one database)]
  APP --> FS[(File volume)]
  APP -.optional.-> EXT[SMTP, OIDC provider,<br/>map tiles, parts catalogue,<br/>error tracking,<br/>Wahoo, Hammerhead, Garmin]
```

PostgreSQL is storage only. The file volume holds the original ride files. Everything outside the box is optional and configured by the operator; OpenStreetMap tiles are the default map.

## 3. Clubs, members and isolation

**Decision: one database and one schema for both deployments.** The cloud runs one shared database with many clubs; a self-hosted club runs the same schema with one club. There is no tenant catalog, no database per club and no host-based tenant resolution, so there is one migration path and one code path.

- **The member is the owner, the club is a group.** An account exists on its own and may join one club. Rides, bikes, goals, wellbeing and the profile belong to the member and stay theirs if they leave or the club is deleted.
- **Club tables carry `club_id`.** Clubs, memberships, join requests and sharing grants are scoped by club, and every query on them is limited to the caller's clubs.
- **Membership shows the roster and nothing else.** A coach sees a member's rides, training, routes or wellbeing only through an active grant the member gave for that data type. Club admins administer the club; they do not read members' data.
- **Discovery is local and opt-in.** Clubs on the same deployment can opt into nearby discovery. A discoverable club has a join policy: `request` (the rider asks and the owner approves, the default), `open` (the rider joins at once, within the club's plan) or `code` (listed, but only the join code gets a rider in). The join code works under every policy. Discovery works within one deployment.

Trade-offs accepted: isolation depends on query filters, with tests proving one club cannot see another's data, instead of separate databases, and restoring a single club from a shared backup means restoring to a scratch database and copying that club's rows.

## 4. Deployment

- **Two Docker images, one origin** (amd64, non-root). The **server image** holds the .NET API and the background services, and no front-end. The **web image** is the official nginx image with the Flutter web build: it serves it and forwards `/api`, `/health` and `/openapi` to the server, so the browser sees one address and the cookie and single sign-on need no cross-origin setup. Both images share one version and are released together. The presentation site is not an image at all: it is static HTML published to GitHub Pages.
- **Cloud:** one deployment in the EU/EEA, behind TLS. PostgreSQL runs in the same compose project for the unpaid alpha and moves to a managed database when there is a paid service. **Self-host:** the same two images with PostgreSQL as a third container or an existing server, and one volume for files. Both run the same features; only the operator differs.
- **Volumes:** ride files on `/data/files`, the Data Protection key ring on `/data/keys`. Every instance mounts the same key ring, because it signs the session cookies and download links and encrypts the tokens of connected services.
- **Background work runs on exactly one instance** (`VELOMINE__BACKGROUND__ENABLED`); migrations run on every instance under EF Core's migration lock.
- **Configuration** is environment variables, validated on start. Secrets come from the environment or a secret store, never the database.
- **Migrations** are backward-compatible for one release (expand, backfill, contract). A database rollback is a restore, not a downgrade.
- **Releases** use exact image versions, never `latest`, and can be rolled back to the previous version.
- **Backups:** the database (`pg_dump -Fc`, plus point-in-time recovery once the database is managed), the file volume and the Data Protection key ring, encrypted and off the server every six hours: Databasus for the database, restic for the files (`compose.prod.yml`). Deleted data leaves the backups within 90 days.
- **Supporter licence (self-host):** self-hosting is free. An optional supporter licence is paid once by a rider and once by a club, and never expires; the offline signed key names the holder, is validated with a public key and shows a badge the holder can hide. It unlocks no feature, has no seat count and never phones home; a server without one works exactly the same.
- **Hosted environments:** one VPS, set up by hand, runs the demo, the dev environment and production side by side. Each is its own compose project, `compose.yml` with one file of its own (`compose.demo.yml`, `compose.dev.yml`, `compose.prod.yml`), with its own database and volumes; demo and dev have memory limits, and production's data is on a disk of its own. What the server runs once is a compose project of its own, `compose.shared.yml`: Traefik in front of them all, the language model they use, the visit counter and Uptime Kuma. Traefik owns ports 80 and 443, gets and renews the Let's Encrypt certificates and forwards to each container over the external network `proxy`: `demo.velomine.eu` is the app and the API, `dev.velomine.eu` is the dev environment and `app.velomine.eu` is production. `velomine.eu` is not on this VPS: the presentation site is on GitHub Pages, and its links to the app, and its two forms, are absolute addresses of `demo.velomine.eu`. Every route comes from the labels on an environment's web container, which Traefik reads through the Docker socket (read-only mount, only containers with `traefik.enable=true`). The socket gives control of the host, so Traefik is the one container that mounts it, with a read-only file system and no published dashboard or API. The server and PostgreSQL are not published. Settings and secrets live in a git-ignored `.env` on the host.
- **Production is the same stack on the same VPS**, at `app.velomine.eu`, set up by hand from [production.md](production.md). It can move to a server of its own by restoring its backups there. The presentation site's links move from `demo.velomine.eu` to it when it opens. Uptime Kuma (`compose.shared.yml`) watches it from the same server, and Sentry's uptime monitor from outside. There is no staging: dev and the demo run a version first.
- **Releases:** CI builds and smoke-tests the server and web images per commit, together, and pushes them to GHCR with their build provenance. Every merge to `main` publishes the next patch version and a GitHub Release; a tag `vX.Y.Z` pushed by hand publishes that version, for a minor or major step. Every push to `dev` (where features and fixes land) publishes a prerelease for the dev environment, tagged `X.Y.Z-dev.N` for the version `main` releases next; the images themselves report `X.Y.Z` and their commit, so merging that build into `main` promotes the same images, tested and attested once, instead of rebuilding them. Deploying is manual: the operator sets that version for an environment on the host and runs `docker compose pull` and `up --wait`, which fails unless the pair answers `/health`; a rollback is the same with the previous version. GitHub holds no key to the hosts.
- No Kubernetes, no multi-cloud, no active-active.

## 5. Ride ingestion

Every ride arrives the same way, whether from the phone, the web upload or a file from a bike computer.

```mermaid
sequenceDiagram
  participant C as Client
  participant E as Upload endpoint
  participant Q as In-memory queue
  participant W as Ingestion service
  participant S as Database + files

  C->>E: POST /api/v1/rides/uploads (file, Idempotency-Key)
  E->>S: key already used? return that ride
  E->>S: save original file, ride row "processing"
  E->>Q: ride id
  E-->>C: 202 Accepted + ride id
  W->>Q: next ride id
  W->>S: hash, parse, apply privacy defaults and bike, dedupe
  W->>S: save ride, streams, metrics, laps, power bests, notify
  W->>S: status "ready" (or "failed" with a reason)
  C->>E: GET /api/v1/rides/{id} until ready
```

A file that is not FIT, GPX or TCX is refused with `400` and not stored. The original file is saved before `202` is returned, and on start the service re-queues every ride still processing, so a restart never loses a ride. Originals are kept forever, so rides can be read again when a parser improves.

## 6. Background work

Everything runs inside the application as hosted services; PostgreSQL holds data, not a job system.

- **Ingestion:** the queue above.
- **Timers:** email notifications (batched so a burst becomes one email), the parts catalogue sync, new rides from connected services, part contributions to the catalogue publisher, the sharing view log (three months). Each timer recomputes its work from the data, so a missed run is caught up next time.
- **Parts catalogue:** one list maintained by a publisher, mirrored every hour. Members never write to it. A part the list does not have waits in a table until the publisher answers, because losing it would mean asking the member to type it again. Only the part itself is sent: no member, bike, club or address.

Most numbers are computed when asked for (wear, totals, goals). Training load and power bests are stored per ride, because the dashboard and power curve sum them over long ranges.

## 7. Data ownership

```mermaid
erDiagram
  USER ||--o{ RIDE : records
  USER ||--o{ BIKE : owns
  BIKE ||--o{ COMPONENT : has
  BIKE ||--o{ RIDE : "ridden on"
  RIDE ||--o| STREAMS : has
  RIDE ||--o{ LAP : has
  RIDE ||--o{ POWER_BEST : has
  RIDE ||--o| RIDE_FEEL : "felt as"
  USER ||--o{ CHECK_IN : daily
  USER ||--o{ PRIVACY_ZONE : defines
  CLUB ||--o{ MEMBERSHIP : has
  USER ||--o| MEMBERSHIP : "one club"
  CLUB ||--o{ SHARE_GRANT : scopes
  USER ||--o{ SHARE_GRANT : gives
```

- **Export** covers everything a member owns, with every original ride file byte for byte.
- **Account deletion** removes the account and everything it owns, then each ride file no other ride uses. A club whose only member it was goes with it; the owner of a club with other members cannot be deleted until the server admin makes someone else the owner.
- **Club deletion** removes the club, its memberships and grants. Members keep their accounts and data.

## 8. Security model

- Access to member data is owner or an active grant for that data type and audience; checked on every endpoint that returns it.
- Everything a non-owner sees passes through one privacy function: privacy zones around saved places, start and end trimming, and no position data without a route grant. Those hide the route only: a coach with a grant sees every number and stream of what was shared.
- Wellbeing is health data: explicit, versioned consent; notes never leave the owner.
- On the hosted service (`VELOMINE__ACCOUNTS__CLOUD`, never the demo) a member accepts the terms after signing in, and activities and training numbers need a health data consent of their own (`Features/Accounts/LegalConsent.cs`). Withdrawing it deletes them and disconnects every connected service; `ConnectionSync` skips a rider without it.
- Every coach view of a member's data is logged, and the member can read the log.
- Sign-in is Identity's own cookie and bearer tokens with its defaults. A security change moves the account's security stamp, which ends every cookie and refresh token at its next check (`docs/rules/api.md`).
- Email verification: a confirmed address is required to sign in only on the cloud service (`VELOMINE__ACCOUNTS__CLOUD`) with SMTP configured, and there nobody waits for an admin. A self-hosted server never sends a verification email; with admin approval on, the admins are notified of each sign-up and the account waits for one of them.
- Operational logs never contain member data. Member telemetry from the app is opt-in; server telemetry is anonymised and used only to fix bugs and performance problems.

## 9. Clients

- **One Flutter codebase** for Android, iOS and the web app. The web app is served by the web image at the same address as the API, so cookie sessions and single sign-on need no cross-origin setup.
- **The presentation site** is plain HTML in `site/`, published to GitHub Pages, with no cookies and no JavaScript but the visit counter (GoatCounter on the VPS, `compose.shared.yml`, at `stats.velomine.eu`), because Flutter web cannot be crawled or previewed. The one exception is the documentation section at `/docs/`: its Markdown source is in `docs-site/` (Astro Starlight, English and Italian; the technical pages, *Self-hosting*, *Configuration*, *Email* and *Backups and upgrades*, in English only), built by the Pages workflow into `site/docs/` (not committed). It ships only Starlight's own scripts (search, menu, theme) and the same visit counter, with no cookies or third-party requests.
- **The phone records natively** (Kotlin today, Swift to follow) with the screen off, pairs a standard Bluetooth LE heart-rate strap without a vendor app, saves each ride as a FIT file first and uploads it through an idempotent queue.
- **Design system:** two themes for every screen, night (asphalt, Volt) and day (warm off-white, olive, iron oxide as the signal colour). The look is the Google Stitch project *Velomine Design System*, its values `docs/design/tokens.json`.

## 10. Decisions

| Decision | Why |
|----------|-----|
| One database for cloud and self-host, clubs scoped by `club_id` | One code and migration path; a self-hosted club is the same system with one club. |
| A club plan: member limit and paid-until, set by the operator and later by a payment webhook | Admission is one checked step with the club row locked; a full or ended plan stops new members without taking anything from existing ones, and no price lives in the server. |
| A route belongs to the member who added it, with an audience: only them, their club or everyone on this server | A route is a rider's before it is anyone's, so a rider with no club has routes. The audience is `only_me` by default; `club` also sets the club it is shared with, and `everyone` reaches every signed-in rider on the same server and nobody outside it. Withdrawing, leaving the club or the club going away ends the share and keeps the route with its owner. The visibility rule is part of every query on routes, never a filter on its result, and opening a shared route is not a view of anyone's data, so it is not logged. Only a rider shares a route; a club never does. |
| A planned ride is club data, with a nullable creator | A coach or the owner plans it and every member sees it; it stays on the club's calendar when the planner's account goes. |
| A calendar feed address is verified by hash, never stored or logged | The database keeps only the SHA-256, so a dump cannot be replayed into a member's calendar; the address is shown once and replacing it stops the old one. |
| A member's sign-ups are in the account export | Saying "I'm in" is the member's own statement, so `club-rides.json` carries it even though the ride belongs to the club. |
| Vertical slices in one project, with FastEndpoints | Each use case is one file; no layers to keep in sync. |
| One PostgreSQL schema per feature area | Keeps a large database readable without splitting it. |
| Background work in the application; PostgreSQL is storage only | No extra service to run or monitor. |
| Dart API client generated from the OpenAPI document | The app cannot drift from the server's contract. |
| Flutter for every logged-in screen, web included; plain HTML for the public site | One language and design system for phone and web. Revisit if the web app grows heavy data tables, accessibility audits become a requirement, or a web developer without Dart joins. |
| Original ride files kept forever; FIT as the phone's format | Any ride can be read again when a parser improves. |
| Streams as one row per ride with an array per signal | A long ride is one row fetch. Revisit if queries must filter single samples across rides. |
| Wear, goals and totals computed on read; load and power bests stored | Always correct for the current profile, except the sums the dashboard needs fast. |
| Recurring maintenance jobs reuse the part-wear calculation | One set of interval rules for parts and service jobs; the reminder stores only its interval and last-done date, and the rest comes from the rides. |
| A solo plan: a 30-day trial date on the account, shown as a badge; it gates nothing | No feature sits behind a payment; the trial is billing state that never takes anything away, mirroring the club plan. Payment itself comes later. |
| A confirmed email is required to sign in only on the cloud service, with SMTP configured | A self-hosted club must create and sign in to accounts with or without SMTP, and its admin is the one who vouches for a member, so a self-hosted server never sends a verification email and the admin is notified instead; the admin's one-time reset link remains the no-email recovery path. SSO accounts are already verified. |
| Optional, offline, signed supporter licence | Funds the project without a paywall: no phone-home, no seats, never a feature or a block on member data. |
| Member telemetry opt-in; operational logs separate and anonymous | Health and location data never leave through diagnostics. |
| Vendor-neutral server telemetry: OTLP with the standard `OTEL_*` variables, errors through an error-tracking DSN | An operator picks any backend by changing settings, not code; the DSN protocol is spoken by open-source GlitchTip and Bugsink too. The app follows later: Flutter has no official OpenTelemetry SDK yet, so it keeps its crash-reporting SDK behind its `TelemetryRuntime` interface. |
| Two images, server and web, behind one origin | A Flutter build never blocks or slows a server image, and the server is API-only. One origin keeps the cookie and single sign-on simple. Costs a third container for self-hosters. |
| Strava history comes from the member's own export, never Strava's API | The bulk export is the data the member downloads themselves, needs no token or outside service, and keeps a self-hosted instance independent. A ride records its source and that app's activity id, so a later export skips what is already here. |
| Quiet bulk import: a `Bulk-Import` header and a token-bucket upload limit | A dropped bike computer folder sends many files at once; the member gets one summary instead of a notification per file, while the sustained rate stays capped. |
| `sharing.view_log.ride_id`, set null when the ride goes | "Who looked" is kept per ride, and deleting a ride must not delete the member's record that someone looked. |
| The presentation site is plain HTML in `site/`, published to GitHub Pages, and no server of ours serves it | It is Velomine's own marketing material, of no use to a self-hoster, so it is not in the web image and no deployment has to carry it; it stays plain HTML because Flutter web draws on a canvas, which is poor for search, link previews, first load and accessibility. The documentation section is the exception: Starlight builds it from Markdown into static HTML, so only the build needs Node. |
| Rider mode: a per-account display setting in `accounts.users.rider_mode`, like language and units | No screen reads or sets it any more: every rider sees the whole app. The server never filters by it, and no coach, club or share view reads it. The demo remake still restores `training`. |
| nginx inside the web image; Traefik in front of a public server, from a compose overlay | nginx serves the static files and forwards the API, the same for a self-hoster and on the demo. Traefik handles certificates and the public routes from the server's shared file (`compose.shared.yml`), so the root compose stays free of hosting extras and a self-hoster brings their own HTTPS. It finds each environment by its container labels through the Docker socket (the only container that mounts it, read-only). |
| Compose overlays and pipelines in this repository; the host set up by hand, secrets outside Git | Every environment runs the same root `compose.yml` a self-hoster does, plus one file of its own, so the stack is tested on every deploy. A provisioning tool cost more to maintain than one hand-managed VPS. GitHub holds no host secret. |
| Build once in CI; deploy by hand with `docker compose` | Every environment runs a version CI built and tested, never a rebuild. With no customers yet, a manual pull and `up --wait` is the simplest deploy with no deploy key, timer or script to maintain; automate it when deploys become frequent. |
| Demo, dev and production share one VPS, with PostgreSQL in production's compose project until there is a paid service | Real data next to a public demo is a risk accepted for the alpha ([production.md](production.md)). For an unpaid alpha, a managed or highly available database costs more than it protects: tested backups every six hours do the job, and a dump moves to a managed database later. |
