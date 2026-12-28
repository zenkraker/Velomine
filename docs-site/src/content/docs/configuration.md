---
title: Configuration
description: Every setting is an environment variable. The ones that matter first, and what your server talks to.
---

Every setting is an environment variable. Names are upper case, with `__` for a nested setting (`VELOMINE__SMTP__HOST` is the server's `Velomine:Smtp:Host`). Put them in `.env` next to `compose.yml`; every variable in it reaches the server. The commented file [`.env.example`](https://github.com/zenkraker/Velomine/blob/main/.env.example) lists every setting with its default and what it does.

## Accounts

| Variable | Default | What it does |
|----------|---------|--------------|
| `VELOMINE__ACCOUNTS__SIGNUPENABLED` | `true` | Whether new people can create an account. |
| `VELOMINE__ACCOUNTS__REQUIREADMINAPPROVAL` | `false` | On, new accounts wait for an admin, who is notified in the app and by email. Ignored on the cloud service. |
| `VELOMINE__ACCOUNTS__CLOUD` | `false` | The hosted service. On, a new member confirms their own address from an email link (needs SMTP) and never waits for an admin, and accepts Velomine's terms and, separately, the use of health data after signing in. Off (self-hosted), no verification email is sent. |
| `VELOMINE__ACCOUNTS__CLUBCREATIONENABLED` | `false` | Lets a rider without a club start one. Off, only the operator creates clubs. |

An admin can change the first, second and fourth in the app (*Admin, Settings*); a value saved there wins over the environment.

## What your server talks to

Nothing is sent to the Velomine project by default.

| What | Default | Setting |
|------|---------|---------|
| Map tiles, loaded by each member's browser or phone | OpenStreetMap | `VELOMINE__MAP__TILEURL` |
| Error reports, traces and logs | Off | `VELOMINE__TELEMETRY__*` and the standard `OTEL_EXPORTER_OTLP_*` |
| Email (password reset, notifications) | Off | `VELOMINE__SMTP__*`, see [Email](/docs/email/) |
| Shared parts catalogue: fetch a list, send back new parts | Off; the server keeps its own bundled list | `VELOMINE__CATALOGUE__*` |
| Anonymous feedback form and early-access list on the public site | Off | `VELOMINE__FEEDBACK__ADDRESS` (needs email); `VELOMINE__FEEDBACK__SITEURL` when the site is on another host |
| Single sign-on | Off | `VELOMINE__SSO__*` |
| Wahoo, Hammerhead and Garmin, for the riders who connect them: their activities are fetched from there | Off | `VELOMINE__CONNECTIONS__WAHOO__*`, `VELOMINE__CONNECTIONS__HAMMERHEAD__*`, `VELOMINE__CONNECTIONS__GARMIN__*` |

Telemetry never carries ride or health data, names, email or IP addresses, and each destination is optional. Traces, metrics and logs leave only over OTLP, to any OpenTelemetry backend; error reports go to the DSN of any compatible error-tracking service.

## Single sign-on

Any OpenID Connect provider works. It is on when `VELOMINE__SSO__AUTHORITY` is set. In the provider, register `https://<your host>/signin-oidc` for the web client and `com.velomine.app:/sso-callback` for the phone. `VELOMINE__SSO__CLIENTID` (and `CLIENTSECRET`, if the provider needs one) is for the web client; `VELOMINE__SSO__APPCLIENTID` is the phone's public client, with no secret. Like email, these are environment only.

## Connected services

A rider can connect Wahoo, Hammerhead and Garmin in *Profile, Connected services*, and their activities then arrive by themselves. Until you set a service up, the page says it is not available on this server.

For Wahoo, register your own app at [Wahoo](https://cloud-api.wahooligan.com), which reviews apps for production use, and set `VELOMINE__CONNECTIONS__WAHOO__CLIENTID` and `CLIENTSECRET`. Give the app the scopes `user_read`, `workouts_read` and `offline_data`, and the redirect address `https://<your host>/api/v1/connections/wahoo/callback`.

For Hammerhead (Karoo), open a [developer account](https://dashboard.hammerhead.io/partner/signup), create an app with the redirect address `https://<your host>/api/v1/connections/hammerhead/callback`, and set `VELOMINE__CONNECTIONS__HAMMERHEAD__CLIENTID` and `CLIENTSECRET`.

For Garmin, apply to the [Garmin Connect Developer Program](https://developer.garmin.com/gc-developer-program/), create an app with the Activity API and the redirect address `https://<your host>/api/v1/connections/garmin/callback`, and set `VELOMINE__CONNECTIONS__GARMIN__CLIENTID` and `CLIENTSECRET`. Garmin only announces new activities, so the internet must reach your server and older ones do not arrive. Make up a long random word of letters and digits, set it as `VELOMINE__CONNECTIONS__GARMIN__WEBHOOKTOKEN`, and at Garmin give `https://<your host>/api/v1/connections/garmin/webhook/<that word>` as the address for activity files, deregistrations and permission changes.

From Wahoo and Hammerhead, the server looks for new activities every hour. If the internet can reach it, set the webhook address to `https://<your host>/api/v1/connections/wahoo/webhook` at Wahoo and its token as `VELOMINE__CONNECTIONS__WAHOO__WEBHOOKTOKEN`: new activities then arrive in a minute or two. For Hammerhead, the address is `https://<your host>/api/v1/connections/hammerhead/webhook` and its webhook secret goes in `VELOMINE__CONNECTIONS__HAMMERHEAD__WEBHOOKTOKEN`.

**You are responsible for this data.** Each service gives you access under its own developer agreement, and your members' data is yours to protect. Before you set one up:

- Read its agreement: [Wahoo](https://www.wahoofitness.com/wahoo-api-agreement), [Hammerhead](https://support.hammerhead.io/hc/en-us/articles/42738760915099-API-Licence-Document), [Garmin](https://developerportal.garmin.com/sites/default/files/Garmin%20Connect%20Developer%20Program%20Agreement.pdf). They cover consent, sharing, deletion, showing the service's name, and telling the service about a data breach within 24 hours (Wahoo and Garmin).
- Say in your own privacy notice which services your members can connect, what arrives, and how to stop it.
- Disconnecting keeps the activities already imported. If an agreement or a member asks for them to go, they are deleted in the app like any other activity.
