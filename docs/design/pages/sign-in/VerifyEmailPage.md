# VerifyEmailPage

Confirm your email: the link from the sign-up email. Route `/verify-email`, `features/auth/verify_email_screen.dart`. While it checks: "Confirming your address…"; an expired link offers Send a new link.

- Eyebrow "Account status", title, then one banner for what happened (confirmed `accent`, invalid link `danger`, a new link sent `muted`) with Send a new link as the pill and Back to sign in as the link under an invalid link; Continue to sign in once confirmed.
