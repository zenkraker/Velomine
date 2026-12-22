# restic 0.20.0 (container image `restic/restic`)

Checked 2026-12-22 from the project's releases and Docker Hub pages, and by running `deploy/backup/backup.sh` against an S3 test server. *Unverified* items were not confirmed.

## Need
Encrypted, off-server copies of the hosted environments' database, ride files and keys. PostgreSQL runs on our own VPS, so no provider backs it up.

## Alternatives considered
- **`gpg` and `curl`:** nothing new to trust, but every run uploads every ride file again, and expiry is ours to write.
- **pgBackRest, WAL-G:** point-in-time recovery for the database, but not the ride files or the keys, and more to run.
- **VPS disk snapshots:** not encrypted by us, in the same account and region, and not consistent with the database.

## Licence
BSD-2-Clause. It runs as a separate program and is not distributed with Velomine.

## Maintenance
Several releases a year; 0.19.0 and 0.19.1 came in June and July 2026. Open issues and number of maintainers: *unverified*.

## Security
- Known advisories: *unverified*.
- Data is encrypted before it leaves the server; the bucket's provider cannot read it.
- The container runs only during a backup or restore, as root, because it must read and restore every owner's files. It sees the data volumes read-only during a backup, publishes no port and does not get the Docker socket.

## Platform support
amd64 and arm64 images; any S3-compatible storage.

## Size and performance
77 MB image. The demo's data (30 MB, 60 activities) took 4 seconds to back up and 6 to restore and check here.

## Risk and exit plan
The dump inside a snapshot is a plain `pg_dump` and the files are plain files: `restic restore` gets everything out. Another tool would replace `backup.sh` only.

## Recommendation
Approve for the hosted environments only, pinned by digest. The conditions are in `approved.md`.
