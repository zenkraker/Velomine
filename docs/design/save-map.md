# How each save is confirmed: a button or the badge, never both

The rule is in `docs/rules/app.md` ("A save is confirmed by a button or by the badge, never both"). The badge is the small green "Saved." in the bottom-right corner (`SavedMarkHost`, driven by `savedMarkViewModelProvider`). A "button" is a `FormSheet` Save, a `BottomActionBar` button, or a confirm button. A Save button is disabled while nothing differs from where the form started, while it saves, and once it has saved. The wellbeing check-in is the exception: an all-neutral answer is a valid one, so its Save is always enabled.

Built from the code on 2026-11-28. Paths are under `app/lib/`.

## 1. Badge only: the change saves itself, no button

| Screen | What changes | Where the badge is raised |
|---|---|---|
| Profile | Name | `features/profile/profile_screen.dart` (`_showSaved`) |
| My Condition | FTP, critical power and W′, weight, year of birth; max and threshold heart rate; using or dismissing a suggestion | `features/plan/my_condition_view_model.dart` |
| Profile | Time zone, first day of the week, the 3 email switches | `profile_screen.dart` (`_savePreference`) |
| Profile | Units, language | `core/units.dart`, `core/language_choice.dart` |
| Profile | Crash reports and usage data switches | `features/profile/profile_view_model.dart` (`setTelemetry`) |
| Ride privacy | Start and end trim | `features/privacy/privacy_screen.dart` |
| Admin settings | Sign-up, approval, club creation switches | `features/admin/settings_tab.dart` |
| Ride | Effort rating (RPE) and notes | `features/rides/detail/ride_feel_card.dart` |
| Ride | Bike picker (tap in a sheet) | `features/rides/detail/ride_detail_view_model.dart` (`setBike`) |
| Supporter | Hide my supporter badge | `features/supporter/supporter_view_model.dart` |
| Sharing | The sharing switches | `features/sharing/sharing_view_model.dart` |
| Bikes | Make default; archive or restore; pause a reminder | `features/bikes/bikes_view_models.dart` |
| Routes | Share a route; withdraw it from the library | `features/routes/routes_view_model.dart` |
| Training › Events | Prepare for this event, on a card | `features/training/events_view_model.dart` (`setPrepare`) |
| Training | Make today easy, back to the plan, move a session, skip a session or the rest of the week | `features/training/training_view_model.dart` (`_change`) |
| Notifications | Mark one read; mark all read | `features/notifications/notifications_view_model.dart` |

## 2. Button only: a form with its own Save, disabled until something changes

| Screen | Form (button key) |
|---|---|
| My Condition | Zone limits (`zones-save`) |
| Ride privacy | Saved place (`privacy-zone-save`) |
| Ride | Title and description (`ride-text-save`); ride type (`ride-type-save`) |
| Routes | Edit a route (`save-route-edit`); add a route to the library (`save-route`) |
| Calendar | Plan a ride (`save-ride`) |
| Club | Club location picker; discoverable switch (`club-discoverable-save`); a member's role (`member-role-save`) |
| Bikes | Bike (`bike-save`); part (`part-save`); reminder (`reminder-save`); service entry (`entry-save`); template (`template-save`) |
| Training › Goals | Goal target (`goal-target-save`); the goals read from a sentence (`goals-add`) |
| Training › Events | Event (`event-save`) |
| Progress | Wellbeing check-in (`wellbeing-save`) |
| Admin | Roles (`roles-save`); club (`save-club`); club owner (`save-owner`); club plan (`save-plan`) |

## 3. Button only: a confirmation or an action, nothing to compare

| Screen | Action | Why |
|---|---|---|
| Profile | Change password, delete account, two-factor | Confirmed account actions |
| Profile | Turn auto training off, zones reset confirm | Confirmed destructive step |
| Sign-in and setup | Server address, forgot password, reset password | Not an edit, or before sign-in |
| Club | Join, start a club, send a join request, leave, new join code | Membership actions |
| Calendar | Cancel a ride, the calendar address | Destructive, or a secret shown once |
| Bikes | Mark a reminder done; apply a template; all deletes | Actions, not edits |
| Training | Plan setup, turn the plan off | Plan actions |
| Supporter | Activate a licence | Activation flow |
| Ride | Delete, accept or dismiss a suggestion, answer a training question | Actions, not edits |

## 4. Neither: nothing to confirm

Phone-only preferences (theme, recording settings, home location, solo-hint dismissal), and filters or ranges that are never saved.

## Open calls

- Skipping a session has a Save-like button in its sheet and also raises the badge; the owner asked for both, which breaks "button or badge, never both" for that one action.
