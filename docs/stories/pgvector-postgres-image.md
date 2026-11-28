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
- [ ] The release notes and `docs/development.md` tell a self-hoster the image changed and how to upgrade (the major version stays 17, so no dump and restore).
- [ ] `tools/check-versions.sh` still passes, and `just check` and the server tests pass on the new image.

## Out of scope

- Any vector column or search (`route-profile`).

## Open questions

- Which .NET package maps the vector column; the owner approves it if it is a community package.

## Notes

- Not yet done: the release-notes line. Releases get GitHub's generated notes (`gh release create --generate-notes`), and the repository has no changelog file, so the image change must be named in the release or its pull request. The self-hoster text is in `docs-site/src/content/docs/backups-and-upgrades.md` and `docs/development.md`.
- Not yet verified: `just check` as a whole. The server half passes (1407 of 1407 on `pgvector/pgvector:0.8.7-pg17`). The Flutter half fails on two tests in `app/test/training_adapt_test.dart` (`SessionScreen_ShouldDisableTheDayWithTheReason_WhenTheMoveSheetOpens`, `SessionScreen_ShouldMoveTheSession_WhenTheRiderPicksADay`). Their fixture builds the days left in the current week from `DateTime.now()`, so on a Saturday or Sunday no day can take the move; this is not caused by the image. The Android unit tests were not reached.
- Tag check: `pgvector/pgvector:0.8.7-pg17` is listed on Docker Hub and was pulled; the image has pgvector 0.8.7 on PostgreSQL 17.12 (Debian bookworm). The extension's control file has no `trusted = true`, so only a superuser can create it; the migration uses `CREATE EXTENSION IF NOT EXISTS`.
