---
title: Accounts and admin
description: Your profile and security, the supporter licence, and the server's admin pages.
---

## Your profile

**Profile** holds your numbers, preferences and account in cards. Athlete fields (FTP, weight, maximum and threshold heart rate) say where each value came from: typed by you, measured on an activity, or estimated. Each field saves when you leave it. Preferences (language, units, time zone, first day of the week, notifications) save the moment you choose.

- **Zones:** custom limits for power and heart rate, with *Back to automatic*.
- **How I ride:** your rider mode.
- **Auto training (experimental):** a switch. Turning it on opens the training setup; turning it off removes this week's plan and later, and keeps your past sessions.
- **Your data:** export everything, original files included, or delete your account with your password.

## Sign-in and security

- **Two-factor sign-in:** optional, with recovery codes.
- **Single sign-on:** when the operator sets it up.
- **Devices and sessions:** every signed-in device is listed; sign one out, or all the others.
- **Email:** verification and password reset need the operator's email setup. See [Email](/docs/email/).

## Supporter

An optional licence funds the project and unlocks nothing. Activate it from Profile; the supporter card can hide the badge.

## Admin

A server admin sees **Admin** in the account menu, in four tabs:

- **Overview:** the state of the server.
- **Accounts:** search, approve accounts waiting for approval, change roles, lock or unlock, reset a password with a one-time link, reset two-factor, delete.
- **Clubs:** create a club, edit its plan (room for, paid until), change its owner, activate or deactivate it. An inactive club keeps its members and activities; nobody can join it until it is turned back on.
- **Settings:** sign-up switches, the email and single-sign-on settings that only environment variables can set (shown read-only, with a test email), and the status of the shared parts catalogue.

The server admin also moderates routes shared with everyone. See [Routes](/docs/routes/). Every setting is in [Configuration](/docs/configuration/).

## The demo

A public demo may share its accounts between visitors, so it switches off what could lock someone out or remove what another visitor made: passwords, two-factor, deleting an account, turning auto training off, and changing who can see a route or hiding it.
