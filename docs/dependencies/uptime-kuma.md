# Uptime Kuma 2.5.13 (container image `louislam/uptime-kuma`)

Checked 2026-12-22 from the project's releases and wiki, and by running the image with `deploy/monitoring/compose.yaml`. *Unverified* items were not confirmed.

## Need
Tell the operator's phone when production is down, a backup is missing or the disk fills up. Sentry reports errors, but its free plan has one uptime monitor, one cron monitor and email only.

## Alternatives considered
- **Sentry alone:** cheapest to run, but no phone alert on the free plan. Kept as the second watcher, for when the demo's VPS is down too.
- **A hosted uptime service:** another account and another processor for something the demo's VPS can do.
- **Prometheus and Alertmanager:** far more than one server needs.

## Licence
MIT. It runs as a separate program and is not distributed with Velomine.

## Maintenance
Several releases a month in autumn 2026. One main author. Open issues: *unverified*.

## Security
- 2.5.8 fixed remote code execution by a signed-in admin (GHSA-v2p3-6f5h-6hhf), and 2.5.4 a denial of service. So its pages are not on the internet: only `/api/push/` is routed, and the rest is reached through an SSH tunnel.
- Rootless image, no capabilities, no access to Velomine's database or its network, and no member data: it sees a health page and two pings.
- Alerts go through the notification service the operator picks. They name the monitor and nothing else about Velomine.

## Platform support
amd64 and arm64 images. One process with an SQLite file on a volume.

## Size and performance
864 MB on disk (the slim image, without a browser). About 110 MB of memory before setup; limited to 384 MB.

## Risk and exit plan
If it is abandoned, stop the container and point another monitor at `/health` and the two pings.

## Recommendation
Approve for the demo's VPS only, pinned by digest. The conditions are in `approved.md`.
