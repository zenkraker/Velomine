---
title: The database image carries pgvector
milestone: 0.3.0
area: environment
status: draft
value: operator
effort: 2 days
risk: medium  # a new database image for every environment and every self-hoster; same major version
---

## Story

As an operator, I want the Postgres image to include the vector extension, so route search can rank by distance. See `docs/adr/0002-route-search-by-profile-vector.md`.

## Acceptance criteria

- [x] `docker-compose.yml` uses a pgvector build of PostgreSQL 17, pinned by an exact version tag, and the Testcontainers setup uses the same image, version and credentials as the compose files.
- [x] A migration enables the `vector` extension, additively; an existing database upgrades with no data loss, which a test proves from an empty database and from a database at the previous migration.
- [x] `docs/dependencies/approved.md` has one row for the extension and its image ("evaluation waived", version, date, conditions), and for the .NET vector support package if one is used.
- [ ] The release notes and `docs/development.md` tell a self-hoster the image changed and how to upgrade (the major version stays 17, so no dump and restore, but the collation step below is needed). *`docs/development.md` and the upgrade guide (English and Italian) say it, 30 Nov; the release-notes line is not written.*
- [x] `tools/check-versions.sh` still passes, and `just check` and the server tests pass on the new image. *Done 30 Nov on merged `dev` (1ea0598): 1528 server tests, 1336 Flutter tests, Android unit tests.*

## Out of scope

- Any vector column or search (`route-profile`).

## Open questions

- Which .NET package maps the vector column; the owner approves it if it is a community package.

## Notes

- Not yet done: the release-notes line. Suggested text: *The bundled database is now `pgvector/pgvector:0.8.7-pg17`. Data needs no dump and restore, but run `REINDEX DATABASE velomine;` and `ALTER DATABASE velomine REFRESH COLLATION VERSION;` once after upgrading (see Backups and upgrades).* Releases get GitHub's generated notes (`gh release create --generate-notes`), and the repository has no changelog file, so the image change must be named in the release or its pull request. The self-hoster text is in `docs-site/src/content/docs/backups-and-upgrades.md` and `docs/development.md`.
- Collation: the old `postgres:17` is Debian 13 (glibc 2.41) and this image is Debian 12 (2.36), so an existing database reports a collation version mismatch. `REINDEX DATABASE` then `ALTER DATABASE ... REFRESH COLLATION VERSION` is the fix; the two commands in the docs were not re-run against a real old database in the 30 Nov docs change.
- Tag check: `pgvector/pgvector:0.8.7-pg17` is listed on Docker Hub and was pulled; the image has pgvector 0.8.7 on PostgreSQL 17.12 (Debian bookworm). The extension's control file has no `trusted = true`, so only a superuser can create it; the migration uses `CREATE EXTENSION IF NOT EXISTS`.
