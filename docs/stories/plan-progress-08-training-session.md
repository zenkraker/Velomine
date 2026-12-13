---
title: Plan › Training shows the goals, the values and this week, and a session shows its shape
milestone: 0.3.0
area: training
status: ready
value: rider
effort: 3 days
risk: medium  # replaces the training page and the setup page; Auto stays behind the server's switch
---

Blocked by: 04, 07

## Story

As a rider, I want one Training page that tells me how I am doing on my goals and what to do this week, in Manual or
Auto, and a session page that tells me the shape of the ride, so that I can plan without four places to look.

## Design (Stitch, source of truth)

Project `16539697852826241870`, `stitch-v2` MCP:

- Plan — Training (Web/App) `screens/plan-training-rework-rider-b-web/…`, `…-app/…`
- Plan — Training · First visit (rework, Web/App) `screens/plan-training-rework-first-visit-web/…`, `…-app/…`
- Plan — Training · Manual only (rework, Web) `screens/plan-training-rework-server-off-web/…`, (App)
  `screens/plan-training-rework-manual-only-app/…`
- Plan — Training · Auto setup (Web/App) `screens/plan-training-rework-auto-setup-web/…`, `…-app/…`
- Plan — Session · Long ride (rework, Web/App) `screens/plan-session-rework-rider-b-web/…`, `…-app/…`

## Acceptance criteria

- [ ] A Manual | Auto switch in the title row; the Auto segment carries an "Experimental" badge. With auto training
      off on the server there is no switch and the page is Manual only.
- [ ] KPI strip: one 0–100% gauge tile per long-term goal ("Best 20 min · 262 → 300 W · 53%"; without a target its
      trend and *Set a target*), and one Events tile when an event is a goal ("Granfondo Bergamo · preparation 64% ·
      36 days", "+N more"), opening Events. Gauges use `GoalGauge`.
- [ ] Your values: each value with its period ("This week 3 h 40 of 6 h 30"). Manual: *Edit values* opens the "Your
      values" sheet (time, distance, climbing, rides per week, month or year; today's `analytics.goals`). Auto: weekly
      values are read-only ("set by your plan"). The word is "value", never "target".
- [ ] Manual: one kind hint at a time, and for a prepared event a one-tap suggestion ("aim for about 7 h a week with
      one ride over 4 h · Use").
- [ ] Auto: what the week is built for, Today, This week's sessions with *Make today easy*, ridden sessions with their
      ride ("Strong and steady · Bergamo foothills · 54.2 km · 840 m"), What the plan used with a link to My
      Condition. The ⋯ menu has *Change days* and *Switch to manual* (confirmed: "Your plan for this week and later
      goes. Your past sessions stay.").
- [ ] Switching to Auto opens, every time, the dialog "Auto training is experimental" with the two sentences of the
      design, *I understand* and a quiet *Cancel*, calm (no red, no icon, no checkbox).
- [ ] Auto setup: after *I understand*, the page stays and one card "Two things for your plan" asks for hours a week
      (3, 4, 6, 8 or typed) and riding days as chips with the long-ride day among them; *Build my plan*, *Cancel*
      goes back to Manual. The old setup page and the "Auto training is off" landing are removed.
- [ ] First visit and Manual only states as designed. *Goals →* and *Events →* at the foot.
- [ ] The session page: time, "About 85 km · 1,400 m climbing", effort as the only target (power, heart rate or
      words), never a speed or a route, the flat-area line when the session has one, What the plan used with *My
      Condition →*. No main action.
- [ ] `TrainingViewModel`/`TrainingState` and the session's own pair; every string in both ARB files; widget tests
      against the real server for Manual, Auto, the dialog, the setup and the session page.

## Out of scope

- The Goals and Events settings pages (09).

## Open questions

- None.

## Notes
