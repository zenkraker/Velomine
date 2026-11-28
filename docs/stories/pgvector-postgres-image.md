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

- [ ] `docker-compose.yml` uses a pgvector build of PostgreSQL 17, pinned by an exact version tag, and the Testcontainers setup uses the same image, version and credentials as the compose files.
- [ ] A migration enables the `vector` extension, additively; an existing database upgrades with no data loss, which a test proves from an empty database and from a database at the previous migration.
- [ ] `docs/dependencies/approved.md` has one row for the extension and its image ("evaluation waived", version, date, conditions), and for the .NET vector support package if one is used.
- [ ] The release notes and `docs/development.md` tell a self-hoster the image changed and how to upgrade (the major version stays 17, so no dump and restore).
- [ ] `tools/check-versions.sh` still passes, and `just check` and the server tests pass on the new image.

## Out of scope

- Any vector column or search (`route-profile`).

## Open questions

- Which .NET package maps the vector column; the owner approves it if it is a community package.
