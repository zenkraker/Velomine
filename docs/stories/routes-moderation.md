---
title: A shared route that is a problem can be reported and hidden
milestone: 0.3.0
area: routes
status: draft
value: club
effort: 3 days
risk: medium  # the first place a rider's content is judged by someone else
---

Blocked by: `routes-personal`.

## Story

As a rider, I want to report a shared route that is wrong or unwelcome, and as an admin I want to hide it from the people I look after, so a wider audience does not mean no control.

## Acceptance criteria

- [ ] Any signed-in rider can report a route they can see, with a short reason; reporting twice by the same rider changes nothing.
- [ ] A route shared with a club can be hidden from the club by that club's admin; a route shared with everyone can be hidden from search by the server's admin; an admin of one club cannot hide or see another club's report.
- [ ] Hiding never deletes the route: its owner still has it and sees that it is hidden and by whom (club or server).
- [ ] The owner gets a notification when their route is hidden, and when it is shown again.
- [ ] A hidden route is absent from lists, the map and search for everyone but its owner, and cannot be opened by address.
- [ ] A report's text is never logged; the log names the route template and ids only.
- [ ] Tests prove each moderator reaches only their own scope.

## Out of scope

- Automatic detection, appeals, banning a rider.

## Open questions

- None.
