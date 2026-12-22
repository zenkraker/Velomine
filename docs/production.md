# Running production

Production is `app.velomine.eu`, on a VPS of its own. It is the same stack as the demo, PostgreSQL included: `docker-compose.yml` with `compose.hosted.yaml`, the shared embedder and Traefik. The demo and dev stay on their VPS (`docs/demo.md`), which also runs Uptime Kuma, because a monitor on the server it watches goes down with it.

No provider backs up this database. **Do not let a club in before the restore test below has passed.**

## What to buy

Scaleway's prices before VAT from 1 January 2027 ([announcement](https://www.scaleway.com/en/blog/navigating-the-hardware-supercycle-and-impact-on-scaleway-pricing/)), read on 2026-12-22 and counted as 730 hours a month. The console shows the final price.

| What | Size | About, a month |
|------|------|----------------|
| Instance in Paris (`fr-par-1` or `fr-par-2`) | `PLAY2-NANO`, 2 vCPU, 4 GB, Ubuntu LTS | €21.00 |
| Its disk | 40 GB block storage, 5K | €4.20 |
| Its public IPv4 address | one flexible IP | €2.90 |
| Backup bucket in Amsterdam (`nl-ams`) | Object Storage, Standard Multi-AZ, under 50 GB | under €1 |
| **Total** | | **about €29** |

The address's price is the listed €0.004 an hour; the announcement does not mention it. The images are amd64 only, so an ARM type (`BASIC2-A…`) does not work. 4 GB holds the stack, the language model (up to 1 GB) and a restore test beside them. Sentry (Developer plan) and Uptime Kuma cost nothing; maps are below.

## Set up the server

