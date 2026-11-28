---
title: A route is mine first, and I choose who else sees it
milestone: 0.3.0
area: routes
status: draft
value: rider
effort: 5 days
risk: high  # moves a club-scoped table to three audiences, one of them wider than the club; a privacy and isolation change
---

## Story

As a rider, I want to keep routes of my own without a club, and share each one with only me, my club or everyone on this server, so a route is a thing I own and not a club's property. Only a rider shares a route; a club never does.

## Acceptance criteria

- [ ] A rider with no club can add a route (from an activity or a GPX file) and see it under My routes; `GET /rides/{id}/route-draft`, `POST /routes/gpx-draft` and route creation no longer answer 404 for lack of a club.
- [ ] Each route has an audience: only me (the default), my club, or everyone on this server; the owner can change or withdraw it at any time, and withdrawing keeps the route with its owner.
- [ ] A route shared with my club is visible to members of that club only; a test proves a member of another club cannot list or open it, as `AGENTS.md` requires for club data.
- [ ] A route shared with everyone is visible to every signed-in rider of the same server and to nobody outside it; a route shared with only me is visible to nobody else, including club admins and coaches.
- [ ] Whoever sees a shared route sees its owner's display name, never an email address.
- [ ] A route made from an activity still goes through the one privacy function, so privacy zones and start and end trimming apply before it is stored.
- [ ] A rider opening a route that someone shared is not written to the sharing view log: a shared route is public to its audience, and the log stays for coach and club views of a member's own data. A test proves no row is added.
- [ ] The migration is additive and backward-compatible for one release; existing club-shared routes keep working as "my club" routes.
- [ ] The data export and the account-deletion cascade cover the audience column; deleting the account removes the owner's shared routes from other riders' views.
- [ ] `DemoLock.Refused` covers any new endpoint that would let one demo visitor remove another's route.
- [ ] `docs/design/values.md` and `docs/architecture.md` say a route can be shared beyond the club, with the three audiences.

## Out of scope

- Reporting and hiding (`routes-moderation`).
- Searching by map or by feel (`route-profile` and the search stories).

## Open questions

- None. (Answered 28 Nov by the owner: opening a shared route is not logged.)
