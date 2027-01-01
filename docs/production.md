# Running production

Production is `app.velomine.eu`, on the same VPS as the demo and dev (`docs/demo.md`). It runs `compose.yml` with `compose.prod.yml`, from a clone of its own in `/opt/velomine-prod`: Velomine with its own PostgreSQL, and the backups. Traefik, the language model and Uptime Kuma are the server's, in `compose.shared.yml`: taking the demo or dev down leaves production up, and `down` on the shared file takes all three offline.

What keeps the three apart on one machine:

- **Memory and processor:** each demo and dev container has a memory limit (about 1.4 GB for each environment), and production goes first when the processor is busy.
- **Disk:** production's database, ride files and keys are on a disk of their own, so a full system disk cannot stop them from being written.
- **What they still share:** the kernel, Docker and Traefik. Updating or restarting the server is downtime for all three, and whoever breaks out of a demo container reaches production's data. That is accepted for the alpha; moving production to a server of its own is the steps in *When the server is lost*.

No provider backs up this database. **Do not let a club in before the restore test below has passed.**

## What to buy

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

**Resize the current VPS**, do not start a new one: the address, DNS, certificates and data stay, and it is [about five minutes offline](https://www.scaleway.com/en/docs/instances/how-to/resize-instances/). Take a snapshot of its disk first, then *Change offer* on the Instance's page. It needs block storage: if the page shows local storage, create a new Instance and move the demo and dev to it with their backups (`docs/demo.md`).

## Set up the server

1. Resize the VPS as above, and move it to the shared file if it still has the old layout (`docs/demo.md`, *Moving to one compose file per environment*).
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
   # Where a new member's offer to test the Android app is emailed
   VELOMINE__FEEDBACK__ADDRESS=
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

`https://app.velomine.eu/health` answers `Healthy` when the web app, the server and the database all work.

A release is deployed as in `docs/demo.md`, *Deploy a version*, after the demo has run it. Start a backup in Databasus first.

## Backups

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

Set up a new server: Docker Engine with the Compose plugin from [Docker's own repository](https://docs.docker.com/engine/install/ubuntu/), a security group that accepts TCP 80 and 443, UDP 443, and TCP 22 from your own address only, the shared file (`docs/demo.md`, *The shared containers*), then *Set up the server* above from step 3 to step 5, with `.env` and `.env.backup` from your password manager and the same `VELOMINE_VERSION`. Do **not** start production yet. The demo can wait: it makes its own data.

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
