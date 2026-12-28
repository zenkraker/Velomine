import 'dart:async' show scheduleMicrotask;

import '../../core/theme.dart';
import '../../core/widgets/app_dropdown_field.dart';
import '../../core/widgets/app_text.dart';

import '../../core/widgets/loading_state.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/kit_switch.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/saved_mark_view_model.dart';
import '../../core/confirm.dart';
import '../club/club_view_model.dart';
import '../connections/connections_screen.dart' show serviceName;
import '../connections/connections_view_model.dart';
import '../progress/progress_view_models.dart' show wellbeingViewModelProvider;
import '../sharing/sharing_switches.dart';
import '../sharing/sharing_view_model.dart';
import '../../core/device_time_zone.dart';
import '../../core/time_zones.dart';
import '../../core/hooks.dart';
import '../../core/l10n.dart';
import '../../core/language_choice.dart';
import '../../core/units.dart';
import '../../core/theme_choice.dart';
import '../../home_shell.dart' show feedbackUrl;
import '../../core/providers.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/field_row.dart';
import '../../core/widgets/labelled_field.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/segmented_control.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/password_field.dart';
import '../bikes/bikes_view_models.dart';
import '../supporter/supporter_badge.dart';
import '../supporter/supporter_view_model.dart';

import '../../core/widgets/app_card.dart';
import 'profile_state.dart';
import 'profile_view_model.dart';
import 'solo_trial_badge.dart';
import 'two_factor_view_model.dart';
import '../../core/tokens.dart';

const weekDayIds = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

String weekDayName(AppLocalizations l10n, String day) => switch (day) {
  'monday' => l10n.monday,
  'tuesday' => l10n.tuesday,
  'wednesday' => l10n.wednesday,
  'thursday' => l10n.thursday,
  'friday' => l10n.friday,
  'saturday' => l10n.saturday,
  _ => l10n.sunday,
};

