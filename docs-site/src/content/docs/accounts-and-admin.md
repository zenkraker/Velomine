---
title: Accounts and admin
description: Signing in, your profile and security, the supporter licence, feedback and the server's admin pages.
---

## Signing in

**Find it:** the sign-in page; on the phone, the first screen asks for your **server address** (the web app skips it).

- **Sign up:** *Create an account*. Afterwards you see *Your account is ready*, or that an admin has to approve it, or an email link to confirm.
- **Sign in:** email and password, or single sign-on when the server offers it. An account with two-factor asks for a 6-digit code on a second step.
- **Forgot password:** *Reset your password* on the sign-in page. It never says whether the address has an account.
- **Confirm your email:** the link in the sign-up email; an expired link offers *Send a new link*.

## Your profile

**Find it:** Profile (the sidebar's foot, or the phone's header).

Profile collects your preferences and account in cards, and opens with a **Workshop** row (every bike you ride and what it needs). Each field saves when you leave it, and each choice in Preferences saves the moment you make it. Its `⋯` menu holds *Admin* (server admins), *Send feedback*, *Sign out* and *Delete my account*. Your numbers (FTP, weight, year of birth, heart rates) and zones are on **Plan › My Condition**, see below.

- **Preferences:** name, time zone, first day of the week, language (English or Italian), units, **Color theme** (Volt, Road, Gravel or MTB) and **Appearance** (Day, Night or *Follow this device*). The color theme and appearance are kept on this device, not on your account.
- **Privacy & sharing:** *Activity privacy* ([Privacy and sharing](/docs/privacy-and-sharing/#hiding-places)), on the hosted service *Allow health data* or *Withdraw health data consent*, and, in a club, what you share with its coaches, *Who looked* and *Withdraw wellbeing consent* ([Privacy and sharing](/docs/privacy-and-sharing/#what-you-share)).
- **Notifications:** which emails you get: *Account and club emails*, *Activity and gear emails*, or none.
- **Account & data:** the supporter licence where the server offers it (see below), change password, two-factor sign-in, *Connected services* ([From a connected service](/docs/getting-rides-in/#from-a-connected-service)), two separate opt-ins for crash reports and usage data (they never carry activities or health data), and *Download my data*.

### My Condition

**Find it:** Plan › My Condition.

Every number Velomine uses, each field saving when you leave it: **Heart** (maximum and threshold heart rate), **Body** (weight and year of birth), **Power** (FTP with its *History*, and critical power) and **Zones** (custom power and heart-rate limits, with *Back to automatic*). Each number says where it came from: typed by you, measured on an activity, or estimated. When your activities show a new value, the card offers to use it.

## Sign-in and security

- **Profile › Account & data › Two-factor sign-in:** off, it shows a setup key and a code field; on, it shows the state, *New recovery codes* and *Turn off*. Both need your password. Accounts that use single sign-on already have a second step.
- **Lost a phone, or signed in somewhere else?** Change your password: every phone and browser is signed out within an hour.
- **Email** (verification, reset and notifications) needs the operator's setup. See [Email](/docs/configuration/#email).

## Supporter

**Find it:** Profile › Account & data › *Become a supporter*, where the server offers it.

An optional licence funds the project and unlocks nothing. Activate it with your key and a short celebration plays once. The card shows your number and date, a switch to hide the badge, and *Play the celebration again*.

## Feedback

**Find it:** Profile › `⋯` › *Send feedback*.

A short form that goes to the project.

## Admin

**Find it:** Profile › `⋯` › Admin (server admins only), in four tabs.

- **Overview:** the state of the server.
- **Accounts:** search, accounts waiting for approval first, then every account with its roles, newest first, 50 at a time with *Load more*. Each row's menu: *Change roles*, *Lock account* or *Unlock account*, *Reset password* (a one-time link), *Reset two-factor sign-in*, *Delete account* (confirmed).
- **Clubs:** *Create club* (owner's email, name). Each club shows Active, Inactive or Plan ended, its owner, members against the plan, paid-until date and join code. The `⋯` menu has *Edit plan*, *Change owner* and *Deactivate club* or *Activate club*. Clubs come newest first, 50 at a time. An inactive club keeps its members and activities; nobody can join it until it is turned back on.
- **Settings:** sign-up switches (with *Save*), the email and single-sign-on settings that only environment variables can set (shown read-only, with a test email), and the status of the shared parts catalogue.

The server admin also moderates routes shared with everyone: Routes › *Reported routes*. See [Routes](/docs/routes/#reporting-and-moderation). Every setting is in [Configuration](/docs/configuration/).

## The demo

A public demo shares its accounts between visitors, so it switches off what could lock someone out or remove what another visitor made: passwords, two-factor, deleting an account, turning auto training off, changing who can see a route, and hiding one. Connecting a service is off too.
