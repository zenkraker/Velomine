# Sidebar

The navigation from 1200 dp: the wordmark, the main destinations, and the privacy note, Profile and the foot's controls.

**Recorded choice (design first):** there is **no Settings entry**. No route answers `/settings`, and every setting already has a page of its own — language, units and time zone in [ProfilePage](../profile/ProfilePage.md), then privacy, devices and sessions, two-factor and supporter — so a Settings entry would be a destination with nowhere to go. The foot ends on the privacy note, Profile, and one row of controls: the **theme choice** and the **notifications bell** with its unread count. The account icon is gone from the foot (the kit's goes to sign-in, and ours would only repeat the Profile row), so Profile is the one row for the account and is selected on `/profile` and `/bikes`. The theme is a button, not a destination: it changes the theme in place. (Today's code has the same three, so this page and the code agree; the story's S13 is about the old page.)

**The consumer provides** the destinations and the current route: Activities ▾ (Next, Logbook), Routes (one page: the Map | List toggle with the Source, Surface and Sort dropdowns), Plan ▾ (Training, unless the operator turned auto training off; Goals; My Condition; Athletes, only for a club's coach), Progress ▾ (Overview, Fitness, Power, Totals, Wellbeing), Workshop (one page: the rider's bikes, their parts, service log and reminders; *Officina* in Italian) and the member's club ▾ (Members, Club activities, Sharing), in this order. A section holding the current page opens by itself. The words are those of `GLOSSARY.md`.

**Do**
- The wordmark is `VelomineLogo`: the 21×20 mark before "elomine" in the `brand` token (Afacad Flux 500, 26/28; `VelomineText.brand`), not a copy of a Material heading. Every destination is at least 48 high (the kit sheet draws 44; the 48 rule wins) with `space-sm` between icon and label.
- A section holding the current page shows its icon in `accent-strong`; only the page itself sits on the ground.
- The current page sits on `accent-soft` in `on-accent-soft`, semibold. Hover is `card-raised`.
- Sections with pages open and close with a chevron; their pages are indented under the section's icon. A destination with one page (Routes, Workshop) is a plain link. Kit check: the kit's sidebar lists Activities, Routes, Plan, Progress and Club and no Workshop (its Profile opens it); the app keeps the Workshop as its own item between Progress and the club so the web loses no way in, and Profile has the same row. Open for the owner: drop the sidebar item to follow the kit.
- The club section is last and is named after the member's club; without a club it reads "Club" and opens the join page. Routes is visible to a rider with no club.
- (Phone) The page header carries the bell and the account after the page's own buttons on every page; see [Controls](../controls/Controls.md), header order.
- The foot's row holds `ThemeChoiceButton` and the notifications bell (the same button the phone header shows, with the unread count), in that order, after Profile.
- There is no account menu: Admin (server admin), Send feedback and Sign out are in Profile's `⋯`; Sign out is the last entry and the only destructive one. The rail and the phone header keep an account button that opens Profile.
- The same destinations, in the same order, are the phone's nav pill (`NavPill.md`); one list in `home_shell.dart` builds both, and a test compares them.

**Don't**
- Add a destination beyond these, or put a destructive action here: Sign out lives in the account menu at the foot of the sidebar.
- Add a Settings entry until there is a page it opens.
- Show counts or badges except unread notifications.

**Open question for the owner:** the story asks whether the foot gains a Settings entry or the theme control moves into the account menu; this page decides neither — the theme stays a button in the foot row, and no Settings page exists to link to.

**Flutter:** one widget for the expanded rail in `home_shell.dart` (`NavSidebar`, `_PrivacyNote`, `_AccountMenu`); from 600 to 1199 dp the destinations show as a collapsed rail of icons with labels, and on a phone as the nav pill.
