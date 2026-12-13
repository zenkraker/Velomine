import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/units.dart';
import '../../core/widgets/card_link.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/format.dart';
import '../rides/ride_type_chips.dart';
import 'ftp_history_sheet.dart';
import 'power_summary.dart';
import 'progress_data.dart';
import 'progress_filter_sheet.dart';
import '../accounts/ftp_source_text.dart';
import 'progress_tabs.dart';
import 'progress_view_models.dart';

/// Progress → Power answers "What is my power profile?": FTP, critical power and the VO2max estimate
/// above the power curve and the best efforts.
class PowerScreen extends ConsumerWidget {
  const PowerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filters = ref.watch(progressFiltersViewModelProvider);
    final power = ref.watch(powerCurveViewModelProvider);
    final units = ref.watch(unitsChoiceViewModelProvider);

    listenUserMessages(
      ref,
      context,
      powerCurveViewModelProvider.select((s) => s.messages),
      ref.read(powerCurveViewModelProvider.notifier).messageShown,
    );

    final failure = power.load.failure;
    return PageScaffold(
      switcher: progressSwitcher(context, '/progress/power'),
      title: l10n.metricPower,
      parent: l10n.navProgress,
      primaryAction: sportMenu(context, ref, filters.discipline),
      menu: PageMenu(
        buttonKey: const Key('power-actions'),
        badge: filters.discipline != null,
        entries: [
          PageMenuEntry(
            key: const Key('power-filter'),
            icon: Icons.filter_list,
            label: l10n.progressFilterTitle,
            onSelected: () => showProgressFilterSheet(context),
          ),
          PageMenuEntry(
            key: const Key('power-ftp-history'),
            icon: Icons.history,
            label: l10n.ftpHistory,
            onSelected: () {
              final data = ref.read(progressDataProvider);
              showFtpHistorySheet(context, data.ftpHistory, data.ftpRideDates);
            },
          ),
        ],
      ),
      children: [
        if (failure != null)
          ErrorState(
            message: failureText(l10n, failure),
            onRetry: ref.read(powerCurveViewModelProvider.notifier).load,
            actionKey: const Key('power-error'),
          ),
        // The first load: the page is not blank while the curve arrives.
        if (power.load.running && power.load.value == null)
          const LoadingState(key: Key('power-loading')),
        // No ride with power in the longest range the server reads (not just the range shown): there is no power meter
        // to show, and only an FTP the rider set themselves has a card. A shorter range with none shows the page empty.
        if (power.load.value case final curve?
            when !(power.anyPower ?? curve.hasPower)) ...[
          if (curve.currentFtpW != null)
            PowerFtpCard(
              curve: curve,
              ftpNote: ftpSourceNote(
                l10n,
                power.history,
                rideDate: power.ftpRideDate,
              ),
              onOpenRide: switch (power.history.firstOrNull?.rideId) {
                final id? => () => context.push('/rides/$id'),
                null => null,
              },
              onChange: () => context.push('/condition'),
            ),
          EmptyState(
            key: const Key('power-no-meter'),
            icon: Icons.bolt,
            title: l10n.powerNoMeterTitle,
            message: l10n.powerNoMeterBody,
            action: CardLink(
              l10n.powerNoMeterLink,
              key: const Key('power-no-meter-condition'),
              onPressed: () => context.push('/condition'),
            ),
          ),
        ] else if (power.load.value case final curve?)
          PowerSummary(
            units: units,
            onChange: () => context.push('/condition'),
            onChangeCriticalPower: () =>
                context.push('/condition?at=critical-power'),
            curve: curve,
            days: filters.powerDays,
            onDays: (days) async => ref
                .read(progressFiltersViewModelProvider.notifier)
                .setPowerDays(days),
            onUseFtp: (watts) =>
                ref.read(powerCurveViewModelProvider.notifier).useFtp(watts),
            ftpNote: ftpSourceNote(
              l10n,
              power.history,
              rideDate: power.ftpRideDate,
            ),
            ftpRideId: power.history.firstOrNull?.rideId,
            ftpCaption: [
              if (filters.discipline case final discipline?)
                disciplineName(l10n, discipline),
              if (power.history.firstOrNull case final newest?)
                monthDay(power.ftpRideDate ?? newest.setAt),
            ].join(' · '),
            onOpenRide: (id) => context.push('/rides/$id'),
          ),
      ],
    );
  }
}