1. Create the Instance with your SSH key. Its security group drops inbound traffic by default and accepts TCP 80 and 443, UDP 443, and TCP 22 from your own address only.
2. Point an `A` record for `app.velomine.eu` at it.
3. Install Docker Engine with the Compose plugin from [Docker's own repository](https://docs.docker.com/engine/install/ubuntu/).
4. Fetch a released version (never a `-dev` one) that has this page, and create the two networks:

   ```sh
   sudo git clone https://github.com/zenkraker/Velomine.git /opt/velomine
   cd /opt/velomine && sudo git checkout vX.Y.Z
   sudo docker network create proxy && sudo docker network create embedder
   ```

5. Write `/opt/velomine/.env` and `chmod 600` it. Every password is new, not the demo's, and has a copy in your password manager.

   ```sh
   COMPOSE_FILE=docker-compose.yml:compose.hosted.yaml
   VELOMINE_VERSION=X.Y.Z
   VELOMINE_ENV=prod
   VELOMINE_HOST=app.velomine.eu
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
6. Write `deploy/traefik/.env` with `VELOMINE_ACME_EMAIL`, then start everything:

   ```sh
   sudo docker compose -f deploy/traefik/compose.yaml up -d
   sudo docker compose -f deploy/embedder/compose.yaml up -d --wait
   sudo docker compose pull && sudo docker compose up -d --wait
   ```

`https://app.velomine.eu/health` answers `Healthy` when the web app, the server and the database all work.

A release is deployed as in `docs/demo.md`, *Deploy a version*, after the demo has run it. Run a backup first.

## Backups

`deploy/backup/backup.sh` puts the database, the ride files and the keys into one snapshot, encrypts it on the server with restic and sends it to the bucket. It runs every six hours, so a lost server costs at most six hours of data. Snapshots are kept for two days, then one a day for 14 days and one a week for 80 days: deleted data is out of the backups within the 90 days the privacy policy promises.

1. In a Scaleway project of its own, create the bucket `velomine-prod-backup` in `nl-ams`: private, versioning off (old versions would outlive the 90 days).
2. Create an IAM application that may read, write and delete Object Storage objects and read buckets in that project only, and an API key for it with that project as its preferred project.
3. Fill in the settings, prepare the bucket and make the first backup:

   ```sh
   cd /opt/velomine
   sudo install -m 600 deploy/backup/.env.example deploy/backup/.env && sudo nano deploy/backup/.env
   sudo deploy/backup/backup.sh restic init
   sudo deploy/backup/backup.sh backup
   ```

4. **Save `RESTIC_PASSWORD` in your password manager.** If the server is lost, it is the only way to read the backups.
5. After the alerts below are set up, write `/etc/cron.d/velomine` (`chmod 600`), with the *disk* monitor's address in the second line:

   ```
   15 */6 * * * root /opt/velomine/deploy/backup/backup.sh backup 2>&1 | logger -t velomine-backup
   */5 * * * * root [ "$(df --output=pcent / | tr -dc 0-9)" -lt 80 ] && curl -fsS -o /dev/null "https://uptime.velomine.eu/api/push/…"
   ```

`journalctl -t velomine-backup` shows the runs. One limit to know: whoever controls the server also holds the key to the bucket and could delete the backups.

## Restore test

Before the first club joins, then once a month and after a PostgreSQL update:

1. Paste `RESTIC_PASSWORD` into `deploy/backup/.env` again from your password manager. This proves the saved copy is the right one.
2. `sudo deploy/backup/backup.sh restore-test`

It downloads the newest snapshot, restores the database into a throwaway PostgreSQL, compares every ride file with its checksum, starts Velomine on the result without a network, and prints the number of members and activities to compare with the admin overview. It never touches the running stack and deletes its copy. Any line that starts with `FAIL` means the backup cannot be trusted.

## When the server is lost

Set up a new server as above up to step 5, with the `.env` from your password manager and the same `VELOMINE_VERSION`. Then write `deploy/backup/.env` and run, before the stack's first start:

```sh
sudo deploy/backup/backup.sh restore     # refuses when the database is not empty
```

Continue with step 6 and move the DNS record. For an older snapshot, list them with `backup.sh restic snapshots`.

## Alerts

Uptime Kuma runs on the **demo's** VPS. Check with `free -m` that about 300 MB is available there first.

1. Point an `A` record for `uptime.velomine.eu` at the demo's VPS, then, in its `/opt/velomine`: `sudo docker compose -f deploy/monitoring/compose.yaml up -d --wait`
2. Its pages are not on the internet. Run `ssh -L 3001:127.0.0.1:3001 <the demo's VPS>` on your computer, open `http://localhost:3001`, choose SQLite, and create the login.
3. For the phone: install the ntfy app and subscribe to a long random topic (whoever knows the name can read it). In Uptime Kuma add an *Ntfy* notification with that topic, make it the default, and press *Test*.
4. Add three monitors:

   | Monitor | Type | Settings | Alerts when |
   |---------|------|----------|-------------|
   | production | HTTP(s) - Keyword | `https://app.velomine.eu/health`, keyword `Healthy`, every 60 s, 2 retries, certificate expiry on | the site, the server or the database is down |
   | backup | Push | heartbeat 25200 s (7 hours) | no backup has succeeded for 7 hours |
   | disk | Push | heartbeat 900 s | production's disk is 80 % full, or the server is down |

5. Each push monitor shows an address that starts with `http://localhost:3001/api/push/`. Replace the start with `https://uptime.velomine.eu/api/push/`. The backup's goes into `BACKUP_PING_URL` in production's `deploy/backup/.env`, the disk's into the cron line.
6. In Sentry, the free plan has one uptime monitor: point it at `https://app.velomine.eu/health`. It emails you even when the demo's VPS, and Uptime Kuma with it, is down. Sentry also emails each new kind of server error.

Test it once: stop production's web container for five minutes (`sudo docker compose stop web`, then `start web`) and wait for the phone.

## Maps

OpenStreetMap's own tile server is for light use, so production uses [Stadia Maps](https://stadiamaps.com/pricing/) through the existing setting, with its EU address. In production's `.env`:

```sh
VELOMINE__MAP__TILEURL=https://tiles-eu.stadiamaps.com/tiles/outdoors/{z}/{x}/{y}@2x.png?api_key=YOUR-KEY
VELOMINE__MAP__ATTRIBUTION=© Stadia Maps © OpenMapTiles © OpenStreetMap
```

- **Free plan:** 200,000 tiles a month, for non-commercial or evaluation use. Their [terms](https://stadiamaps.com/terms-of-service/) call use commercial when the product earns money or a for-profit organisation runs it, which an unpaid alpha run by a private person does not. Confirm it with them, and ask whether the phone app's map cache (100 MB, their limit) needs a paid plan: their FAQ says it does.
- **Starter:** $20 a month for 1,000,000 tiles, needed at the latest when Velomine earns money or a company runs it.
- **The key is public:** the server gives the map address to every browser and phone. Keep additional usage off in their dashboard, so a copied key can use up the month's tiles but never cost money.

## Before the first club joins

- The restore test has passed, and a test alert has reached your phone.
- The privacy page names production's providers: Scaleway (server and backups), Sentry, Stadia Maps and the email service.
- The presentation site's links move from `demo.velomine.eu` to `app.velomine.eu` where they mean the real service.
- `VELOMINE__ACCOUNTS__SIGNUPENABLED=true`, then `sudo docker compose up -d --wait`.

## Moving to a managed database or Kubernetes later

Nothing in the images changes. Stop the server, make a last backup, restore the dump (`pg_restore --no-owner --no-acl`) into the new PostgreSQL 17, and set `CONNECTIONSTRINGS__VELOMINE`. The new database needs the `vector` extension; Scaleway's managed PostgreSQL [lists pgvector](https://www.scaleway.com/en/docs/managed-databases-for-postgresql-and-mysql/reference-content/postgresql-extensions/). `backup.sh` dumps the database container, so its dump step has to change then too.
