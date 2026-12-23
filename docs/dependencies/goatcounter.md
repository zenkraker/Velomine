# GoatCounter 2.7.0 (container image `arp242/goatcounter`)

Checked 2026-12-22 from the project's README, changelog and 2.7.0 source, and by running the image with `deploy/stats/compose.yaml`. *Unverified* items were not confirmed.

## Need
Count the visits to the presentation site (velomine.eu): how many, from where, on what device. GitHub Pages gives no visit numbers or logs, so something has to count them.

## Alternatives considered
- **goatcounter.com:** the same program run by its author. Visit data would go to a third party.
- **Plausible, Umami, Matomo:** need a database server of their own next to them; more than one small site needs.
- **A counting endpoint in Velomine's server:** bot lists, browser parsing, countries and a dashboard to write and maintain, inside the image self-hosters run.

## Licence
EUPL 1.2, slightly modified. It runs as a separate program and is not distributed with Velomine, so it does not affect Velomine's licence. The script the site loads, `count.js`, is ISC.

## Maintenance
- Latest 2.7.0 (2025-12-15), with later unreleased work in the changelog. One main author.
- Open issues and commit activity: *unverified*.

## Security
- Known advisories: *unverified*.
- Its login page is public at `stats.velomine.eu`. The container runs as a non-root user, read-only, with no capabilities and no access to Velomine's database or network.
- The site loads `count.js` from it, so whoever controls the container can run a script on velomine.eu. The site has no sign-in; the app is on another origin.
- It sets no cookie on a visitor. It holds address and browser name in memory for 8 hours to recognise a repeat view, and stores visits only as totals (a test left its `hits` table empty; the *Individual pageviews* setting, off by default, would fill it). **On a normal stop it writes that memory to its database** (seen in a test, and in `memstore.go`), which its documentation does not say; `stop_signal: SIGKILL` prevents it.
- For visits it takes for bots it stores the full browser name for 30 days.

## Platform support
amd64 and arm64 images. One process with an SQLite file.

## Size and performance
Image 18 MB compressed. The script is about 3.5 KB and loads after the page (`async`).

## Risk and exit plan
If it is abandoned, the site keeps working: remove the script tag and the container. The totals stay readable in the SQLite file.

## Recommendation
Approve for the presentation site only, on the VPS, pinned by digest. The conditions are in `approved.md`.
