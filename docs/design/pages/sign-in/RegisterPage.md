# RegisterPage

Create an account. Route `/register`, `features/auth/register_screen.dart`. After it: "Your account is ready", or that an admin has to approve it, or the email link to confirm.

- Eyebrow "New account", title, sentence, name, email, password with its rule under it, the failure banner, then "Already have an account" at the start of the action row; Create account is the pill at its end (busy: "Creating…"). After sending: one banner per outcome - ready (`accent`, check), waiting for approval (`warning`, hourglass), check your email (`muted`, envelope) with Resend at the end of the banner.
