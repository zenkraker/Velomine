<a id="readme-top"></a>

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="app/assets/brand/velomine-mark-dark.svg">
  <img src="app/assets/brand/velomine-mark-light.svg" alt="Velomine" width="96">
</picture>

<h1>Velomine</h1>

<h3>Every ride belongs to its rider.</h3>

<p>Bring your whole riding history, see what it says about you,<br>and ride with your club, on a server you can own.</p>

[![Latest release](https://img.shields.io/github/v/release/zenkraker/Velomine?sort=semver)](https://github.com/zenkraker/Velomine/releases/latest)
[![Licence: AGPL-3.0](https://img.shields.io/badge/licence-AGPL--3.0-blue)](LICENSE)
[![Docker Compose](https://img.shields.io/badge/runs%20with-Docker%20Compose-2496ED)](#run-your-own-in-a-minute)
[![Languages: English, Italiano](https://img.shields.io/badge/languages-EN%20%C2%B7%20IT-4c1)](#)

**[▶ Try the demo](https://velomine.eu/demo/)** · [Run your own](#run-your-own-in-a-minute) · [Docs](https://velomine.eu/docs/) · [What works today](https://velomine.eu/status/) · [Give feedback](https://velomine.eu/feedback/)

</div>

<br>

<details>
  <summary><b>Contents</b></summary>
  <ol>
    <li><a href="#thirty-seconds-to-see-it">Thirty seconds to see it</a></li>
    <li><a href="#features">Features</a></li>
    <li><a href="#what-you-wont-find">What you won't find</a></li>
    <li><a href="#run-your-own-in-a-minute">Run your own in a minute</a></li>
    <li><a href="#built-with">Built with</a></li>
    <li><a href="#roadmap">Roadmap</a></li>
    <li><a href="#contributing">Contributing</a></li>
    <li><a href="#licence">Licence</a></li>
  </ol>
</details>

## Thirty seconds to see it

[![A tour of Velomine: home, fitness, power, bike maintenance and the club, then the Road, Gravel and MTB themes](docs/readme/tour.gif)](https://velomine.eu/demo/)

Open the **[demo](https://velomine.eu/demo/)** and sign in as `demo-rider@velomine.eu`, `demo-coach@velomine.eu` or `demo-admin@velomine.eu`, password `Velomine-demo-1`. It is full of rides, and it resets every night, so break whatever you like.

## Features

### 📥 Move in

- **Any file, any folder.** FIT, TCX and GPX (gzipped too), straight from your bike computer or a whole folder at once.
- **Your entire Strava export.** Drop the ZIP and every ride comes across.
- **Zwift.** Point it at your Zwift Activities folder; virtual rides are recognised as such.
- **Nothing doubled, nothing lost.** The same ride from two devices is spotted, and every original file is kept as it arrived, forever.

### 📈 Know your form

- **Fitness, fatigue and readiness**, with a daily check-in that feeds into how ready you are.
- **Power curve, critical power and W′**, with all-time and 90-day records.
- **FTP and zones** with history and suggestions, and a rider card that says where every number came from.
- **No power meter? No problem.** Heart rate builds your load; without it, watts come from speed, slope and weight, clearly marked as estimates.

<img src="docs/readme/fitness.png" alt="The Fitness page: fitness, fatigue and form over 90 days, daily load, intensity and aerobic efficiency" width="100%">

### 🗓️ Train

- **A week that plans itself.** Auto training builds your sessions from your own rides, and backs off when you need it. *(Experimental, and keen for your opinion.)*
- **Goals and events.** Weekly, monthly and yearly targets, and races to prepare for.

### 🗺️ Ride

- **Record on Android** with the screen off and any Bluetooth heart-rate strap. No vendor app required.
- **Routes.** Search them on the map, or just say what you feel like riding, and download any of them as GPX.
- **Privacy zones.** The start and end of a ride near home stay hidden from everyone but you.

### 🔧 Look after the bike

- **Every part with its wear**, a service reminder before the chain gives out, and a log of everything done.

<img src="docs/readme/maintenance.png" alt="A bike in the workshop: totals, the wear of every brake, drivetrain and wheel part, service reminders and the service log" width="100%">

### 👥 Belong

- **Clubs.** Find one near you, join it in a tap or with its code.
- **Club rides** with a meeting point and a route, and a calendar feed for your phone.
- **Coaching on your terms.** Your coach sees only what you choose to share, read-only, and you can see every time they looked.

<img src="docs/readme/club.png" alt="The club page: the club, its coming rides with who is in, and the routes its members share" width="100%">

### 🔐 Your data, your server

- **Export or delete everything** whenever you want, original files included.
- **Single sign-on** with any OIDC provider, and two-factor sign-in.
- **English and Italian**, metric or imperial.

### 🎨 Make it yours

- **Four colour themes**, Volt, Road, Gravel and MTB, each by day and by night, or following your device.

<img src="docs/readme/themes.png" alt="Velomine in the Volt, Road, Gravel and MTB themes" width="100%">

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## What you won't find

No pro tier. No ads. No selling your data, no AI trained on your rides, no follower counts, no public feed. Every feature is for everyone.

## Run your own in a minute

All you need is Docker:

```
git clone https://github.com/zenkraker/Velomine.git
cd Velomine
VELOMINE_VERSION=0.3.1 docker compose up --no-build
```

Open **http://localhost:8080** and sign in as `admin@velomine.local` with `Velomine-dev-1`. Use the newest version from [Releases](https://github.com/zenkraker/Velomine/releases/latest), where the Android APK lives too.

Ready to keep it? [Self-hosting](https://velomine.eu/docs/self-hosting/) is free for riders and clubs, with every feature and no member limit.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Built with

- **Server:** .NET and ASP.NET Core with [FastEndpoints](https://fast-endpoints.com), EF Core, PostgreSQL with pgvector, and the official [Garmin FIT SDK](https://developer.garmin.com/fit/).
- **App:** [Flutter](https://flutter.dev) for Android and the web, with Riverpod, flutter_map on [OpenStreetMap](https://www.openstreetmap.org) and fl_chart.
- **Running it:** Docker Compose, nothing else.

## Roadmap

Velomine is young: there are rough edges. Still to come:

- [ ] Browsing a connected bike computer, and Hammerhead, Garmin and COROS sync
- [ ] iPhone recorder, and speed, cadence and power sensors
- [ ] Coach workout plans and comments, and an opt-in club feed
- [ ] Shareable activity cards, share links and photos

See [what works today](https://velomine.eu/status/), then [tell us what you think](https://velomine.eu/feedback/). Your feedback decides what gets built next.

## Contributing

Want to help with code? Start with [AGENTS.md](AGENTS.md) and [docs/development.md](docs/development.md). Ideas and bug reports are just as welcome through the [feedback page](https://velomine.eu/feedback/).

## Licence

Open source under the [GNU AGPL-3.0](LICENSE). The Velomine name and marks are reserved: a fork may not present itself as Velomine.

<p align="right">(<a href="#readme-top">back to top</a>)</p>
