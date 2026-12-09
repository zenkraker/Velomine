# GoalsPage

Goals as a main destination: it answers "Am I hitting my goals?" with one GoalGauge card per goal and Add goal as the page's one main action.

**The consumer provides** the rider's goals with their progress.

**Layout**
- Title row: `page-title` and the filled Add goal button. Adding opens a form sheet.
- One sentence under the title that sums up the goals ("Three goals running. One reached this month.").
- A grid of goal cards: three per row from 1200 dp, two from 600 dp, one on a phone. Running goals first, then reached ones.
- No goals yet: the empty state with a sentence and the same Add goal button.
- The rider's events (races, sportives) belong here too, as the targets the goals lead to: a "Next event" card above the goals with the days to go. The Progress overview links here from its Next event card.

The sidebar and the nav pill are the same as on every page, with Goals current. The preview shows the content area only.

- **Kit check (Goals, Stitch web and app, dark and light):** the page already follows the kit: one goal per card with its name, the `⋯` menu (Edit goal, Delete goal in danger, confirmed), the half-circle `GoalGauge` with the percentage, "x of y · n %" and what is left. Add goal is the header's one action. The kit's "Plan" caption above the title is not drawn: the app has no Plan group, Goals is a destination of its own. Light differs from dark only in tokens (the menu panel's shadow colour).

## Kit check (Plan group)

Goals is a page of Plan: caption "Plan" above the title, and on a phone the title is the Plan switcher.
