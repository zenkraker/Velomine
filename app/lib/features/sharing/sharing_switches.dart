import '../../core/widgets/kit_switch.dart';

import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import '../../core/confirm.dart';
import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/badge.dart';
import '../../l10n/generated/app_localizations.dart';
import 'sharing_state.dart';

String _viewName(AppLocalizations l10n, String what) => switch (what) {
  'summary' => l10n.viewSummary,
  'ride' || 'rides' => l10n.shareRides,
  'training' => l10n.shareAnalytics,
  'power-curve' => l10n.coachPowerCurve,
  'route' => l10n.shareRoutes,
  'wellbeing' => l10n.shareWellbeing,
  'plan' => l10n.coachPlan,
  _ => what,
};

/// One visit writes a row for every page part the coach's app read. The log shows them as one line: the rows of one
/// viewer, each within ten minutes of the next, under the newest one's time. [views] come newest first.
List<({String viewer, DateTime at, Set<String> what})> groupViews(
  List<ShareViewResponse> views,
) {
  final visits = <({String viewer, DateTime at, Set<String> what})>[];
  DateTime? last;
  for (final view in views) {
    final same =
        visits.isNotEmpty &&
        visits.last.viewer == view.viewerName &&
        last!.difference(view.at) <= const Duration(minutes: 10);
    if (same) {
      visits.last.what.add(view.what);
    } else {
      visits.add((viewer: view.viewerName, at: view.at, what: {view.what}));
    }
    last = view.at;
  }
  return visits;
}

/// What the member shares with the club's coaches, and who has looked at it: the Club sharing block of Profile's
/// Privacy & sharing card.
class SharingSwitches extends StatelessWidget {
  const SharingSwitches({
    super.key,
    required this.state,
    required this.onChoose,
  });

  final SharingState state;
  final void Function({
    String? rides,
    String? analytics,
    String? routes,
    String? wellbeing,
  })
  onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Sharing with a coach is the rider's decision, so the first time a choice turns on they are told what it
    // gives away; wellbeing is health data and asks for consent. Turning it back off never asks.
    Future<void> askThen(
      String key,
      String from,
      String to,
      String? title,
      String? body,
      void Function(String value) apply,
    ) async {
      if (from == 'none' && to == 'coaches' && title != null && body != null) {
        final agreed = await confirmAction(
          context,
          title: title,
          body: body,
          action: l10n.shareConfirmAction,
          key: Key(key),
        );
        if (!agreed || !context.mounted) return;
      }
      apply(to);
    }

    // One switch per thing shared: on is the club's coaches, off is nobody.
    Widget choice(
      String label,
      String value,
      String key,
      void Function(String value) onChanged, {
      bool enabled = true,
      String? helper,
    }) => KitSwitchListTile(
      key: Key(key),
      title: AppText(label),
      subtitle: helper == null ? null : AppText(helper),
      value: value == 'coaches',
      onChanged: state.save.running || !enabled
          ? null
          : (on) => onChanged(on ? 'coaches' : 'none'),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Row(
          children: [
            Expanded(
              child: AppText(l10n.clubSharingLabel, token: TextToken.caption),
            ),
            AppBadge(l10n.navClub),
          ],
        ),
        if (state.load.running && !state.loaded)
          const LoadingState()
        else ...[
          choice(
            l10n.shareRides,
            state.rides,
            'share-rides',
            (v) => askThen(
              'share-rides-confirm',
              state.rides,
              v,
              l10n.shareStatsConfirmTitle,
              l10n.shareStatsConfirmBody,
              // Training comes with the rides: a coach who sees them sees the numbers built from them.
              (value) => onChoose(rides: value, analytics: value),
            ),
            helper: l10n.shareRidesHelper,
          ),
          choice(
            l10n.shareRoutes,
            state.routes,
            'share-routes',
            (v) => onChoose(routes: v),
            enabled: state.rides != 'none',
            // The design's caption; rides off is why the switch is turned off, so that explains it instead.
            helper: state.rides == 'none'
                ? l10n.routesNeedRides
                : l10n.shareRoutesHelper,
          ),
          choice(
            l10n.shareWellbeing,
            state.wellbeing,
            'share-wellbeing',
            (v) => askThen(
              'share-wellbeing-confirm',
              state.wellbeing,
              v,
              l10n.shareWellbeingConfirmTitle,
              l10n.shareWellbeingConfirmBody,
              (value) => onChoose(wellbeing: value),
            ),
            helper: l10n.shareWellbeingHelper,
          ),
        ],
        if (state.load.failure case final failure?)
          InlineError(
            failureText(l10n, failure),
            key: const Key('sharing-error'),
          ),
        const Divider(),
        AppText(l10n.viewsTitle, token: TextToken.bodyStrong),
        if (state.views.isEmpty)
          AppText(l10n.viewsEmpty)
        else
          for (final visit in groupViews(state.views))
            ListTile(
              dense: true,
              leading: const Icon(
                Icons.visibility_outlined,
                size: AppClub.inlineIcon,
              ),
              title: AppText(visit.viewer),
              // What and when on one line under the name: a trailing date pushed the row past
              // half a card's width. Two Texts, so the log still reads what was looked at.
              subtitle: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: AppText(
                      {for (final what in visit.what) _viewName(l10n, what)}
                          .join(', '),
                    ),
                  ),
                  AppText(' · ${dateTime(visit.at)}'),
                ],
              ),
            ),
      ],
    );
  }
}
