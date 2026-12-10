import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/confirm.dart';
import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/location_service.dart';
import '../../core/tokens.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/status_pill.dart';
import '../auth/auth_page.dart';
import 'club_browse.dart';
import 'club_view_model.dart';
import 'create_club_sheet.dart';
import 'location_picker.dart';
import 'nearby_clubs_state.dart';
import 'nearby_clubs_view_model.dart';

/// Where a signed-in account without a club lands, and what the Club tab shows until there is one: join with a
/// code, browse the clubs within reach, or create one.
class JoinClubScreen extends ConsumerStatefulWidget {
  const JoinClubScreen({
    super.key,
    this.initialCode = '',
    this.onJoined,
    this.onSkip,
    required this.tileUrl,
    required this.attribution,
  });

  final String initialCode;

  /// Called once the membership exists, so an invite code kept for this visit can be forgotten.
  final VoidCallback? onJoined;

  /// Called when someone chooses to carry on without a club; null hides the way out (an invite link).
  final VoidCallback? onSkip;

  final String tileUrl;
  final String attribution;

  @override
  ConsumerState<JoinClubScreen> createState() => _JoinClubScreenState();
}

class _JoinClubScreenState extends ConsumerState<JoinClubScreen> {
  late final _code = TextEditingController(
    text: widget.initialCode.toUpperCase(),
  );
  final _codeFocus = FocusNode();

  /// Set when Join was pressed with no code: the field says so.
  bool _codeMissing = false;

  /// Whether the last try was an open club from the list: its 404 means something else than a wrong code.
  bool _triedOpen = false;

  /// The failure the rider closed, so it stays hidden until a different one comes.
  Failure? _dismissed;

  @override
  void initState() {
    super.initState();
    // Opening the page asks where the rider is: the device first, then the saved point.
    Future.microtask(
      () => ref.read(nearbyClubsViewModelProvider.notifier).start(),
    );
  }

  @override
  void dispose() {
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final code = _code.text.trim();
    setState(() => _codeMissing = code.isEmpty);
    if (code.isEmpty) return;
    _triedOpen = false;
    final joined = await ref.read(clubViewModelProvider.notifier).join(code);
    if (joined) widget.onJoined?.call();
  }

  Future<void> _joinOpen(NearbyClubResponse club) async {
    setState(() => _triedOpen = true);
    final joined = await ref
        .read(clubViewModelProvider.notifier)
        .joinOpen(club.id);
    if (joined) {
      widget.onJoined?.call();
    } else if (mounted) {
      // A club that closed its door or filled up is not what the list said a moment ago.
      await ref.read(nearbyClubsViewModelProvider.notifier).refresh();
    }
  }