/// The member's account page: their name and preferences, privacy, notifications, and their data.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({
    super.key,
    required this.emailAvailable,
    required this.openLink,
    required this.onAccountDeleted,
    required this.onPasswordChanged,
    required this.onOpenPrivacy,
    required this.onBecomeSupporter,
    required this.onReplaySupporter,
    required this.serverUrl,
  });

  /// The server this session belongs to, used for the export download link.
  final String serverUrl;

  /// Whether the server can send email at all; the switch is explained and disabled when it cannot.
  final bool emailAvailable;

  /// Opens the export download in the browser.
  final LinkOpener openLink;

  /// Called once the account is gone, so the app can leave the signed-in screens.
  final VoidCallback onAccountDeleted;

  /// Called after a password change: the security stamp moved, so every session must sign in again.
  final VoidCallback onPasswordChanged;

  /// Opens the member's ride privacy: stream switches, trimming and saved zones.
  final VoidCallback onOpenPrivacy;

  /// Opens the supporter activation, while the server offers it and the member has no licence.
  final VoidCallback onBecomeSupporter;

  /// Plays the licence moment again, for the badge's triple tap and its replay button.
  final VoidCallback onReplaySupporter;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();
  String _firstDay = 'monday';
  bool _email = true;
  bool _emailAccount = true;
  bool _emailTraining = false;
  bool _nameProblem = false;

  /// Whether the last save came from the Preferences card or its notification switches, so its answer is shown
  /// there and not under the name it never touched.
  bool _preferenceSave = false;

  /// Whether the name is saving itself. The screen keeps the text the rider is typing while it is true.
  bool _saving = false;

  final _nameFocus = FocusNode();

  /// Name saves run one after another, so a name left during another's save is sent after it, not dropped.
  Future<void> _fieldSaves = Future.value();

  /// The text of each name save not yet done, so the same text is never queued twice, and how many are not yet done.
  String? _queuedText;
  int _pendingSaves = 0;

  /// Read through this, not `ref`, because a queued save can run after the State is disposed.
  late final ProviderContainer _container;

  /// The time zone the account holds. Null when it holds none.
  String? _zone;
  final _zoneText = TextEditingController();
  final _zoneFocus = FocusNode();

  /// The zone the picker shows: the account's, else the device's own (a browser names it), else UTC.
  String get _shownZone => _zone ?? deviceTimeZone() ?? 'UTC';

  late final ProviderSubscription<ProfileState> _profileSub;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    _zoneFocus.addListener(() {
      if (!_zoneFocus.hasFocus && mounted) _settleZone();
    });
    _nameFocus.addListener(() {
      if (!_nameFocus.hasFocus && mounted) _commitName();
    });
    _profileSub = ref.listenManual(profileViewModelProvider, (_, next) {
      final profile = next.profile;
      if (profile == null) return;
      // A field saving itself must not rewrite the field the rider is still typing in.
      if (!_preferenceSave && !_saving) _fill(profile);
    }, fireImmediately: true);
  }

  void _fill(ProfileResponse p) {
    if (!mounted) return;
    setState(() {
      _name.text = p.displayName;
      _zone = p.timeZone;
      _zoneText.text = _shownZone;
      _firstDay = p.firstDayOfWeek;
      _email = p.emailNotifications;
      _emailAccount = p.emailAccountNotifications;
      _emailTraining = p.emailTrainingNotifications;
    });
  }

  @override
  void dispose() {
    // Only the field still being typed in can hold a value nobody has saved. Its save takes the text now, so it still
    // sends once the State is gone.
    if (_nameFocus.hasFocus) _commitName();
    _profileSub.close();
    _name.dispose();
    _zoneText.dispose();
    _nameFocus.dispose();
    _zoneFocus.dispose();
    super.dispose();
  }

  /// Saves the zone the rider picked, and a name typed in full (any letter case). Anything else goes back to the
  /// zone shown, so a name that is not in the list is never saved.
  void _settleZone() {
    final typed = _zoneText.text.trim().toLowerCase();
    final match = timeZoneNames
        .where((z) => z.toLowerCase() == typed)
        .firstOrNull;
    if (match == null || match == _shownZone) {
      _zoneText.text = _shownZone;
      return;
    }
    _chooseZone(match);
  }

  void _chooseZone(String zone) {
    setState(() => _zone = zone);
    _zoneText.text = zone;
    _savePreference(timeZone: zone);
  }

  Future<void> _export() async {
    final path = await ref.read(profileViewModelProvider.notifier).exportLink();
    if (path == null) return;
    await widget.openLink(Uri.parse('${widget.serverUrl}$path'));
  }

  Future<void> _changePassword() async {
    final changed = await showSheet<bool>(
      context,
      builder: (_) => _ChangePasswordSheet(
        changePassword: ref
            .read(profileViewModelProvider.notifier)
            .changePassword,
      ),
    );
    if (changed == true) widget.onPasswordChanged();
  }

  Future<void> _delete() async {
    final profile = ref.read(profileViewModelProvider).profile;
    if (profile == null) return;
    final answer = await showSheet<String>(
      context,
      builder: (_) => _DeleteAccountSheet(hasPassword: profile.hasPassword),
    );
    if (answer == null) return;
    final deleted = await ref
        .read(profileViewModelProvider.notifier)
        .deleteAccount(
          password: profile.hasPassword ? answer : null,
          confirmEmail: profile.hasPassword ? null : answer,
        );
    if (deleted) widget.onAccountDeleted();
  }

  /// Saves the name when the rider leaves it or presses done. The text is taken here, not when the save runs, so a
  /// save that runs after the screen is gone still sends what was typed. The same text is never queued twice.
  void _commitName() {
    final text = _name.text;
    if (_queuedText == text) return;
    _queuedText = text;
    Future<void> run() async {
      try {
        await _saveName(text);
      } finally {
        _pendingSaves--;
        if (_queuedText == text) _queuedText = null;
      }
    }

    // Idle, the save starts now, so the request is out before the screen is gone; busy, it waits its turn.
    _pendingSaves++;
    _fieldSaves = _pendingSaves == 1 ? run() : _fieldSaves.then((_) => run());
  }

  /// It may run after the screen is disposed, so it touches the widget only while mounted. A name that is empty or
  /// already the account's sends nothing.
  Future<void> _saveName(String text) async {
    final profile = _container.read(profileViewModelProvider).profile;
    if (profile == null) return;
    final name = text.trim();
    if (name.isEmpty) {
      if (mounted) setState(() => _nameProblem = true);
      return;
    }
    if (_nameProblem && mounted) setState(() => _nameProblem = false);
    if (name == profile.displayName) return;

    _showSaved(
      await _holdFields(
        () => _container
            .read(profileViewModelProvider.notifier)
            .save(
              UpdateProfileRequest(
                displayName: name,
                ftpW: profile.ftpW,
                weightKg: profile.weightKg,
                birthYear: profile.birthYear,
                timeZone: profile.timeZone,
                firstDayOfWeek: profile.firstDayOfWeek,
              ),
            ),
      ),
    );
  }

  /// Runs one save that the rider's own typing caused, with the fields kept as they are until it is done. Whether
  /// it went through comes back.
  Future<bool> _holdFields(Future<bool> Function() save) async {
    if (mounted) setState(() => _saving = true);
    try {
      return await save();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Shows the app's "Saved." mark after a save that went through. A failed save hides it; a save that sent nothing
  /// (unchanged or refused) leaves it as it is. It may run after the screen is gone, so it uses [_container], and the
  /// badge is app-level, so it is right to show it then too.
  void _showSaved(bool saved) {
    final failed =
        _container.read(profileViewModelProvider).save.failure != null;
    final mark = _container.read(savedMarkViewModelProvider.notifier);
    if (saved) {
      mark.show();
    } else if (failed) {
      mark.hide();
    }
  }

  /// Saves one preference the moment it is chosen, as the design draws the Preferences card. The other fields keep
  /// the values the account holds, so nothing else is written unless the notification switches changed.
  Future<void> _savePreference({
    String? timeZone,
    String? firstDayOfWeek,
    bool notifications = false,
  }) async {
    final profile = ref.read(profileViewModelProvider).profile;
    if (profile == null) return;
    final zone = (timeZone ?? profile.timeZone)?.trim();
    setState(() => _preferenceSave = true);
    _showSaved(
      await _holdFields(
        () => ref
            .read(profileViewModelProvider.notifier)
            .save(
              UpdateProfileRequest(
                displayName: profile.displayName,
                ftpW: profile.ftpW,
                weightKg: profile.weightKg,
                birthYear: profile.birthYear,
                timeZone: zone == null || zone.isEmpty ? null : zone,
                firstDayOfWeek: firstDayOfWeek ?? profile.firstDayOfWeek,
                emailNotifications: notifications
                    ? Optional.present(_email)
                    : const Optional.absent(),
                emailAccountNotifications: notifications
                    ? Optional.present(_emailAccount)
                    : const Optional.absent(),
                emailTrainingNotifications: notifications
                    ? Optional.present(_emailTraining)
                    : const Optional.absent(),
              ),
            ),
      ),
    );
  }

  /// Turns one notification switch and saves it at once, as the Preferences card does.
  void _toggleNotification(VoidCallback change) {
    setState(change);
    _savePreference(notifications: true);
  }

  Future<void> _setTelemetry({required bool crash, required bool usage}) async {
    await ref
        .read(profileViewModelProvider.notifier)
        .setTelemetry(crash: crash, usage: usage);
  }

  /// Giving it back shows the same words as the consent at sign-up.
  Future<void> _allowHealthData() async {
    final l10n = context.l10n;
    final sure = await confirmAction(
      context,
      title: l10n.healthConsentAllowTitle,
      body: l10n.healthConsentBody,
      action: l10n.healthConsentAllowAction,
      key: const Key('health-allow-confirm'),
    );
    if (!sure || !mounted) return;
    await ref.read(profileViewModelProvider.notifier).setHealthConsent(true);
  }

  Future<void> _withdrawHealthData() async {
    final l10n = context.l10n;
    final sure = await confirmDestructive(
      context,
      title: l10n.healthConsentWithdrawTitle,
      body: l10n.healthConsentWithdrawBody,
      action: l10n.healthConsentWithdrawAction,
      key: const Key('health-withdraw-confirm'),
    );
    if (!sure || !mounted) return;
    await ref.read(profileViewModelProvider.notifier).setHealthConsent(false);
  }

  /// Withdrawing wellbeing consent is confirmed first: it stops the check-in and the shares of it.
  Future<void> _withdrawWellbeingConsent() async {
    final l10n = context.l10n;
    final sure = await confirmDestructive(
      context,
      title: l10n.wellbeingWithdrawTitle,
      body: l10n.wellbeingWithdrawBody,
      action: l10n.wellbeingWithdrawConsent,
      key: const Key('wellbeing-withdraw-confirm'),
    );
    if (!sure || !mounted) return;
    await ref.read(wellbeingViewModelProvider.notifier).withdrawConsent();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(profileViewModelProvider);
    final language = ref.watch(languageChoiceViewModelProvider);
    final telemetry = s.telemetry;
    final telemetryAvailable =
        ref.watch(sessionViewModelProvider).serverInfo?.telemetryEnabled ??
        false;
    final l10n = context.l10n;

    final failure = s.load.failure;
    final loadProblem = !_preferenceSave && failure != null
        ? failureText(l10n, failure)
        : null;
    final bikes = ref.watch(bikesSummaryProvider);
    // The account rows say what they are about. Both answers come from their own view models, so the
    // row is drawn without its line until they arrive, never with a spinner.
    final twoFactor = ref.watch(twoFactorViewModelProvider).load.value;
    final sharing = ref.watch(sharingViewModelProvider);
    final connections = ref.watch(
      connectionsViewModelProvider.select((c) => c.connections),
    );
    final inClub = ref.watch(
      clubViewModelProvider.select((c) => c.club != null),
    );
    // Null on a server that does not ask (self-hosted, the demo): then there is no row.
    final healthDataAllowed = ref
        .watch(sessionViewModelProvider)
        .me
        ?.healthDataAllowed;
    final wellbeingConsented = ref.watch(
      wellbeingViewModelProvider.select((w) => w.today?.consented == true),
    );
    final sections = <Widget>[
      // The kit's first card of Profile: the Workshop, the way to every bike, which is not in the phone's pill.
      AppCard(
        child: _MyBikesRow(summary: bikes, onTap: () => context.push('/bikes')),
      ),
      SectionCard(
        title: l10n.preferences,
        children: [
          AppTextField(
            fieldKey: const Key('profile-name'),
            controller: _name,
            focusNode: _nameFocus,
            label: l10n.name,
            textInputAction: TextInputAction.done,
            onDone: (_) => _commitName(),
            errorText: _nameProblem ? l10n.errorEnterName : null,
          ),
          if (loadProblem case final message?)
            InlineError(message, key: const Key('profile-error')),
          // Each choice in a pair, as the mock-up draws them: a picker saves itself the moment it changes.
          FieldRow([
            // Type a part of the name ("Eu" suggests Europe/Rome) or scroll the whole list; a pick saves at once.
            Autocomplete<String>(
              textEditingController: _zoneText,
              focusNode: _zoneFocus,
              optionsBuilder: (value) {
                final typed = value.text.trim().toLowerCase();
                if (typed.isEmpty) return timeZoneNames;
                // Names that start with the text come first, so "Eu" lists Europe/* before Australia/Eucla.
                final hits = timeZoneNames
                    .where((z) => z.toLowerCase().contains(typed))
                    .toList();
                return [
                  ...hits.where((z) => z.toLowerCase().startsWith(typed)),
                  ...hits.where((z) => !z.toLowerCase().startsWith(typed)),
                ];
              },
              onSelected: _chooseZone,
              fieldViewBuilder: (context, controller, focusNode, _) =>
                  AppTextField(
                    fieldKey: const Key('profile-zone'),
                    controller: controller,
                    focusNode: focusNode,
                    label: l10n.timeZone,
                    helper: l10n.timeZoneHelper,
                    textInputAction: TextInputAction.done,
                    onDone: (_) => _settleZone(),
                  ),
            ),
            AppDropdownField<String>(
              fieldKey: const Key('profile-first-day'),
              label: l10n.firstDayOfWeek,
              value: _firstDay,
              options: [
                for (final day in weekDayIds) (day, weekDayName(l10n, day)),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _firstDay = value);
                _savePreference(firstDayOfWeek: value);
              },
            ),
          ]),
          FieldRow([
            LabelledField(
              label: l10n.language,
              child: Builder(
                builder: (context) {
                  final device = Localizations.localeOf(context).languageCode;
                  return SegmentedControl<String>(
                    buttonKey: const Key('profile-language'),
                    segments: [
                      for (final code in supportedLanguages)
                        ButtonSegment(
                          value: code,
                          label: AppText(switch (code) {
                            'it' => l10n.languageItalian,
                            _ => l10n.languageEnglish,
                          }),
                        ),
                    ],
                    selected:
                        language ??
                        (supportedLanguages.contains(device) ? device : 'en'),
                    onChanged: (code) => ref
                        .read(languageChoiceViewModelProvider.notifier)
                        .choose(code),
                  );
                },
              ),
            ),
            LabelledField(
              label: l10n.units,
              child: SegmentedControl<Units>(
                buttonKey: const Key('profile-units'),
                segments: [
                  ButtonSegment(
                    value: Units.metric,
                    label: AppText(l10n.unitsMetric),
                  ),
                  ButtonSegment(
                    value: Units.imperial,
                    label: AppText(l10n.unitsImperial),
                  ),
                ],
                selected: ref.watch(unitsChoiceViewModelProvider),
                onChanged: (value) => ref
                    .read(unitsChoiceViewModelProvider.notifier)
                    .choose(value),
              ),
            ),
          ]),
          LabelledField(
            label: l10n.paletteLabel,
            helperText: l10n.paletteHelp,
            child: SegmentedControl<Palette>(
              buttonKey: const Key('profile-palette'),
              segments: [
                for (final p in Palette.values)
                  ButtonSegment(
                    value: p,
                    icon: Container(
                      width: AppControl.swatchDot,
                      height: AppControl.swatchDot,
                      decoration: BoxDecoration(
                        color: p.swatchColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                          width: AppStroke.hairline,
                        ),
                      ),
                    ),
                    label: AppText(paletteName(context, p)),
                  ),
              ],
              selected:
                  ref.watch(paletteChoiceViewModelProvider).value ??
                  Palette.volt,
              onChanged: ref
                  .read(paletteChoiceViewModelProvider.notifier)
                  .choose,
            ),
          ),
          LabelledField(
            label: l10n.appearanceLabel,
            helperText: l10n.appearanceHelp,
            child: SegmentedControl<ThemeMode>(
              buttonKey: const Key('profile-theme'),
              segments: [
                for (final m in [
                  ThemeMode.system,
                  ThemeMode.light,
                  ThemeMode.dark,
                ])
                  ButtonSegment(
                    value: m,
                    label: AppText(ThemeChoiceButton.nameOf(context, m)),
                  ),
              ],
              selected:
                  ref.watch(themeChoiceViewModelProvider).value ??
                  ThemeMode.system,
              onChanged: ref.read(themeChoiceViewModelProvider.notifier).choose,
            ),
          ),
          if (_preferenceSave)
            if (s.save.failure case final preferenceFailure?)
              InlineError(
                failureText(l10n, preferenceFailure),
                key: const Key('preferences-error'),
              ),
        ],
      ),
      SectionCard(
        key: const Key('profile-privacy-sharing'),
        title: l10n.privacyAndSharing,
        description: l10n.sharingHelp,
        children: [
          _SettingsRow(
            rowKey: const Key('profile-ride-privacy'),
            icon: Icons.shield_outlined,
            title: l10n.privacyRidePrivacy,
            subtitle: l10n.privacyRidePrivacyHelp,
            onTap: widget.onOpenPrivacy,
          ),
          // What a club's coaches see is the member's own choice, made here and nowhere else.
          if (inClub)
            SharingSwitches(
              state: sharing,
              onChoose: ({rides, analytics, routes, wellbeing}) => ref
                  .read(sharingViewModelProvider.notifier)
                  .choose(
                    rides: rides,
                    analytics: analytics,
                    routes: routes,
                    wellbeing: wellbeing,
                  ),
            ),
          if (healthDataAllowed == false)
            _SettingsRow(
              rowKey: const Key('profile-health-allow'),
              icon: Icons.favorite_border,
              title: l10n.healthConsentAllowTitle,
              subtitle: l10n.healthConsentOff,
              onTap: _allowHealthData,
            ),
          if (healthDataAllowed == true)
            _SettingsRow(
              rowKey: const Key('profile-health-withdraw'),
              icon: Icons.block,
              title: l10n.healthConsentWithdraw,
              subtitle: l10n.healthConsentOn,
              destructive: true,
              onTap: _withdrawHealthData,
            ),
          if (wellbeingConsented)
            _SettingsRow(
              rowKey: const Key('profile-withdraw-consent'),
              icon: Icons.block,
              title: l10n.profileWithdrawConsent,
              subtitle: l10n.wellbeingConsentActive,
              destructive: true,
              onTap: _withdrawWellbeingConsent,
            ),
        ],
      ),
      SectionCard(
        title: l10n.notifications,
        children: [
          KitSwitchListTile(
            key: const Key('profile-email'),
            value: _email,
            title: AppText(l10n.emailNotifications),
            subtitle: AppText(
              widget.emailAvailable
                  ? l10n.emailAvailableHelp
                  : l10n.emailUnavailableHelp,
            ),
            onChanged: widget.emailAvailable
                ? (v) => _toggleNotification(() => _email = v)
                : null,
          ),
          KitSwitchListTile(
            key: const Key('profile-email-account'),
            value: _emailAccount,
            title: AppText(l10n.emailAccountNotifications),
            subtitle: AppText(l10n.emailAccountNotificationsHelp),
            onChanged: _email && widget.emailAvailable
                ? (v) => _toggleNotification(() => _emailAccount = v)
                : null,
          ),
          KitSwitchListTile(
            key: const Key('profile-email-training'),
            value: _emailTraining,
            title: AppText(l10n.emailTrainingNotifications),
            subtitle: AppText(l10n.emailTrainingNotificationsHelp),
            onChanged: _email && widget.emailAvailable
                ? (v) => _toggleNotification(() => _emailTraining = v)
                : null,
          ),
        ],
      ),
      SectionCard(
        title: l10n.accountAndData,
        children: [
          SupporterSection(
            onBecomeSupporter: widget.onBecomeSupporter,
            onReplay: widget.onReplaySupporter,
            onOpen: () => Future.microtask(
              ref.read(supporterViewModelProvider.notifier).load,
            ),
          ),
          // Billing state in the same card: the trial never takes a feature away.
          if (s.profile?.soloTrialEndsAt != null)
            SoloTrialBadge(
              endsAt: s.profile!.soloTrialEndsAt,
              today: DateTime.now(),
            ),
          // Each account destination is a row with what it is about, so the section reads as a list.
          if (s.profile?.hasPassword ?? false)
            _SettingsRow(
              rowKey: const Key('change-password'),
              icon: Icons.lock_reset,
              title: l10n.changePassword,
              onTap: s.password.running ? null : _changePassword,
            ),
          _SettingsRow(
            rowKey: const Key('two-factor-settings'),
            icon: Icons.verified_user,
            title: l10n.twoFactorTitle,
            subtitle: twoFactor == null
                ? null
                : twoFactor.enabled
                ? l10n.twoFactorStateOn
                : l10n.twoFactorStateOff,
            onTap: () => context.push('/profile/two-factor'),
          ),
          // An older server has no such page: its answer never comes, and there is no row.
          if (connections != null)
            _SettingsRow(
              rowKey: const Key('profile-connections'),
              icon: Icons.sync,
              title: l10n.connectionsTitle,
              subtitle: connections.any((c) => c.connected)
                  ? connections
                        .where((c) => c.connected)
                        .map((c) => serviceName(c.service))
                        .join(', ')
                  : l10n.connectionsRowHelp,
              onTap: () => context.push('/profile/connections'),
            ),
          // Two switches, not one: crash reports and usage data are separate choices.
          AppText(l10n.telemetryTitle, token: TextToken.bodyStrong),
          AppText(l10n.telemetryHelp, token: TextToken.caption),
          if (!telemetryAvailable)
            AppText(l10n.telemetryUnavailable)
          else ...[
            KitSwitchListTile(
              key: const Key('telemetry-crash'),
              value: telemetry?.crash ?? false,
              title: AppText(l10n.crashReports),
              subtitle: AppText(l10n.crashReportsHelp),
              onChanged: s.telemetrySave.running
                  ? null
                  : (v) => _setTelemetry(
                      crash: v,
                      usage: telemetry?.usage ?? false,
                    ),
            ),
            KitSwitchListTile(
              key: const Key('telemetry-usage'),
              value: telemetry?.usage ?? false,
              title: AppText(l10n.usageData),
              subtitle: AppText(l10n.usageDataHelp),
              onChanged: s.telemetrySave.running
                  ? null
                  : (v) => _setTelemetry(
                      crash: telemetry?.crash ?? false,
                      usage: v,
                    ),
            ),
            if (s.telemetrySave.completed && !s.telemetrySave.running)
              AppText(
                '${l10n.telemetrySaved} ${l10n.telemetryRestart}',
                key: const Key('telemetry-saved'),
              ),
          ],
          AppText(l10n.yourData, token: TextToken.bodyStrong),
          AppText(l10n.yourDataHelp, token: TextToken.caption),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const Key('export-data'),
              onPressed: s.export.running ? null : _export,
              icon: const Icon(Icons.download),
              label: AppText(l10n.downloadMyData),
            ),
          ),
          if (s.export.completed)
            AppText(l10n.exportStarted, key: const Key('export-started')),
        ],
      ),
    ];
    return PageScaffold(
      title: l10n.profileTitle,
      parent: l10n.accountMenu,
      // The mock-up draws Profile as a narrow page (`vm-page narrow`): one column of cards, no grid to square.
      maxWidth: AppLayout.contentNarrow,
      // Deleting the account is rare and final: in the menu, last and red.
      menu: PageMenu(
        buttonKey: const Key('profile-actions'),
        ghost: true,
        entries: [
          // What the account menu held: the admin page, the feedback form and signing out.
          if (ref.watch(sessionViewModelProvider).isAdmin)
            PageMenuEntry(
              key: const Key('account-admin'),
              label: l10n.navAdmin,
              icon: Icons.admin_panel_settings_outlined,
              onSelected: () => context.push('/admin'),
            ),
          PageMenuEntry(
            key: const Key('account-feedback'),
            label: l10n.sendFeedback,
            icon: Icons.feedback_outlined,
            onSelected: () => ref.read(linkOpenerProvider)(feedbackUrl),
          ),
          PageMenuEntry(
            key: const Key('account-sign-out'),
            label: l10n.signOut,
            icon: Icons.logout,
            onSelected: ref.read(sessionProvider).signOut,
          ),
          PageMenuEntry(
            key: const Key('delete-account'),
            label: l10n.deleteMyAccount,
            icon: Icons.delete_forever,
            destructive: true,
            onSelected: () => scheduleMicrotask(() {
              if (mounted) _delete();
            }),
          ),
        ],
      ),
      children: [
        if (s.load.running && s.profile == null)
          const LoadingState()
        else if (failure != null)
          ErrorState(
            message: failureText(l10n, failure),
            actionKey: const Key('profile-error'),
            onRetry: s.load.running
                ? null
                : ref.read(profileViewModelProvider.notifier).load,
          ),
        CardGrid(columns: 1, tabletColumns: 1, children: sections),
      ],
    );
  }
}

