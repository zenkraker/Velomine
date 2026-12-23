# restic 0.20.0 (container image `restic/restic`)

Checked 2026-12-22 from the project's releases and Docker Hub pages, and by running the `files-backup` service of `compose.prod.yml` against an S3 test server. *Unverified* items were not confirmed.

## Need
Encrypted, off-server copies of production's ride files and keys. Databasus backs up the database.

## Alternatives considered
- **Databasus for the files too:** it reads them over SFTP only, uploads all of them every time, and cannot restore them (3.84.0 source).
- **`gpg` and `curl`:** nothing new to trust, but every run uploads every ride file again, and expiry is ours to write.
- **VPS disk snapshots:** not encrypted by us, in the same account and region, and not consistent with the database.

## Licence
BSD-2-Clause. It runs as a separate program and is not distributed with Velomine.

## Maintenance
Several releases a year; 0.19.0 and 0.19.1 came in June and July 2026. Open issues and number of maintainers: *unverified*.

## Security
- Known advisories: *unverified*.
- Data is encrypted before it leaves the server; the bucket's provider cannot read it.
- The container runs only during a backup or restore, as root, because it must read and restore every owner's files. It publishes no port and does not get the Docker socket.

## Platform support
amd64 and arm64 images; any S3-compatible storage.

## Size and performance
77 MB image. 60 ride files (13 MB) took a few seconds to back up, restore and check here.

## Risk and exit plan
The files in a snapshot are plain files: `restic restore` gets everything out. Another tool would replace one service.

## Recommendation
Approve for production only, pinned by digest. The conditions are in `approved.md`.
