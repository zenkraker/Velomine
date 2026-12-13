---
title: Anonymous diagnostics switch, off by default
milestone: 0.4.0
area: app
status: draft
value: owner
effort: 2 days
risk: medium  # a client error reporter is a new dependency and health-adjacent data must never leave
---

## Story

As a rider, I want to choose to send crash reports from the app, so that I can help fix problems without sending anything I recorded. Stitch draws the switch on Profile: "Anonymous diagnostics · Help improve Velomine with crash reports. Nothing you record is included."

## Acceptance criteria

- [ ] Profile has the switch, off until the rider turns it on; the choice is kept on the device.
- [ ] While it is off, the app sends nothing. While it is on, it sends crash reports only, to the address the server gives (`VELOMINE__TELEMETRY__ERRORS__DSN` or a client DSN beside it), through the same redaction as the server: no ride or health data, names, emails, IPs, tokens, routes with ids or query strings.
- [ ] The wording leaves out "usage data": the app collects none.
- [ ] Both ARB files; tests that nothing is sent while off and that a report is redacted.

## Out of scope

- Usage analytics.

## Open questions

- Which client to send reports with: a hand-written OTLP or envelope sender, or an SDK. An SDK is a dependency and needs the owner's approval first (AGENTS.md, Dependencies).
- Does the privacy notice need a line for it? (GDPR decisions: sole trader controller.)
