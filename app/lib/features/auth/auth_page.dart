import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/session.dart' show AuthProblem;
import 'auth_state.dart' show ResendProblem;

/// The frame every signed-out screen shares (Stitch `Auth` screens): the wordmark centred above a left-aligned
/// header (an optional caption, the step's name, one sentence), then one card at the design's 440 px, centred in
/// the page over the photo. The card holds the fields, then one row with the step's text link at the start and its
/// primary button at the end, then whatever [trailing] adds (the "or" and single sign-on).
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    this.title,
    this.caption,
    this.help,
    this.link,
    this.primaryLabel,
    this.primaryKey,
    this.onPrimary,
    this.primaryBusy = false,
    this.primaryBusyLabel,
    this.trailing = const [],
    required this.children,
  });

  /// The name of the step.
  final String? title;

  /// The page this step belongs to, as a small caption above the title: "Password help" above "Reset
  /// your password".
  final String? caption;

  /// One sentence on what the step is for, under the title.
  final String? help;

  /// The text link at the start of the action row ([AuthLink]: Back to sign in, Create an account).
  final Widget? link;

  /// The step's primary button: its text, its key, what it does and whether it is working. Without a
  /// label the step has none.
  final String? primaryLabel;
  final Key? primaryKey;
  final VoidCallback? onPrimary;
  final bool primaryBusy;

  /// What the button says while it works ("Signing in…"), after its spinner.
  final String? primaryBusyLabel;

  /// What sits in the card under the action row.
  final List<Widget> trailing;

  /// The card's fields and notices, above the action row.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final colors = VelomineColors.of(context);
    final night = Theme.of(context).brightness == Brightness.dark;
    final phone = MediaQuery.sizeOf(context).width < AppBreakpoint.compactWidth;
    final button = primaryLabel == null
        ? null
        : FilledButton(
            key: primaryKey,
            // Busy is the volt at 60 % with its spinner and a gerund; a button that is only off keeps the
            // theme's track fill (`Busy & disabled button states` in the kit).
            style: primaryBusy
                ? FilledButton.styleFrom(
                    minimumSize: const Size(0, AppBottomBar.buttonHeight),
                    disabledBackgroundColor: colors.accent.withValues(
                      alpha: 0.6,
                    ),
                    disabledForegroundColor: colors.onAccent,
                  )
                : FilledButton.styleFrom(
                    minimumSize: const Size(0, AppBottomBar.buttonHeight),
                  ),
            onPressed: primaryBusy ? null : onPrimary,
            child: primaryBusy
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.sm,
                    children: [
                      const SizedBox.square(
                        dimension: AppBottomBar.busyIndicator,
                        child: CircularProgressIndicator(
                          strokeWidth: AppStroke.line,
                        ),
                      ),
                      if (primaryBusyLabel case final label?) Text(label),
                    ],
                  )
                : Text(primaryLabel!),
          );
    final gap = phone ? AppSpacing.lg : AppSpacing.xl;
    // The kit draws the fields as outlines with the label sitting on the border and the placeholder inside.
    final fieldTheme = InputDecorationTheme(
      filled: false,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      labelStyle: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      floatingLabelStyle: text.bodySmall?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      hintStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      helperStyle: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      errorStyle: text.bodySmall?.copyWith(color: scheme.error),
      border: _fieldBorder(scheme.outlineVariant),
      enabledBorder: _fieldBorder(scheme.outlineVariant),
      focusedBorder: _fieldBorder(colors.accentStrong),
      errorBorder: _fieldBorder(scheme.error),
      focusedErrorBorder: _fieldBorder(scheme.error),
      disabledBorder: _fieldBorder(scheme.outlineVariant),
    );
    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.large),
        boxShadow: floatShadowOf(context),
      ),
      // A Material, not a coloured box, so the switch row's ink has a surface to paint on.
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.large),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Theme(
            data: Theme.of(context).copyWith(inputDecorationTheme: fieldTheme),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [
                ...children,
                if (link != null || button != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Row(
                      spacing: AppSpacing.md,
                      children: [
                        Expanded(child: link ?? const SizedBox.shrink()),
                        ?button,
                      ],
                    ),
                  ),
                ...trailing,
              ],
            ),
          ),
        ),
      ),
    );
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
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: phone
                    ? const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.xl,
                      )
                    : const EdgeInsets.all(AppSpacing.xxl),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight:
                        box.maxHeight -
                        (phone ? 2 * AppSpacing.xl : 2 * AppSpacing.xxl),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppAuth.width,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: gap,
                        children: [
                          Text(
                            'Velomine',
                            textAlign: TextAlign.center,
                            semanticsLabel: title == null ? 'Velomine' : null,
                            // The kit sets the wordmark in the brand face at the page-title size.
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: AppSpacing.xs,
                            children: [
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
                                    style: VelomineText.of(context).stat,
                                  ),
                                ),
                              if (help case final help?)
                                Text(
                                  help,
                                  style: text.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                          card,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.medium),
    borderSide: BorderSide(color: color),
  );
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

/// The kit's outcome box of a signed-out page (`Account status`): a 24 icon in the tone's colour beside a strong
/// heading and, under it, a muted detail line, on the raised fill.
class AuthOutcome extends StatelessWidget {
  const AuthOutcome({
    super.key,
    required this.icon,
    required this.heading,
    this.detail,
    this.tone = AuthTone.accent,
  });

  final IconData icon;
  final String heading;
  final String? detail;
  final AuthTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = VelomineColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.cardRaised,
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              ExcludeSemantics(
                child: Icon(
                  icon,
                  size: AppIconSize.standard,
                  color: tone == AuthTone.danger
                      ? scheme.error
                      : colors.accentStrong,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    Text(heading, style: text.titleSmall),
                    if (detail case final detail?)
                      Text(
                        detail,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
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
    this.action,
  });

  /// A failure the sign-in or register call came back with: its tone and glyph as the kit draws them
  /// (a lockout is a lock, "waiting for approval" an hourglass).
  AuthFailure.problem({
    super.key,
    required this.keyName,
    required this.message,
    required AuthProblem problem,
    this.action,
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

  /// A link at the end of the row, such as Resend.
  final Widget? action;

  @override
  Widget build(BuildContext context) => AuthBanner(
    key: Key(keyName),
    message: message,
    tone: tone,
    icon: icon,
    action: action,
  );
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
        child: Text(context.l10n.retry),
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

/// Says in a snackbar how sending the confirmation link again went ([problem] null means it was sent).
void showResendResult(BuildContext context, ResendProblem? problem) {
  final l10n = context.l10n;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(switch (problem) {
        null => l10n.resendVerificationSent,
        ResendProblem.emailNotSetUp => l10n.resendVerificationUnavailable,
        ResendProblem.tooMany => l10n.resendVerificationTooMany,
        ResendProblem.failed => l10n.authUnavailable,
      }),
    ),
  );
}
