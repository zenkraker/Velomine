import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/hooks.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/generated/app_localizations.dart';
import '../recording/recording_plan.dart';
import 'activities_tabs.dart';
import 'next_view_model.dart';

/// Next: what the rider can start. Today's training session, the club activities they joined on their day, the
/// routes they chose with "Ride this", and a plain recording. Start opens the recorder with the item attached; on
/// the web and on iOS there is no recorder, so a route item offers its GPX file instead.
class NextScreen extends ConsumerWidget {
  const NextScreen({super.key});

  /// The ride type an activity started from a route is set to: gravel and mixed routes record as gravel.
  static String rideTypeOf(String surface) => switch (surface) {
    'gravel' || 'mixed' => 'gravel',
    'mountain' => 'mountain',
    _ => 'road',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(nextViewModelProvider);
    final vm = ref.read(nextViewModelProvider.notifier);
    final next = s.next;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth;
    final nothingPlanned =
        next != null &&
        next.training == null &&
        next.clubActivities.isEmpty &&
        next.routes.isEmpty;
    return PageScaffold(
      title: l10n.navNext,
      parent: l10n.navActivities,
      subtitle: l10n.nextSubtitle,
      primaryAction: s.canRecord
          ? FilledButton.icon(
              key: const Key('just-ride'),
              onPressed: () => context.push('/record'),
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.nextJustRide),
            )
          : null,
      children: [
        if (!wide) const ActivitiesTabs(location: '/next'),
        if (next == null && s.loading) const LoadingState(),
        if (next == null && s.failure != null)
          ErrorState(message: failureText(l10n, s.failure!), onRetry: vm.load),
        if (next != null) ...[
          if (next.training case final training?)
            _nextCard(
              context,
              key: const Key('next-training'),
              icon: Icons.fitness_center,
              title: Localizations.localeOf(context).languageCode == 'it'
                  ? training.italianName
                  : training.englishName,
              body: l10n.nextTrainingBody(training.minutes),
              actions: [
                if (s.canRecord)
                  _startButton(
                    context,
                    () => context.push(
                      '/record',
                      extra: const RecordingPlan(rideType: 'road'),
                    ),
                  ),
              ],
            ),
          for (final activity in next.clubActivities)
            _nextCard(
              context,
              key: Key('next-club-${activity.id}'),
              icon: Icons.groups_outlined,
              title: activity.title,
              facts: [
                l10n.nextClubMeeting(
                  TimeOfDay.fromDateTime(activity.startsAt.toLocal())
                      .format(context),
                  activity.meetingName,
                ),
                _paceName(l10n, activity.pace),
                ?activity.routeName,
              ],
              actions: [
                if (s.canRecord)
                  _startButton(
                    context,
                    () => context.push(
                      '/record',
                      extra: const RecordingPlan(rideType: 'road'),
                    ),
                  ),
                if (!s.canRecord && activity.routeId != null)
                  _downloadButton(context, ref, activity.routeId!),
              ],
            ),
          for (final route in next.routes)
            _nextCard(
              context,
              key: Key('next-route-${route.id}'),
              icon: Icons.route,
              title: route.name,
              facts: [
                [
                  km(units, route.distanceM),
                  if (route.climbingM != null)
                    elevation(units, route.climbingM),
                ].join(' · '),
                _surfaceName(l10n, route.surface),
              ],
              actions: [
                if (s.canRecord)
                  _startButton(
                    context,
                    () => context.push(
                      '/record',
                      extra: RecordingPlan(
                        rideType: rideTypeOf(route.surface),
                        followedRouteId: route.id,
                      ),
                    ),
                  )
                else
                  _downloadButton(context, ref, route.id),
                TextButton(
                  key: Key('next-remove-${route.id}'),
                  onPressed: () => vm.removeRoute(route.id),
                  child: Text(l10n.nextRemoveRoute),
                ),
              ],
            ),
          if (nothingPlanned)
            EmptyState(
              key: const Key('next-empty-day'),
              message: l10n.nextEmptyDay,
              icon: Icons.event_available_outlined,
            ),
          if (s.failure != null) InlineError(failureText(l10n, s.failure!)),
        ],
        if (!s.canRecord)
          EmptyState(
            key: const Key('next-phone-only'),
            message: l10n.nextPhoneOnly,
            icon: Icons.phone_android,
          ),
        // Always there, even when the plan could not be loaded: a plain recording needs no plan.
        _nextCard(
          context,
          key: const Key('next-just-ride'),
          icon: Icons.directions_bike_outlined,
          title: l10n.nextJustRide,
          facts: [l10n.nextJustRideBody],
          actions: [
            if (s.canRecord)
              _startButton(context, () => context.push('/record')),
          ],
        ),
      ],
    );
  }

  static String _paceName(AppLocalizations l10n, String pace) => switch (pace) {
    'easy' => l10n.ridePaceEasy,
    'fast' => l10n.ridePaceFast,
    _ => l10n.ridePaceSteady,
  };

  static String _surfaceName(AppLocalizations l10n, String surface) =>
      switch (surface) {
        'gravel' => l10n.routeSurfaceGravel,
        'mountain' => l10n.routeSurfaceMountain,
        'mixed' => l10n.routeSurfaceMixed,
        _ => l10n.routeSurfaceRoad,
      };
}

/// One thing the rider can ride: a title, its facts, what it means in a sentence, and its actions in the foot.
Widget _nextCard(
  BuildContext context, {
  required Key key,
  required IconData icon,
  required String title,
  List<String> facts = const [],
  String? body,
  List<Widget> actions = const [],
}) {
  final scheme = Theme.of(context).colorScheme;
  final text = Theme.of(context).textTheme;
  return AppCard(
    key: key,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Row(
          spacing: AppSpacing.md,
          children: [
            Icon(
              icon,
              color: scheme.onSurfaceVariant,
              size: AppIconSize.medium,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall),
                  for (final fact in facts)
                    Text(
                      fact,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (body != null) Text(body, style: text.bodySmall),
                ],
              ),
            ),
          ],
        ),
        if (actions.isNotEmpty)
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            children: actions,
          ),
      ],
    ),
  );
}

Widget _startButton(BuildContext context, VoidCallback onPressed) =>
    TextButton(onPressed: onPressed, child: Text(context.l10n.nextStart));

/// The route's GPX file, handed to the system browser, which saves it.
Widget _downloadButton(BuildContext context, WidgetRef ref, String id) =>
    TextButton(
      onPressed: () async {
        final path = await ref
            .read(nextViewModelProvider.notifier)
            .downloadPath(id);
        if (path == null || !context.mounted) return;
        await ref.read(linkOpenerProvider)(
          Uri.parse('${ref.read(sessionProvider).serverUrl}$path'),
        );
      },
      child: Text(context.l10n.nextDownloadRoute),
    );
