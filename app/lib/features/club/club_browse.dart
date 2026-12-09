import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/drawer_chip.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/loading_state.dart';
import '../bikes/bike_forms.dart';
import 'nearby_clubs_state.dart';
import 'nearby_clubs_view_model.dart';

/// The disciplines a club can name, in the order the kit's chips draw them.
const clubDisciplines = ['road', 'gravel', 'mountain', 'track'];

/// The search field and the discipline chips over the list of clubs; both go to the server, which matches.
class ClubBrowseFilters extends ConsumerStatefulWidget {
  const ClubBrowseFilters({super.key, this.chips = true});

  /// The sheet draws the search alone.
  final bool chips;

  @override
  ConsumerState<ClubBrowseFilters> createState() => _ClubBrowseFiltersState();
}

class _ClubBrowseFiltersState extends ConsumerState<ClubBrowseFilters> {
  late final _search = TextEditingController(
    text: ref.read(nearbyClubsViewModelProvider).search,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notifier = ref.read(nearbyClubsViewModelProvider.notifier);
    final discipline = ref.watch(
      nearbyClubsViewModelProvider.select((s) => s.discipline),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        AppTextField(
          fieldKey: const Key('club-search'),
          controller: _search,
          hint: l10n.browseSearchHint,
          // A counter under the field is not in the kit, so the limit is a formatter.
          inputFormatters: [LengthLimitingTextInputFormatter(100)],
          prefixIcon: const Icon(Icons.search),
          onChanged: notifier.setSearch,
        ),
        if (widget.chips)
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              DrawerChip(
                key: const Key('club-discipline-all'),
                label: l10n.rideFilterAll,
                selected: discipline == null,
                onSelected: () => notifier.setDiscipline(null),
              ),
              for (final d in clubDisciplines)
                DrawerChip(
                  key: Key('club-discipline-$d'),
                  label: bikeKindName(l10n, d),
                  selected: discipline == d,
                  onSelected: () => notifier.setDiscipline(d),
                ),
            ],
          ),
      ],
    );
  }
}

/// The states and rows of the nearby clubs, on the page and in the Browse sheet.
class ClubBrowseList extends ConsumerWidget {
  const ClubBrowseList({
    super.key,
    this.compact = false,
    required this.onSetLocation,
    required this.onJoinOpen,
    required this.onAsk,
    required this.onCancelRequest,
    required this.onJoinCode,
  });

  /// The sheet names the discipline in the line under the name; the page draws it as a tag.
  final bool compact;
  final VoidCallback onSetLocation;
  final void Function(NearbyClubResponse club) onJoinOpen;
  final void Function(NearbyClubResponse club) onAsk;

  /// Tapping "Requested" on the club the rider asked.
  final void Function(String clubName) onCancelRequest;
  final VoidCallback onJoinCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(nearbyClubsViewModelProvider);
    final notifier = ref.read(nearbyClubsViewModelProvider.notifier);
    if (s.locating) return const LoadingState();
    if (s.position == null) {
      return EmptyState(
        key: const Key('nearby-location'),
        icon: Icons.location_on_outlined,
        title: l10n.browseSetLocationTitle,
        message: s.askedDevice
            ? l10n.locationCurrentUnavailable
            : l10n.browseSetLocationBody(NearbyClubsState.radiusKm),
        action: Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton(
              key: const Key('nearby-set-location'),
              onPressed: onSetLocation,
              child: Text(l10n.browseSetLocation),
            ),
            OutlinedButton(
              key: const Key('nearby-use-device'),
              onPressed: notifier.start,
              child: Text(l10n.nearbyUseDevice),
            ),
          ],
        ),
      );
    }
    if (s.load.failure case final failure? when s.clubs.isEmpty) {
      return ErrorState(
        message: failureText(l10n, failure),
        actionKey: const Key('nearby-error'),
        onRetry: s.load.running ? null : notifier.refresh,
      );
    }
    if (s.load.running && s.clubs.isEmpty) {
      return const LoadingState.rows(key: Key('nearby-loading'), count: 2);
    }
    if (s.clubs.isEmpty) {
      return s.isFiltered
          ? EmptyState(
              key: const Key('nearby-empty'),
              message: l10n.browseNoMatch,
            )
          : EmptyState(
              key: const Key('nearby-empty'),
              title: l10n.browseOutOfRangeTitle,
              message: l10n.browseOutOfRangeBody(NearbyClubsState.radiusKm),
            );
    }
    return Column(
      key: const Key('nearby-clubs-list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        for (final club in s.clubs)
          _ClubRow(
            club: club,
            compact: compact,
            requested: s.request?.clubId == club.id,
            busy: s.action.running,
            onJoinOpen: () => onJoinOpen(club),
            onAsk: () => onAsk(club),
            onCancelRequest: () => onCancelRequest(club.name),
            onJoinCode: onJoinCode,
          ),
      ],
    );
  }
}

