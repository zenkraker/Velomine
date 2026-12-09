# ConditionPage

My Condition, a page of **Plan** (caption "Plan", title "My Condition", subtitle "Your physiology, heart-rate zones, and auto-training setup."). Route `/condition`; the same `ProfileScreen` as Profile with `condition: true`, so every field saves itself, with the same source notes, the same zones sheet and the same save queue.

**What moved here from Profile (three cards):**
1. **Metrics**: FTP, weight, maximum and threshold heart rate, each with the line saying where the number came from (typed, estimated from age, measured on a ride).
2. **Zones**: the zones in use, the Edit sheet and "back to automatic".
3. **Training setup**: "How I ride" (the rider-mode row and sheet) and the Auto training (experimental) switch with its feedback link, shown only where the operator allows auto training.

**What stayed on Profile:** the Workshop row, name and year of birth, preferences (time zone, weeks start on, language, units), activity privacy, notifications, the telemetry choice, supporter, change password, two-factor, download my data and the account menu with delete.

**Do**
- Reach it from the Plan group: the sidebar's Plan section, the rail's Plan item, the phone's title menu (`planSwitcher`) and the pill's Plan item.
- Keep the field keys (`profile-ftp`, `profile-weight`, `profile-max-hr`, `profile-threshold-hr`), the source-note keys and the zone sheet keys.

**Don't**
- Add a menu or a Save button: the page edits what exists.

**Kit check:** compared against the kit's My Condition HTML (web and app, Night and Light) for its cards and strings; the kit's heart-rate rows say "Leave empty to estimate." and "Estimated from your age" as the app's source notes do.

**Flutter:** `ProfileScreen(condition: true)` in `features/profile/profile_screen.dart`; the Plan pages are listed in `features/plan/plan_pages.dart`.