/// Asks for the current password and the new one. On success the app signs out, because the security stamp moved.
class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet({required this.changePassword});

  final Future<Failure?> Function(String current, String newPassword)
  changePassword;

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  /// The problem under the field it belongs to; [_error] is only what the server could not do.
  String? _currentProblem;
  String? _newProblem;
  String? _confirmProblem;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    setState(() {
      _currentProblem = _current.text.isEmpty ? l10n.errorEnterPassword : null;
      _newProblem = _new.text.length < 10 ? l10n.passwordTooShort : null;
      _confirmProblem = _newProblem == null && _new.text != _confirm.text
          ? l10n.passwordsDoNotMatch
          : null;
      _error = null;
    });
    if (_currentProblem != null ||
        _newProblem != null ||
        _confirmProblem != null) {
      return;
    }

    setState(() => _busy = true);
    final failure = await widget.changePassword(_current.text, _new.text);
    if (!mounted) return;
    if (failure == null) {
      Navigator.pop(context, true);
      return;
    }

    setState(() {
      _busy = false;
      if (failure.code == 400) {
        _currentProblem = l10n.passwordWrongCurrent;
      } else {
        _error = failure.code == 409
            ? l10n.passwordNoPassword
            : l10n.passwordChangeFailed;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormSheet(
      title: l10n.changePasswordTitle,
      saveKey: const Key('confirm-change-password'),
      saveLabel: l10n.changePassword,
      onSave: _busy ? null : _submit,
      error: _error,
      children: [
        PasswordField(
          fieldKey: const Key('current-password'),
          visibilityKey: const Key('current-password-visibility'),
          controller: _current,
          label: l10n.currentPassword,
          errorText: _currentProblem,
          autofillHints: const [AutofillHints.password],
        ),
        PasswordField(
          fieldKey: const Key('new-password'),
          visibilityKey: const Key('new-password-visibility'),
          controller: _new,
          label: l10n.newPassword,
          errorText: _newProblem,
          autofillHints: const [AutofillHints.newPassword],
        ),
        PasswordField(
          fieldKey: const Key('confirm-password'),
          visibilityKey: const Key('confirm-password-visibility'),
          controller: _confirm,
          label: l10n.confirmPassword,
          errorText: _confirmProblem,
          autofillHints: const [AutofillHints.newPassword],
          onSubmitted: (_) => _submit(),
        ),
      ],
    );
  }
}

/// Asks the member to confirm deleting their account: with their password, or by typing their email when they have none.
class _DeleteAccountSheet extends StatefulWidget {
  const _DeleteAccountSheet({required this.hasPassword});

  final bool hasPassword;

  @override
  State<_DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends State<_DeleteAccountSheet> {
  final _answer = TextEditingController();

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormSheet(
      title: l10n.deleteAccountTitle,
      saveKey: const Key('confirm-delete-account'),
      saveLabel: l10n.deleteEverything,
      destructive: true,
      // Nothing typed is nothing to confirm with, so the button waits, like every Save.
      onSave: _answer.text.isEmpty
          ? null
          : () => Navigator.pop(context, _answer.text),
      children: [
        AppText(l10n.deleteAccountBody),
        AppTextField(
          fieldKey: const Key('delete-confirm'),
          controller: _answer,
          obscureText: widget.hasPassword,
          autofocus: true,
          label: widget.hasPassword ? l10n.yourPassword : l10n.confirmEmail,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

/// The way to the member's bikes, with how many there are and whether one needs service.
class _MyBikesRow extends StatelessWidget {
  const _MyBikesRow({required this.summary, required this.onTap});

  final BikesSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subtitle = l10n.workshopRowHelp;
    // The state in words, as the design draws it: a warning colour alone is never the message.
    final state = summary.due > 0
        ? l10n.bikeServiceDue
        : summary.soon > 0
        ? l10n.bikeServiceSoon
        : null;
    return Semantics(
      button: true,
      label: [l10n.navWorkshop, subtitle, ?state].join(', '),
      excludeSemantics: true,
      child: ListTile(
        key: const Key('profile-my-bikes'),
        minTileHeight: 56,
        leading: const Icon(Icons.build_outlined),
        title: AppText(l10n.navWorkshop),
        subtitle: AppText(subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            if (state case final state?)
              AppBadge(
                state,
                key: Key(summary.due > 0 ? 'service-due' : 'service-soon'),
                tone: summary.due > 0 ? AppBadgeTone.care : AppBadgeTone.warn,
              ),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

/// One destination of a settings card: its icon, its name, what it is about and a chevron.
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.rowKey,
    required this.icon,
    required this.title,
    this.subtitle,
    this.destructive = false,
    required this.onTap,
  });

  final Key rowKey;
  final IconData icon;
  final String title;
  final String? subtitle;

  /// The row ends something (withdrawing consent), so it is drawn in the error colour.
  final bool destructive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      key: rowKey,
      leading: Icon(
        icon,
        color: destructive ? scheme.error : scheme.onSurfaceVariant,
      ),
      title: AppText(
        title,
        token: destructive ? TextToken.body : null,
        color: destructive ? scheme.error : null,
      ),
      subtitle: subtitle == null ? null : AppText(subtitle!),
      trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
      onTap: onTap,
    );
  }
}