class _ClubRow extends StatelessWidget {
  const _ClubRow({
    required this.club,
    required this.compact,
    required this.requested,
    required this.busy,
    required this.onJoinOpen,
    required this.onAsk,
    required this.onCancelRequest,
    required this.onJoinCode,
  });

  final NearbyClubResponse club;
  final bool compact;
  final bool requested;
  final bool busy;
  final VoidCallback onJoinOpen;
  final VoidCallback onAsk;
  final VoidCallback onCancelRequest;
  final VoidCallback onJoinCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final discipline = club.discipline == null
        ? null
        : bikeKindName(l10n, club.discipline!);
    final line = [
      ?club.homeBase,
      if (compact) ?discipline,
      l10n.browseRiders(club.memberCount),
      l10n.browseRidesPerWeek(decimal(club.ridesPerWeek, 1)),
      l10n.browseDistance(club.distanceKm.round()),
    ].join(' · ');
    final action = switch (club.joinPolicy) {
      // "Requested" is the ask taking its place; tapping it offers to take the ask back.
      _ when requested => FilledButton.tonal(
        key: Key('requested-${club.id}'),
        style: FilledButton.styleFrom(
          foregroundColor: VelomineColors.of(context).accentStrong,
        ),
        onPressed: busy ? null : onCancelRequest,
        child: Text(l10n.nearbyRequested),
      ),
      'open' => FilledButton.tonal(
        key: Key('join-open-${club.id}'),
        onPressed: busy ? null : onJoinOpen,
        child: Text(l10n.browseJoin),
      ),
      'code' => TextButton(
        key: Key('join-with-code-${club.id}'),
        onPressed: onJoinCode,
        child: Text(l10n.clubJoinWithCode),
      ),
      _ => OutlinedButton(
        key: Key('ask-${club.id}'),
        onPressed: busy ? null : onAsk,
        child: Text(l10n.browseRequest),
      ),
    };
    return AppCard(
      key: Key('nearby-club-${club.id}'),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(club.name, style: theme.textTheme.bodyLarge),
                    if (!compact && discipline != null) AppBadge(discipline),
                  ],
                ),
                Text(
                  line,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          action,
        ],
      ),
    );
  }
}

/// The "Browse clubs" sheet from the page header: the same list under a search, without the chips.
Future<void> showBrowseSheet(
  BuildContext context, {
  required VoidCallback onSetLocation,
  required void Function(NearbyClubResponse club) onJoinOpen,
  required void Function(NearbyClubResponse club) onAsk,
  required void Function(String clubName) onCancelRequest,
  required VoidCallback onJoinCode,
}) => showSheet<void>(
  context,
  builder: (sheet) {
    // A row's action closes the sheet first, so the page behind it shows what came of it.
    void closing(VoidCallback act) {
      Navigator.of(sheet).pop();
      act();
    }

    return SheetFrame(
      title: sheet.l10n.browseClubsTitle,
      children: [
        const ClubBrowseFilters(chips: false),
        ClubBrowseList(
          compact: true,
          onSetLocation: () => closing(onSetLocation),
          onJoinOpen: (club) => closing(() => onJoinOpen(club)),
          onAsk: (club) => closing(() => onAsk(club)),
          onCancelRequest: (name) => closing(() => onCancelRequest(name)),
          onJoinCode: () => closing(onJoinCode),
        ),
      ],
    );
  },
);
