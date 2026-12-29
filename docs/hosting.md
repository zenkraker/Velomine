# Running velomine.eu

One Scaleway VPS runs the public demo (`demo.velomine.eu`), a dev environment for trying the newest version with real use (`dev.velomine.eu`) and production (`app.velomine.eu`). The presentation site is not on the VPS: GitHub Pages serves it at `velomine.eu`. To run a server of your own, read [Self-hosting](https://velomine.eu/docs/self-hosting/) instead.

Four compose projects, set up by hand, and GitHub has no access to the host:

| Directory | Project | Runs |
|-----------|---------|------|
| `/opt/velomine` | `velomine-shared` | `compose.shared.yml`: what the server runs once. Traefik on ports 80 and 443, the language model of the route search, the presentation site's visit counter, and Uptime Kuma |
| `/opt/velomine` | `velomine` | `compose.yml` and `compose.demo.yml`: the demo |
| `/opt/velomine-dev` | `velomine-dev` | `compose.yml` and `compose.dev.yml`: the dev environment, a clone of its own |
| `/opt/velomine-prod` | `velomine-prod` | `compose.yml` and `compose.prod.yml`: production, a clone of its own, with its backups |

Each environment has its own database and volumes and is released on its own. They reach Traefik and the language model over the external Docker networks `proxy` and `embedder`: taking one environment down leaves the others up, and `down` on the shared file takes all three offline. Every setting is explained in `.env.example`.

What keeps the three apart on one machine:

- **Memory and processor:** each demo and dev container has a memory limit (about 1.4 GB for each environment), and production goes first when the processor is busy.
- **Disk:** production's database, ride files and keys are on a disk of their own, so a full system disk cannot stop them from being written.
- **What they still share:** the kernel, Docker and Traefik. Updating or restarting the server is downtime for all three, and whoever breaks out of a demo container reaches production's data. That is accepted for the alpha; moving production to a server of its own is the steps in *When the server is lost*.

No provider backs up production's database. **Do not let a club in before the restore test below has passed.**

## Where the versions come from

Every merge to `main` that passes CI and the smoke test becomes the next patch version: a tag `vX.Y.Z`, a GitHub Release with notes, and the images `ghcr.io/zenkraker/velomine-{server,web}:X.Y.Z`. The site is not a version of its own: GitHub Pages publishes it from `main` when `site/` changes. For a minor or major step, push a tag by hand (`git tag v0.3.0 && git push origin v0.3.0`); later merges count on from it. The repository's *Releases* page lists every version.

Work lands on the `dev` branch (features and fixes, by pull request); `main` is production. Every push to `dev` that passes CI and the smoke test is published as a prerelease, and the dev environment runs it. Its version is the one `main` will release next plus the run number, for example `0.1.31-dev.57` (images `ghcr.io/zenkraker/velomine-{server,web}:0.1.31-dev.57`, no `:0.1` tag), so it can never be mistaken for a production version and never takes a number `main` would use. The server reports the version it will have in production plus its commit (`0.1.31+abc1234`): merging that build into `main` publishes these same images as `0.1.31`. GitHub keeps *Latest release* and the README links on the production versions.

Releasing to production is merging `dev` into `main` with a merge commit, never a fast-forward: a commit that already carries a version tag is not released again, so `main` needs a commit of its own. Merge `main` back into `dev` afterwards, so dev's next version counts from the new release. Dev is deployed by hand like the demo: set the new version in `/opt/velomine-dev/.env`. Never point the demo at a `-dev` version.

## Deploy a version

Use this both for updates and for rollbacks. The dev environment is the same, run from `/opt/velomine-dev` with its own `.env`; deploy a new version there first and give it to the demo once it behaves. Production comes last, from `/opt/velomine-prod`: start a backup in Databasus first.

```sh
cd /opt/velomine
sudo git fetch --tags && sudo git checkout vX.Y.Z     # compose files and routes from the same release
sudo nano .env                                        # VELOMINE_VERSION=X.Y.Z
sudo docker compose pull && sudo docker compose up -d --wait
```

`--wait` fails unless the web container is healthy, and its health check goes through nginx to the server. Migrations only add things for one release, so going back one version is safe.

## The shared containers

`compose.shared.yml` is a project of its own, so stopping an environment never stops another. Its one setting is `VELOMINE_ACME_EMAIL` in `/opt/velomine/.env`. Once, before the first start:

```sh
for n in proxy embedder monitoring; do sudo docker network create $n; done
```

To start it, or to update it after checking out a new version (it recreates only what changed):

```sh
cd /opt/velomine
sudo docker compose -f compose.shared.yml pull && sudo docker compose -f compose.shared.yml up -d --wait
```

It starts before the environments. `demo.velomine.eu`, `dev.velomine.eu`, `app.velomine.eu` and `stats.velomine.eu` have DNS pointing at the VPS, and Traefik finds every route by the labels in the compose files, through the Docker socket. The certificates live in the `traefik_letsencrypt` volume.

## Check it

- `https://velomine.eu` shows the site (GitHub Pages, independent of the VPS). Its *Sign in* opens `https://demo.velomine.eu/sign-in`, and its two forms (feedback, early access) answer on a page of the site.
- `https://demo.velomine.eu` opens the app, and `https://dev.velomine.eu` opens the dev environment.
- `curl -s https://demo.velomine.eu/api/v1/server` (or the dev or production name) reports the version.
- `sudo docker compose ps` in each directory should show every container as `healthy` or `running`.
- `https://app.velomine.eu/health` answers `Healthy` when production's web app, server and database all work.

## When something is wrong

```sh
sudo docker compose logs --tail 50 server     # or web, postgres; run in the environment's directory
sudo docker compose -f compose.shared.yml logs --tail 50 traefik    # in /opt/velomine
```

| Symptom | Cause |
|---------|-------|
| The web container is unhealthy, or pages answer 502 | The server is not running; its log says why. |
| Traefik answers `404 page not found` for an environment's name | Traefik leaves out a container that is not healthy, or one without its labels: check `docker compose ps` in that environment, and `COMPOSE_FILE` in its `.env`. |
| `Could not create the admin: Passwords must ...` | `VELOMINE__ADMIN__PASSWORD` needs 10 or more characters with an upper-case letter, a lower-case letter and a digit. |
| `Bind for 0.0.0.0:80 failed: port is already allocated` | Something else holds 80 or 443: `sudo ss -ltnp '( sport = :80 )'` and `sudo docker ps`. |
| No certificate, or the browser warns | the Traefik log above. Every name's DNS must point at the VPS, and ports 80 and 443 must be open in the security group. |
| `manifest unknown` / `not found` on pull | That version was never published. Check the Releases page and the Release workflow's run. |

## The presentation site

The site is plain HTML in `site/`, published to GitHub Pages by `.github/workflows/pages.yml` on every push to `main` that touches it: `site/CNAME` holds `velomine.eu`, and `.nojekyll` keeps GitHub from processing the files. Nothing is built and no image is pushed. In the repository's *Settings → Pages*, the source is *GitHub Actions* and the custom domain is `velomine.eu` with *Enforce HTTPS*.

DNS for `velomine.eu` (Scaleway Domains and DNS) points at GitHub: the apex has four `A` records, `185.199.108.153`, `185.199.109.153`, `185.199.110.153` and `185.199.111.153`, and no other `A` record; `www` is a `CNAME` to `zenkraker.github.io.`, which GitHub redirects to the apex. The apex's `MX` and `TXT` records (Proton mail, SPF for Proton and Scaleway Transactional Email) stay as they are, and `demo` and `dev` keep their own `A` records to the VPS. The domain is verified in the GitHub account's *Settings → Pages* (a `TXT` record GitHub names), so no other account can claim it. The site's links to the app are absolute, `https://demo.velomine.eu/…`, and its two forms post there, so they work before and during a deploy of the demo.

A new page is a directory with an `index.html`, like the others: add its canonical and Open Graph tags, the visit counter's script tag, and its entry in `site/sitemap.xml` unless it is `noindex`.

## The visit counter

Every page of the site, `/docs/` included, loads a small script from `stats.velomine.eu`: GoatCounter, on the VPS (`compose.shared.yml`). Until it runs, the site works the same and nothing is counted. Set it up once:

1. In Scaleway Domains and DNS, add an `A` record `stats` with the same address as `demo`, and no `AAAA` record.
2. Create the site and your login, with your own email address, **before** the first `up` of `compose.shared.yml`: an empty GoatCounter lets the first person who opens it create the login. It asks for a password.

   ```sh
   cd /opt/velomine
   sudo docker compose -f compose.shared.yml run --rm goatcounter \
     db create site -createdb -vhost=stats.velomine.eu -user.email=you@example.org
   ```
3. `sudo docker compose -f compose.shared.yml up -d --wait`, then sign in at `https://stats.velomine.eu`.
4. Open `https://velomine.eu/#toggle-goatcounter` once in each browser you use, so your own visits are not counted.

Leave *Individual pageviews* off in *Settings → Data collection*: the privacy page says only totals are stored.

The dashboard shows visits per page, where they came from, browser, system, screen size and country. Bots that say so are left out. A visit is one person on one page, so someone who opens three pages adds three to the total: read a single page's number, such as `/`, for how many people came to it. Visits to `/early-access/sent/` are early-access sign-ups. Give an ad a link such as `https://velomine.eu/?utm_source=reddit-ad&utm_campaign=january` to see its visits apart from the rest of Reddit.

A stop or restart loses the last ten seconds of visits and counts a visitor who is on the site at that moment twice: the container is killed, not stopped, because GoatCounter writes the addresses it holds in memory to its database when it stops normally.

## The demo's `.env`

It lives in `/opt/velomine/.env`, with `chmod 600`, and is never committed. It holds:

- `COMPOSE_FILE=compose.yml:compose.demo.yml`, `VELOMINE_VERSION` and `VELOMINE_ACME_EMAIL` (for `compose.shared.yml`)
- `VELOMINE__FEEDBACK__ADDRESS`, where the site's two forms are emailed, and the SMTP settings (`.env.example`)
- `VELOMINE__PUBLICURL=https://demo.velomine.eu`
- `VELOMINE__DEMO__ENABLED=true` and `VELOMINE__ACCOUNTS__SIGNUPENABLED=false`
- `POSTGRES_PASSWORD`, `VELOMINE__ADMIN__EMAIL` and `VELOMINE__ADMIN__PASSWORD`
- telemetry: `VELOMINE__TELEMETRY__ENABLED=true` and `VELOMINE__TELEMETRY__ENVIRONMENT=demo`
- error reports: `VELOMINE__TELEMETRY__ERRORS__DSN` (the project's *Client Keys (DSN)* page)
- traces and logs: `OTEL_EXPORTER_OTLP_ENDPOINT`, `OTEL_EXPORTER_OTLP_HEADERS` and `OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf` (the same page's *OpenTelemetry (OTLP)* tab)

After changing `.env`, run `sudo docker compose up -d --wait`; this recreates only the containers whose settings changed.

## Demo mode

`VELOMINE__DEMO__ENABLED=true` makes the server the demo. The code is in `src/Velomine.Server/Features/Demo/`: `demo-seed.sql` writes the example data except the rides, and `DemoRides.cs` brings the rides. In demo mode the server:

- keeps five accounts, all with the public password the presentation site prints: `demo-admin@velomine.eu` (the club owner), `demo-coach@velomine.eu`, `demo-rider@velomine.eu`, `demo-heart-rate@velomine.eu` (a heart-rate strap and no power meter, so the load comes from heart rate) and `demo-no-sensors@velomine.eu` (no power meter and no strap, so the watts are estimated and the load is how the ride felt). They share the club *Velo Club Demo*, and each has about three months of rides, with the original files, so export works.
- uses real rides: each member has 12 rides from three months of one anonymous athlete from [GoldenCheetah OpenData](https://osf.io/6hfpz/) (CC0 1.0), kept as `Rides/*.csv.gz` with their sources in `Rides/README.md`. The rides move to the last three months, keep their weekdays (the demo rider's last ride is always yesterday's), and lose the sensors a member does not have. OpenData has no positions, so the route is a drawn loop from home that measures the distance ridden. Each ride is stored as a TCX file and read like an upload, so every number on it comes from the product's own formulas; `DemoTests` checks that, and that the rides never overlap. A ride the athlete recorded without power is on the gravel bike, which has no power meter. The rides teach the members' maximum and threshold heart rate as uploads do, and every ride is read with the numbers they end on.
- puts all its example data around Girona, Spain, as generated loops that follow no real track: the routes of the rides, the privacy zones, and a club library of four routes (*Sunday road loop*, *Gravel hills*, *Climb repeats*, *Coffee ride*), shared with the club and measured for the search, with two upcoming club rides on them. New example data stays in that area.
- every night at 03:00 UTC deletes every club and every account except the server admins, then makes the accounts, the club, their rides and the demo rider's planned week again. Whatever a visitor changed is undone.
- catches up after downtime: when the server starts, or within a minute of being up, it makes the demo again if the last 03:00 UTC has passed since the demo was made.
- gives `demo-rider@velomine.eu` auto training on: a goal with the reason the rules give it and a week in progress, where the rides recorded on those days have ticked their sessions and one day was skipped. The setup is seven hours on six days whatever day it is; only the rest day moves, to leave a free day to move a session to. A visitor may change the setup, move a session, skip one day and make today easy; the night's reset puts the seeded week back. The scores are never written by the seed: a session carries a recipe and a day's minutes, so its score is the training code's, from the ride that was it.
- gives every member goals for the week and the month, and none for the year: the rides are three months old at most, so a year's goal would start from nothing every 1 January.
- answers 403 (`code: demo_locked`) to the actions a visitor could use to lock out the others: registration, changing or resetting the password, deleting the account, two-factor sign-in, signing other sessions out, leaving the club, changing the join code and changing club roles, turning auto training off, and connecting or disconnecting a service. The list is `DemoLock.Refused`.
- answers the same 403 to skipping the **rest** of the training week (`restOfWeek` on the skip endpoint), which no route can carry: one visitor would leave the demo with no session at all until 03:00 UTC. A single day's skip, a move and making a day easy stay allowed, because they are the things worth trying. Off and the rest of the week are the two ways to empty the week, and both are refused for the same reason.
- sends no email except the feedback and early-access forms: SMTP may be set for it, but notification emails, the test email and verification emails are switched off, and email verification is never required to sign in.

## Set up the dev environment

1. Add the DNS record for `dev.velomine.eu`.
2. `sudo git clone <repository> /opt/velomine-dev`, check out the `v…-dev.N` tag to run, and write `/opt/velomine-dev/.env` (`chmod 600`) with:
   - `COMPOSE_FILE=compose.yml:compose.dev.yml` and `VELOMINE_VERSION`
   - `VELOMINE__PUBLICURL=https://dev.velomine.eu`
   - `VELOMINE__ACCOUNTS__CLOUD=true`, because dev stands in for the cloud service: a new member verifies their own email (SMTP needed) and no admin approves them. Every member is also asked for the terms and the health data consent once, and activities are refused without the second. Without it dev behaves like a self-hosted server and the sign-up page says an administrator must approve the account.
   - `POSTGRES_PASSWORD`, `VELOMINE__ADMIN__EMAIL` and `VELOMINE__ADMIN__PASSWORD`, different from the demo's
   - no `VELOMINE__DEMO__ENABLED`: the demo remakes its data every night, dev keeps yours
   - `VELOMINE__TELEMETRY__ENABLED=true` and `VELOMINE__TELEMETRY__ENVIRONMENT=dev`, with the same error DSN as the demo if you like
3. `sudo docker compose pull && sudo docker compose up -d --wait`, then open `https://dev.velomine.eu`.

Dev holds data you care about: back it up (*Copy the demo or dev by hand*), and read the release notes before you move it to a version with a migration.

## Copy the demo or dev by hand

Back up the database and both volumes together, in each environment's directory (the demo needs it less than dev: its data is remade every night). Without the keys, every member is signed out and old links stop working.

```sh
cd /opt/velomine
sudo docker compose exec -T postgres pg_dump -Fc -U velomine velomine > velomine-$(date +%F).dump
for v in files keys; do
  sudo docker run --rm -v velomine_velomine-$v:/v -v "$PWD":/b alpine tar czf /b/$v-$(date +%F).tgz -C /v .
done
```

The visit counter is one volume, `stats_goatcounter`; back it up the same way with the container stopped.

In `/opt/velomine-dev` the volumes are named `velomine-dev_velomine-files` and `velomine-dev_velomine-keys`. Copy the files off the VPS. A Scaleway volume snapshot is a cheap second copy.

## Moving to one compose file per environment

Traefik, the language model and the visit counter used to be compose projects of their own, and the files had other names. Once, on the host. The sites are unreachable for about a minute; the databases, the certificates and the visit counter's login and counts stay.

```sh
cd /opt/velomine                                       # stop the old projects while their files are still there
for p in traefik embedder stats; do
  [ -f deploy/$p/compose.yaml ] && sudo docker compose -f deploy/$p/compose.yaml down
done
sudo git fetch --tags && sudo git checkout vX.Y.Z      # a version with compose.shared.yml
sudo nano .env                                         # COMPOSE_FILE=compose.yml:compose.demo.yml, and VELOMINE_ACME_EMAIL from deploy/traefik/.env; drop VELOMINE_ENV and VELOMINE_HOST; the new VELOMINE_VERSION
# If the visit counter was never set up, create its login now ("The visit counter", step 2), before it starts below
sudo docker network create monitoring                  # proxy and embedder are already there
sudo docker compose -f compose.shared.yml pull && sudo docker compose -f compose.shared.yml up -d --wait
sudo docker compose pull && sudo docker compose up -d --wait

cd /opt/velomine-dev
sudo git fetch --tags && sudo git checkout vX.Y.Z      # the same or a newer version
sudo nano .env                                         # COMPOSE_FILE=compose.yml:compose.dev.yml; drop VELOMINE_ENV and VELOMINE_HOST; the new VELOMINE_VERSION
sudo docker compose pull && sudo docker compose up -d --wait
```

Never add `-v` to `down`: it deletes the certificates and the visit counts. Docker warns that the two volumes were created for another project; that is expected. The language model is downloaded once more (about 400 MB); `sudo docker volume rm embedder_embedder-models` removes the old copy.

## What production needs

Scaleway's prices before VAT from 1 January 2027 ([announcement](https://www.scaleway.com/en/blog/navigating-the-hardware-supercycle-and-impact-on-scaleway-pricing/)), read on 2026-12-23 and counted as 730 hours a month. The console shows the final price.

| What | Size | About, a month |
|------|------|----------------|
| Instance for demo, dev and production | `DEV1-L`, 4 vCPU, 8 GB | €34.87 |
| Its system disk | 40 GB block storage, 5K | €4.20 |
| Production's data disk | 20 GB block storage, 5K | €2.10 |
| Its public IPv4 address | one flexible IP | €2.90 |
| Backup bucket in Amsterdam (`nl-ams`) | Object Storage, Standard Multi-AZ, under 50 GB | under €1 |
| **Total** | | **about €45** |

This replaces what the current VPS costs, it does not come on top. The address's price is the listed €0.004 an hour; the announcement does not mention it. The images are amd64 only, so an ARM type (`BASIC2-A…`) does not work. Every limit in the compose files together is about 5 GB, which leaves about 3 GB for production, Traefik and the system; measured idle, everything but the language model used 1.1 GB. The type has shared processors and no fixed service level, which is enough for an unpaid alpha. Sentry (Developer plan) and Uptime Kuma cost nothing; maps are below.

**Resize the current VPS**, do not start a new one: the address, DNS, certificates and data stay, and it is [about five minutes offline](https://www.scaleway.com/en/docs/instances/how-to/resize-instances/). Take a snapshot of its disk first, then *Change offer* on the Instance's page. It needs block storage: if the page shows local storage, create a new Instance and move the demo and dev to it with their backups.

## Set up production

1. Resize the VPS as above, and move it to the shared file if it still has the old layout (*Moving to one compose file per environment*).
2. Point an `A` record for `app.velomine.eu` at it.
3. Create the 20 GB block volume, attach it, and mount it for good. `lsblk` shows its name; `mkfs` erases the disk, so check it twice.

   ```sh
   lsblk                                                  # the new, empty 20 GB disk, for example sdb
   sudo mkfs.ext4 /dev/sdb
   sudo mkdir -p /srv/velomine-prod
   echo "UUID=$(sudo blkid -s UUID -o value /dev/sdb) /srv/velomine-prod ext4 defaults,nofail,x-systemd.before=docker.service 0 2" | sudo tee -a /etc/fstab
   sudo mount /srv/velomine-prod
   sudo mkdir /srv/velomine-prod/postgres /srv/velomine-prod/files /srv/velomine-prod/keys
   ```

   Without the disk production refuses to start, instead of starting empty.
4. Fetch a released version (never a `-dev` one) that has this page:

   ```sh
   sudo git clone https://github.com/zenkraker/Velomine.git /opt/velomine-prod
   cd /opt/velomine-prod && sudo git checkout vX.Y.Z
   ```

5. Write `/opt/velomine-prod/.env` and `chmod 600` it. Every password is new, not the demo's, and has a copy in your password manager.

   ```sh
   COMPOSE_FILE=compose.yml:compose.prod.yml
   VELOMINE_VERSION=X.Y.Z
   VELOMINE__PUBLICURL=https://app.velomine.eu
   # openssl rand -hex 24; the database keeps its first password
   POSTGRES_PASSWORD=
   VELOMINE__ADMIN__EMAIL=
   VELOMINE__ADMIN__PASSWORD=
   # Members confirm their own email address, so the VELOMINE__SMTP__* lines are needed: copy them from the demo's .env
   VELOMINE__ACCOUNTS__CLOUD=true
   # Until you are ready for members
   VELOMINE__ACCOUNTS__SIGNUPENABLED=false
   # Error reports: a Sentry project of its own in the EU region, its Client Keys (DSN) page
   VELOMINE__TELEMETRY__ENABLED=true
   VELOMINE__TELEMETRY__ENVIRONMENT=prod
   VELOMINE__TELEMETRY__ERRORS__DSN=
   ```

   Never set `VELOMINE__DEMO__ENABLED` here: it deletes every member each night.
6. `sudo docker compose pull && sudo docker compose up -d --wait`

## Production's backups

Every six hours, encrypted before they leave the server, into one bucket. A lost server costs at most about six hours of data.

| What | With | Kept |
|------|------|------|
| The database | Databasus, on its own schedule | one month |
| The ride files and the keys | restic, the `files-backup` container, started by cron half an hour later | 2 days of all, 14 days of daily and 80 days of weekly copies |

Databasus backs up databases. It can also copy folders, but only over SFTP, all of them every time and without a restore, so the ride files stay with restic, which uploads only what changed. Both stay under the 90 days after which the privacy policy promises deleted data is gone.

**The bucket.** In a Scaleway project of its own, create `velomine-prod-backup` in `nl-ams`: private, versioning off (old versions would outlive the 90 days). Create an IAM application that may read, write and delete Object Storage objects and read buckets in that project only, and an API key for it with that project as its preferred project.

**The database.**

1. Create the role Databasus reads with. Do not use the read-only user it offers to create: its backups fail as soon as a release adds a database schema.

   ```sh
   cd /opt/velomine-prod
   sudo docker compose exec postgres psql -U velomine -d velomine -c 'CREATE ROLE databasus LOGIN' -c 'GRANT pg_read_all_data TO databasus' -c '\password databasus'
   ```

2. On your computer, run `ssh -L 4005:127.0.0.1:4005 <the VPS>`, open `http://localhost:4005` and create the login. **Download the master key when it asks and save it in your password manager.** Without it no database backup can be opened.
3. Add a storage: S3, the bucket, region `nl-ams`, endpoint `https://s3.nl-ams.scw.cloud`, prefix `database`, and the API key.
4. Add a notifier: Webhook, `GET`, the address of Uptime Kuma's *database backup* monitor (below), which it reaches inside the server, for successful backups only.
5. Add the database: PostgreSQL, logical, host `postgres`, port 5432, database `velomine`, user `databasus`, SSL off (it never leaves the server). Schedule: cron `15 */6 * * *`. Keep for one month. Encryption **on** (it is off by default). Choose the storage and the notifier, and start a backup.

**The ride files and the keys.** Write `/opt/velomine-prod/.env.backup` and `chmod 600` it:

```sh
RESTIC_REPOSITORY=s3:https://s3.nl-ams.scw.cloud/velomine-prod-backup/files
AWS_DEFAULT_REGION=nl-ams
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
# openssl rand -hex 32; save it in your password manager too, or these backups cannot be opened
RESTIC_PASSWORD=
# Uptime Kuma's "files backup" monitor
FILES_PING_URL=
```

```sh
sudo docker compose run --rm files-backup 'restic init'     # once
sudo docker compose run --rm files-backup                   # a backup, now
```

**Cron.** Write `/etc/cron.d/velomine` (`chmod 600`), with the *disk* monitor's address in the second line. The third deletes images of old versions, which are what fills the system disk.

```
45 */6 * * * root cd /opt/velomine-prod && docker compose run --rm -T files-backup 2>&1 | logger -t velomine-backup
*/5 * * * * root mountpoint -q /srv/velomine-prod && [ "$(df --output=pcent / /srv/velomine-prod | tr -dc '0-9\n' | sort -n | tail -1)" -lt 80 ] && curl -fsS -o /dev/null "http://127.0.0.1:3001/api/push/…"
15 4 * * 0 root docker image prune -af --filter until=336h 2>&1 | logger -t velomine-images
```

One limit to know: whoever controls the server also holds the key to the bucket and could delete the backups.

## Restore test

Before the first club joins, then once a month and after a PostgreSQL or Databasus update.

1. The database: start an empty PostgreSQL next to the real one, and in Databasus restore the newest backup into it: host `restore-test`, user, password and database `velomine`, with *Restore ownership* and *Restore privileges* off (on, it reports a failure over roles that do not exist there).

   ```sh
   cd /opt/velomine-prod
   sudo docker run -d --rm --name restore-test --network velomine-prod_default -e POSTGRES_USER=velomine -e POSTGRES_PASSWORD=velomine pgvector/pgvector:1.0.0-pg17-bookworm
   # after the restore: compare with the admin overview, then delete it
   sudo docker exec restore-test psql -U velomine -c 'SELECT (SELECT count(*) FROM accounts.users) AS members, (SELECT count(*) FROM rides.rides) AS activities'
   sudo docker stop restore-test
   ```

2. The ride files: each is named by its checksum, so the restored copies prove themselves. It must end with `0 damaged`, and nothing is kept.

   ```sh
   sudo docker compose run --rm files-backup 'restic restore latest --target /tmp/t && cd /tmp/t/data/files/originals && find . -type f -exec sha256sum {} + | awk '\''{n=split($2,p,"/"); if ($1!=p[n]) bad++} END {print NR " ride files, " bad+0 " damaged"; exit bad>0}'\'
   ```

## When the server is lost

Set up a new server: Docker Engine with the Compose plugin from [Docker's own repository](https://docs.docker.com/engine/install/ubuntu/), a security group that accepts TCP 80 and 443, UDP 443, and TCP 22 from your own address only, the shared file (*The shared containers*), then *Set up production* above from step 3 to step 5, with `.env` and `.env.backup` from your password manager and the same `VELOMINE_VERSION`. Do **not** start production yet. The demo can wait: it makes its own data.

1. `sudo docker compose up -d --wait postgres databasus`
2. `sudo docker compose run --rm files-backup 'restic restore latest --target /'`
3. Download the newest `.dbbackup` file from the bucket: Databasus's copy of its own settings. Open Databasus through the tunnel, sign up, and in *Databasus settings → Databasus backups* upload that file with the master key. It must be the same Databasus version as before. Then sign in with your old login.
4. Restore the newest database backup to host `postgres`, user and database `velomine`, with *Restore ownership* and *Restore privileges* off.
5. `sudo docker compose up -d --wait`, create the `databasus` role again with its old password, and move the DNS records.

## Alerts

Uptime Kuma runs on the same server and watches what is inside it. It goes down with the server, so **Sentry watches from outside**.

1. In Sentry, the free plan has one uptime monitor: point it at `https://app.velomine.eu/health`. It emails you when production or the whole server is down, so turn on notifications for that mailbox on your phone. Sentry also emails each new kind of server error.
2. Uptime Kuma is in `compose.shared.yml`, so it already runs. It is not on the internet. Run `ssh -L 3001:127.0.0.1:3001 <the VPS>` on your computer, open `http://localhost:3001`, choose SQLite, and create the login.
3. For the phone: install the ntfy app and subscribe to a long random topic (whoever knows the name can read it). In Uptime Kuma add an *Ntfy* notification with that topic, make it the default, and press *Test*.
4. Add four monitors:

   | Monitor | Type | Settings | Alerts when |
   |---------|------|----------|-------------|
   | production | HTTP(s) - Keyword | `https://app.velomine.eu/health`, keyword `Healthy`, every 60 s, 2 retries, certificate expiry on | the site, the server or the database is down |
   | database backup | Push | heartbeat 25200 s (7 hours) | no database backup has succeeded for 7 hours |
   | files backup | Push | heartbeat 25200 s (7 hours) | the same for the ride files |
   | disk | Push | heartbeat 900 s | either disk is 80 % full, or production's is not mounted |

5. Each push monitor shows an address that starts with `http://localhost:3001/api/push/`. The database's goes into Databasus's notifier and the files' into `.env.backup`, both starting with `http://uptime-kuma:3001/api/push/` instead; the disk's goes into the cron line, starting with `http://127.0.0.1:3001/api/push/`.

Test it once: stop production's web container for five minutes (`sudo docker compose stop web`, then `start web`) and wait for the phone and Sentry's email.

## Maps

OpenStreetMap's own tile server is for light use, so production uses [Stadia Maps](https://stadiamaps.com/pricing/) through the existing setting, with its EU address. In production's `.env`:

```sh
VELOMINE__MAP__TILEURL=https://tiles-eu.stadiamaps.com/tiles/outdoors/{z}/{x}/{y}@2x.png?api_key=YOUR-KEY
VELOMINE__MAP__ATTRIBUTION=© Stadia Maps © OpenMapTiles © OpenStreetMap
```

- **Free plan:** 200,000 tiles a month, for non-commercial or evaluation use. Their [terms](https://stadiamaps.com/terms-of-service/) call use commercial when the product earns money or a for-profit organisation runs it, which an unpaid alpha run by a private person does not. Confirm it with them, and ask whether the phone app's map cache (100 MB, their limit) needs a paid plan: their FAQ says it does.
- **Starter:** $20 a month for 1,000,000 tiles, needed at the latest when Velomine earns money or a company runs it.
- **The key is public:** the server gives the map address to every browser and phone. Keep additional usage off in their dashboard, so a copied key can use up the month's tiles but never cost money.

## Before a connected service is switched on

Wahoo, Hammerhead and Garmin stay off in production until its keys are in `.env` (`docs-site`, *Configuration*). Read on 2026-12-28 from the agreements of [Wahoo](https://www.wahoofitness.com/wahoo-api-agreement), [Hammerhead](https://support.hammerhead.io/hc/en-us/articles/42738760915099-API-Licence-Document) and [Garmin](https://developerportal.garmin.com/sites/default/files/Garmin%20Connect%20Developer%20Program%20Agreement.pdf), partly through summaries; the agreement you sign may differ.

- **The terms and the privacy page are live** with their *Connected services* sections, and the health data consent is on (`VELOMINE__ACCOUNTS__CLOUD=true`).
- **Ask Wahoo in writing** whether a coach may see a ride its rider shares, and whether rides may stay after a disconnect. Its agreement forbids passing its data to a third party even when the rider agrees, and asks for deletion when access ends unless an agreement with the rider requires keeping it. The terms say the rider asks for that.
- **Ask Garmin in writing** about coaches and about hosting at Scaleway, and whether a private person without a company can join: access that serves other people is meant for businesses.
- **Show the names they require.** Garmin wants "Garmin [device model]" next to its data on every screen and export; Wahoo wants its own links and logo. The app shows neither yet.
- **A data breach** is reported to Wahoo and Garmin within 24 hours (Garmin: security@garmin.com and by phone), besides the 72 hours for the Garante.

## Before the first club joins

- The restore test has passed, and a test alert has reached your phone.
- The privacy page names production's providers: Scaleway (server, backups and email), Sentry and Stadia Maps. Check it against `.env`, and accept the data processing agreement of each.
- The presentation site's links move from `demo.velomine.eu` to `app.velomine.eu` where they mean the real service.
- `VELOMINE__ACCOUNTS__SIGNUPENABLED=true`, then `sudo docker compose up -d --wait`.

## Moving to a managed database or Kubernetes later

Nothing in the images changes. Stop the server, make a last backup, restore the dump (`pg_restore --no-owner --no-acl`) into the new PostgreSQL 17, and set `CONNECTIONSTRINGS__VELOMINE`. The new database needs the `vector` extension; Scaleway's managed PostgreSQL [lists pgvector](https://www.scaleway.com/en/docs/managed-databases-for-postgresql-and-mysql/reference-content/postgresql-extensions/). Databasus can back up the new one too.