  Future<GeoPoint?> _pick(GeoPoint? initial) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => LocationPickerScreen(
        initial: initial,
        tileUrl: widget.tileUrl,
        attribution: widget.attribution,
      ),
    ),
  );

  Future<void> _setLocation() async {
    final point = await _pick(ref.read(nearbyClubsViewModelProvider).position);
    if (point == null || !mounted) return;
    await ref.read(nearbyClubsViewModelProvider.notifier).useSavedPoint(point);
  }

  Future<void> _ask(NearbyClubResponse club) async {
    final l10n = context.l10n;
    final pending = ref.read(nearbyClubsViewModelProvider).request;
    if (pending != null && pending.clubId != club.id) {
      final replace = await confirmAction(
        context,
        title: l10n.nearbyReplaceTitle(pending.clubName),
        body: l10n.nearbyReplaceBody,
        action: l10n.nearbyRequestSend,
        key: const Key('confirm-replace-request'),
      );
      if (!replace || !mounted) return;
    }
    final note = await showSheet<String>(
      context,
      builder: (_) => _JoinRequestSheet(clubName: club.name),
    );
    if (note == null || !mounted) return;
    await ref
        .read(nearbyClubsViewModelProvider.notifier)
        .askToJoin(club.id, note);
  }

  /// Taking the ask back is destructive, so it is confirmed.
  Future<void> _cancelRequest(String clubName) async {
    final l10n = context.l10n;
    final sure = await confirmDestructive(
      context,
      title: l10n.nearbyCancelTitle(clubName),
      body: l10n.nearbyCancelBody,
      action: l10n.nearbyCancel,
      key: const Key('confirm-cancel-request'),
      cancelLabel: l10n.keepIt,
    );
    if (!sure || !mounted) return;
    await ref.read(nearbyClubsViewModelProvider.notifier).cancelRequest();
  }

  Future<void> _browse() => showBrowseSheet(
    context,
    onSetLocation: _setLocation,
    onJoinOpen: (club) => _joinOpen(club),
    onAsk: _ask,
    onCancelRequest: _cancelRequest,
    onJoinCode: () => _codeFocus.requestFocus(),
  );

  Future<void> _create() =>
      showSheet<bool>(context, builder: (_) => const CreateClubSheet());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(clubViewModelProvider);
    final nearby = ref.watch(nearbyClubsViewModelProvider);
    final notifier = ref.read(nearbyClubsViewModelProvider.notifier);
    listenUserMessages(
      ref,
      context,
      nearbyClubsViewModelProvider.select((s) => s.messages),
      notifier.messageShown,
    );
    final failure = state.action.failure;
    // The kit's error box has a close button: dismissing hides this failure until another one arrives.
    final message = failure == null || identical(failure, _dismissed)
        ? null
        : switch (failure.kind) {
            FailureKind.missing =>
              _triedOpen ? l10n.browseNoLongerOpen : l10n.joinInvalid,
            // This page is only shown to someone without a club, so a conflict is the club's plan or an
            // earlier club: the server says which.
            FailureKind.conflict =>
              conflictReasonText(l10n, failure.reason) ??
                  failure.detail ??
                  l10n.joinAlready,
            _ => failureText(l10n, failure),
          };
    final canCreate = state.canStartClub;
    return PageScaffold(
      title: l10n.joinTitle,
      refresh: nearby.position == null || nearby.locating
          ? null
          : notifier.refresh,
      primaryAction: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          OutlinedButton.icon(
            key: const Key('browse-clubs'),
            onPressed: _browse,
            icon: const Icon(Icons.explore_outlined),
            label: AppText(l10n.joinBrowse),
          ),
          Tooltip(
            message: canCreate ? '' : l10n.clubStartUnavailable,
            child: OutlinedButton.icon(
              key: const Key('create-club'),
              onPressed: canCreate ? _create : null,
              icon: const Icon(Icons.add),
              label: AppText(l10n.joinCreate),
            ),
          ),
        ],
      ),
      children: [
        if (state.load.failure case final failure?)
          ErrorState(
            message: failureText(l10n, failure),
            actionKey: const Key('club-error'),
            onRetry: state.load.running
                ? null
                : ref.read(clubViewModelProvider.notifier).refresh,
          ),
        // The code and the way out are the page's one form, in one card.
        AppCard(
          key: const Key('join-club-form'),
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                AppTextField(
                  fieldKey: const Key('join-code'),
                  controller: _code,
                  focusNode: _codeFocus,
                  label: l10n.joinCode,
                  hint: l10n.joinCodeHint,
                  errorText: _codeMissing && _code.text.trim().isEmpty
                      ? l10n.errorEnterJoinCode
                      : null,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  onDone: (_) => _join(),
                ),
                if (message != null)
                  AuthFailure(
                    keyName: 'join-error',
                    message: message,
                    action: IconButton(
                      key: const Key('join-error-dismiss'),
                      tooltip: l10n.joinErrorDismiss,
                      icon: const Icon(Icons.close),
                      iconSize: AppIconSize.small,
                      onPressed: () => setState(() => _dismissed = failure),
                    ),
                  ),
                OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  overflowAlignment: OverflowBarAlignment.start,
                  overflowSpacing: AppSpacing.sm,
                  children: [
                    if (widget.onSkip != null)
                      TextButton(
                        key: const Key('skip-join'),
                        onPressed: state.action.running ? null : widget.onSkip,
                        child: AppText(l10n.joinSkip),
                      ),
                    FilledButton(
                      key: const Key('join-club'),
                      onPressed: state.action.running ? null : _join,
                      child: AppText(l10n.joinAction),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        _browseSection(),
      ],
    );
  }

  Widget _browseSection() {
    final l10n = context.l10n;
    final position = ref.watch(
      nearbyClubsViewModelProvider.select((s) => s.position),
    );
    final clubs = ref.watch(
      nearbyClubsViewModelProvider.select((s) => s.clubs),
    );
    final pending = ref.watch(
      nearbyClubsViewModelProvider.select((s) => s.request),
    );
    return Column(
      key: const Key('browse-clubs-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Row(
          children: [
            Expanded(
              child: AppText(l10n.browseClubsTitle, token: TextToken.cardTitle),
            ),
            if (position != null)
              TextButton.icon(
                key: const Key('nearby-radius'),
                onPressed: _setLocation,
                icon: const Icon(Icons.near_me_outlined),
                label: AppText(l10n.nearbyRadius(NearbyClubsState.radiusKm)),
              ),
          ],
        ),
        const ClubBrowseFilters(),
        // The ask of a club the list does not show (out of reach, or filtered out) still has its "Requested"
        // button, so it can be taken back.
        if (pending case final request?
            when !clubs.any((club) => club.id == request.clubId))
          AppCard(
            key: const Key('pending-join-request'),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: AppText(request.clubName, token: TextToken.body),
                ),
                StatusPill(
                  key: Key('requested-${request.clubId}'),
                  label: l10n.nearbyRequested,
                  onPressed: () => _cancelRequest(request.clubName),
                ),
              ],
            ),
          ),
        ClubBrowseList(
          onSetLocation: _setLocation,
          onJoinOpen: _joinOpen,
          onAsk: _ask,
          onCancelRequest: _cancelRequest,
          onJoinCode: () => _codeFocus.requestFocus(),
        ),
      ],
    );
  }
}

class _JoinRequestSheet extends StatefulWidget {
  const _JoinRequestSheet({required this.clubName});

  final String clubName;

  @override
  State<_JoinRequestSheet> createState() => _JoinRequestSheetState();
}

class _JoinRequestSheetState extends State<_JoinRequestSheet> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormSheet(
      title: l10n.nearbyRequestTitle(widget.clubName),
      saveKey: const Key('send-join-request'),
      saveLabel: l10n.nearbyRequestSend,
      onSave: () => Navigator.of(context).pop(_note.text),
      children: [
        AppTextField(
          fieldKey: const Key('join-request-note'),
          controller: _note,
          label: l10n.nearbyRequestNote,
          maxLength: 300,
          maxLines: 3,
        ),
      ],
    );
  }
}
