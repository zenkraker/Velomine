# Databasus 3.84.0 (container image `databasus/databasus`)

Checked 2026-12-23 from the project's README, website and 3.84.0 source, and by backing up and restoring Velomine with it. *Unverified* items were not confirmed. The owner chose it on 2026-12-23.

## Need
Encrypted, off-server backups of production's PostgreSQL, which runs on our own server, with a page that shows whether they worked and restores one.

## Alternatives considered
- **A script with `pg_dump` and restic:** built and tested first; nothing to look at, and every step is ours to maintain.
- **A managed database:** when there is a paid service.

## Licence
Apache 2.0. It runs as a separate program and is not distributed with Velomine.

## Maintenance
Frequent releases, 9.2k stars in November 2026. Number of active maintainers: *unverified*.

## Security
- Backups are encrypted with AES-256-GCM before upload. The key is derived from a master key in its volume; without that key no backup opens.
- It is a web application that holds the database's password and the bucket's key, so its port listens on the server's own address only and is reached through an SSH tunnel.
- It connects as a role with `pg_read_all_data`, which can read and not change. The read-only user it offers to create itself is **not** enough: its backups failed as soon as a release added a new database schema.
- Its anonymous telemetry is switched off (`IS_DISABLE_ANONYMOUS_TELEMETRY`).
- Advisories are published on the repository's Security page; the list was not read (*unverified*).

## Platform support
PostgreSQL 12 to 19 with `pg_dump`. pgvector columns and indexes came back in the test restore.

## Size and performance
Image 1.2 GB on disk, about 140 MB of memory. The demo's database took under a second.

## Risk and exit plan
Reading a backup needs Databasus, and recovering Databasus itself needs **exactly the version that made its backup**. A download from its page is a normal `pg_dump` file. To leave, back up with anything that runs `pg_dump`.

## Recommendation
Approve for production only, pinned by digest. The conditions are in `approved.md`.
