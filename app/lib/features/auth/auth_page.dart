import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/widgets/bottom_action_bar.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/session.dart' show AuthProblem;

/// The frame every signed-out screen shares: the wordmark as a hero, the step's name, one sentence
/// about it, then one column at the design's 440 px, centred in the page, a back arrow where there is a
/// way back, and the step's one primary button, pinned at the bottom.
///
/// The box is the design: a left-aligned 440 column on the canvas, the wordmark `brand` 26/28 in ink, the title `page-title`.
///
/// There is no shell here, so the page asks for the header itself (`showOnPhone`): it only holds the
/// back arrow, because the wordmark is the page's title.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    this.title,
    this.caption,
    this.help,
    this.onBack,
    this.primaryLabel,
    this.primaryKey,
    this.onPrimary,
    this.primaryBusy = false,
    this.primaryBusyLabel,
    required this.children,
  });

  /// The name of the step. Sign-in leaves it empty: the wordmark is its title.
  final String? title;

  /// The page this step belongs to, as a small caption above the title: "Password help" above "Reset
  /// your password".
  final String? caption;

  /// One sentence on what the step is for, under the title.
  final String? help;

  /// Where the back arrow goes when leaving means going somewhere, not popping.
  final VoidCallback? onBack;

  /// The step's primary button: its text, its key, what it does and whether it is working. Without a
  /// label the step has none.
  final String? primaryLabel;
  final Key? primaryKey;
  final VoidCallback? onPrimary;
  final bool primaryBusy;

  /// What the button says while it works ("Signing in…"), after its spinner.
  final String? primaryBusyLabel;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    // The step's button is pinned under the content at every width, so it is always the last thing under
    // the fields however tall the window is, and on a phone it stays above the keyboard.
    final button = primaryLabel == null
        ? null
        : FilledButton(
            key: primaryKey,
            // Busy is the volt at 60 % with its spinner and a gerund; a button that is only off keeps the
            // theme's track fill (`Busy & disabled button states` in the kit).
            style: primaryBusy
                ? FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      AppBottomBar.buttonHeight,
                    ),
                    disabledBackgroundColor: VelomineColors.of(context).accent
                        .withValues(alpha: 0.6),
                    disabledForegroundColor: VelomineColors.of(context)
                        .onAccent,
                  )
                : FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      AppBottomBar.buttonHeight,
                    ),
                  ),
            onPressed: primaryBusy ? null : onPrimary,
            child: primaryBusy
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.sm,
                    children: [
                      const SizedBox.square(
                        dimension: AppBottomBar.busyIndicator,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      if (primaryBusyLabel case final label?) Text(label),
                    ],
                  )
                : Text(primaryLabel!),
          );
    final night = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // The photo behind every signed-out screen, under the canvas at 65 % (Night) or 70 % (Day). It is
          // decoration, so a screen reader skips it.
          ExcludeSemantics(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  night
                      ? 'assets/images/auth_backdrop_dark.jpg'
                      : 'assets/images/auth_backdrop_light.jpg',
                  fit: BoxFit.cover,
                ),
                ColoredBox(
                  color: scheme.surface.withValues(
                    alpha: night ? AppAuth.shadeNight : AppAuth.shadeDay,
                  ),
                ),
              ],
            ),
          ),
          // The page paints no ground of its own here, so the photo shows through it.
          Theme(
            data: Theme.of(context)
                .copyWith(scaffoldBackgroundColor: Colors.transparent),
            child: SafeArea(
              bottom: false,
              child: PageHeaderScope(
                showOnPhone: true,
                // 440 wide, as the design's `.vm-auth` draws it. The box is top-aligned: PageScaffold has no
                // option to centre in the viewport, and a guessed min-height pushed the last row under the
                // pinned button on the two-factor step (measured by its own test).
                child: PageScaffold(
                  maxWidth: AppAuth.width,
                  onBack: onBack,
                  bottomAction: button == null
                      ? null
                      : BottomActionBar(maxWidth: AppAuth.width, child: button),
                  children: [
                    Text(
                      'Velomine',
                      semanticsLabel: title == null ? 'Velomine' : null,
                      style: VelomineText.of(context).brand,
                    ),
                    if (caption case final caption?)
                      Text(
                        caption,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    if (title case final title?)
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style:
                              MediaQuery.sizeOf(context).width <
                                  AppBreakpoint.compactWidth
                              ? VelomineText.of(context).pageTitleMobile
                              : text.headlineLarge,
                        ),
                      ),
                    if (help case final help?)
                      Text(
                        help,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Which colour a banner speaks in: the kit's failure (`danger`), a thing to wait for (`warning`), a
/// rate limit (`signal`), an outcome that went well (`accent`) and a plain notice (`muted`).
enum AuthTone { danger, warning, signal, accent, muted }

/// The one banner of the signed-out screens (`Failure messages` and `Create-account outcomes` in the kit): an
/// 18 icon and a caption on the raised fill, in the tone's colour, with an optional action at the end. No
/// outline. Announced to a screen reader when it appears.
class AuthBanner extends StatelessWidget {
  const AuthBanner({
    super.key,
    required this.message,
    this.tone = AuthTone.danger,
    this.icon = Icons.error_outline,
    this.action,
    this.ground,
  });

  final String message;
  final AuthTone tone;
  final IconData icon;

  /// A link or small button at the end of the row, such as Resend or Retry.
  final Widget? action;

  /// The fill; the raised card colour unless a banner has its own, as the session retry has.
  final Color? ground;

  @override
  Widget build(BuildContext context) {
    final colors = VelomineColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = switch (tone) {
      AuthTone.danger => scheme.error,
      AuthTone.warning => colors.warning,
      AuthTone.signal => colors.signal,
      AuthTone.accent => colors.accentStrong,
      AuthTone.muted => scheme.onSurfaceVariant,
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ground ?? colors.cardRaised,
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              ExcludeSemantics(
                child: Icon(icon, size: AppLoading.errorIcon, color: color),
              ),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: color),
                ),
              ),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}

/// What a signed-out form says when the attempt did not work: one banner, next to the button that
/// failed, so the member does not go looking for it.
class AuthFailure extends StatelessWidget {
  const AuthFailure({
    super.key,
    required this.keyName,
    required this.message,
    this.tone = AuthTone.danger,
    this.icon = Icons.error_outline,
  });

  /// A failure the sign-in or register call came back with: its tone and glyph as the kit draws them
  /// (a lockout is a lock, "waiting for approval" an hourglass).
  AuthFailure.problem({
    super.key,
    required this.keyName,
    required this.message,
    required AuthProblem problem,
  }) : tone = switch (problem) {
         AuthProblem.notApproved ||
         AuthProblem.emailNotConfirmed => AuthTone.warning,
         _ => AuthTone.danger,
       },
       icon = switch (problem) {
         AuthProblem.lockedOut => Icons.lock_outline,
         AuthProblem.notApproved => Icons.hourglass_top,
         AuthProblem.emailNotConfirmed => Icons.mark_email_unread_outlined,
         AuthProblem.signUpClosed => Icons.block,
         AuthProblem.emailTaken => Icons.person_off_outlined,
         _ => Icons.error_outline,
       };

  /// The part of the screen that failed, by its [Key]'s value, so a test can still find it.
  final String keyName;
  final String message;
  final AuthTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      AuthBanner(key: Key(keyName), message: message, tone: tone, icon: icon);
}

/// The sign-in screen's "Session couldn't be restored" banner with its Retry (`SESSION_RETRY` in the kit).
class AuthSessionRetry extends StatelessWidget {
  const AuthSessionRetry({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = VelomineColors.of(context);
    return AuthBanner(
      message: message,
      tone: AuthTone.signal,
      icon: Icons.sync_problem,
      ground: colors.signalSoft,
      action: TextButton(
        key: const Key('retry-session'),
        style: TextButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
          foregroundColor: Theme.of(context).colorScheme.onSurface,
        ),
        onPressed: onRetry,
        child: Text(context.l10n.tryAgain),
      ),
    );
  }
}

/// A text link of a signed-out screen (Back to sign in, Create an account, Change): at the start of the
/// column, in the strong accent, at least 48 high.
class AuthLink extends StatelessWidget {
  const AuthLink({
    super.key,
    this.buttonKey,
    required this.label,
    required this.onPressed,
  });

  /// The key of the button itself, where a test taps.
  final Key? buttonKey;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton(key: buttonKey, onPressed: onPressed, child: Text(label)),
  );
}

/// The word "or" between a form and another way in, such as single sign-on.
class AuthOr extends StatelessWidget {
  const AuthOr({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rule = Expanded(child: Divider(color: scheme.outlineVariant));
    return Row(
      spacing: AppSpacing.md,
      children: [
        rule,
        Text(
          context.l10n.authOr,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        rule,
      ],
    );
  }
}
