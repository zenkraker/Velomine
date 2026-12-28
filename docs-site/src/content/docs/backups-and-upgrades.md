---
title: Backups and upgrades
description: Back up a Velomine server, upgrade it and go back.
---

## Back up

Back up three things, **together**:

- the database: `docker compose exec postgres pg_dump -Fc -U velomine velomine > velomine.dump`
- the `velomine-files` volume: the uploaded ride files, kept as received.
- the `velomine-keys` volume. Without the keys, every member is signed out, old links stop working and riders must connect Wahoo, Hammerhead and Garmin again.

To restore, put the volumes back, start the stack, and load the dump into the empty database with `pg_restore`.

Each rider can also export everything from the app, original ride files included. That is their own copy, not a replacement for your backup.

## Upgrade

1. Set the new `VELOMINE_VERSION` in `.env`.
2. Run `docker compose pull && docker compose up -d --wait`.

Database changes are applied on start. The [Releases](https://github.com/zenkraker/Velomine/releases) page lists every version.

**The database image changed in the release that adds route search (0.2.2).** The bundled database is now `pgvector/pgvector` instead of `postgres:17`: PostgreSQL 17 with the pgvector extension. The major version is the same, so your data needs no dump and restore. The first start enables the `vector` extension.

The new image is built on an older Debian than `postgres:17`, so an existing database may log `database "velomine" has a collation version mismatch`. Nothing breaks at once, but text indexes could be ordered wrongly. After the upgrade, run the two commands below once. A database that 0.3.2 or 0.3.3 created or ran needs them too when you leave those releases, because they alone used a newer Debian:

```
docker compose exec postgres psql -U velomine -d velomine -c 'REINDEX DATABASE velomine;'
docker compose exec postgres psql -U velomine -d velomine -c 'ALTER DATABASE velomine REFRESH COLLATION VERSION;'
```

Take the backup above first. If you point Velomine at your own PostgreSQL server instead, that database user must be allowed to create the extension. Install it once as a superuser with `CREATE EXTENSION vector;` if it is not, or the server will not start until you do.

**`docker-compose.yml` is now `compose.yml`.** If you cloned the repository, nothing changes: the project name, your data, your `.env` and a `docker-compose.override.yml` of your own keep working. If you copied the single file, download `compose.yml` and delete the old one. A script that names the old file with `-f` needs the new name, and `compose.development.yaml` is now `compose.local.yml`.

## Go back

Change `VELOMINE_VERSION` back and run the same command. Every database change stays compatible with the previous release, so going back **one** version is safe. Going back further is not promised: restore a backup taken before the upgrade instead.

Going back across the release that adds route search is safe only while the database stays on the `pgvector/pgvector` image. Do not put `postgres:17` back under an upgraded database; restore the backup taken before the upgrade instead.
