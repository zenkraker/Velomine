# ResetPasswordPage

Choose a new password, from the emailed link. Route `/reset-password`, `features/auth/reset_password_screen.dart`.

- Eyebrow, title, sentence, new password (with its rule under it) and confirmation, each with Show/Hide; a failure is a banner (a rate limit in `signal`); done is an `accent` banner with a check. Update password is the pill of the action row (busy: "Updating…").
