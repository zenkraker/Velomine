# Velomine

### Every ride belongs to its rider.

Bring your whole riding history, see what it says about you, and ride with your club, on a server you can own.

[![Latest release](https://img.shields.io/github/v/release/zenkraker/Velomine?sort=semver)](https://github.com/zenkraker/Velomine/releases/latest) [![Licence: AGPL-3.0](https://img.shields.io/badge/licence-AGPL--3.0-blue)](LICENSE) [![Docker Compose](https://img.shields.io/badge/runs%20with-Docker%20Compose-2496ED)](#run-your-own-in-a-minute)

**[▶ Try the demo](https://velomine.eu/demo/)** · [Run your own](#run-your-own-in-a-minute) · [Docs](https://velomine.eu/docs/) · [Website](https://velomine.eu)

---

## Thirty seconds to see it

Open the **[demo](https://velomine.eu/demo/)** and sign in as `demo-rider@velomine.eu`, `demo-coach@velomine.eu` or `demo-admin@velomine.eu`, password `Velomine-demo-1`. It is full of rides, and it resets every night, so break whatever you like.

## Move in

Drop in a folder from your bike computer, your Zwift activities, or your entire Strava export. Nothing is doubled and nothing is lost: the same ride from two devices is spotted, and every original file is kept as it arrived, forever.

## Ride

- **Know your form.** Fitness, fatigue, readiness and the power curve, with a rider card that says where every number came from.
- **No power meter? No problem.** Heart rate builds your load; without it, watts come from speed, slope and weight, clearly marked as estimates.
- **A week that plans itself.** Auto training builds your sessions from your own rides, and backs off when you need it. (Experimental, and keen for your opinion.)
- **Look after the bike.** Every part with its wear, a service reminder before the chain gives out, and a log of everything done.
- **Record on Android** with the screen off and any Bluetooth heart-rate strap. No vendor app required.

## Belong

Find a club near you, join it in a tap or with its code, and turn up to club rides with a meeting point and a route. Your coach sees only what you choose to share, read-only, and you can see every time they looked.

## What you won't find

No pro tier. No ads. No selling your data, no AI trained on your rides, no follower counts, no public feed. Every feature is for everyone, and you can export or delete all of it whenever you want.

---

## Run your own in a minute

All you need is Docker:

```
git clone https://github.com/zenkraker/Velomine.git
cd Velomine
VELOMINE_VERSION=0.2.0 docker compose up --no-build
```

Open **http://localhost:8080** and sign in as `admin@velomine.local` with `Velomine-dev-1`. Use the newest version from [Releases](https://github.com/zenkraker/Velomine/releases/latest), where the Android APK lives too.

Ready to keep it? [Self-hosting](https://velomine.eu/docs/self-hosting/) is free for riders and clubs, with every feature and no member limit.

## Early, and listening

Velomine is young: there are rough edges, and the iOS recorder, power sensors and Garmin or Wahoo sync are still to come. See [what works today](https://velomine.eu/status/), then [tell us what you think](https://velomine.eu/feedback/). Your feedback decides what gets built next.

Want to help with code? Start with [AGENTS.md](AGENTS.md) and [docs/development.md](docs/development.md).

---

Open source under the [GNU AGPL-3.0](LICENSE), in English and Italian. The Velomine name and marks are reserved: a fork may not present itself as Velomine.
