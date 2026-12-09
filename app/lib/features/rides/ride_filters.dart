import 'dart:async';

import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_text_field.dart';
import 'rides_state.dart';
import '../../core/timing.dart';

/// The search field and the date range button above the ride list. The text stays in this widget while
/// the member types; the list is asked once they pause, so a word is not searched letter by letter.
class RideFilters extends StatefulWidget {
  const RideFilters({
    super.key,
    required this.query,
    required this.dateRange,
    required this.onQuery,
    required this.onDateRange,
    this.type,
  });

  /// The words the list is filtered by now.
  final String query;
  final DateSpan? dateRange;
  final ValueChanged<String> onQuery;
  final ValueChanged<DateSpan?> onDateRange;

  /// The Type menu, drawn between the search and the dates on a wide screen.
  final Widget? type;

  @override
  State<RideFilters> createState() => _RideFiltersState();
}

class _RideFiltersState extends State<RideFilters> {
  static const _pause = AppTiming.searchDebounce;

  late final TextEditingController _controller = TextEditingController(
    text: widget.query,
  );
  Timer? _timer;

  @override
  void didUpdateWidget(RideFilters oldWidget) {
    super.didUpdateWidget(oldWidget);
    // "Clear filters" empties the field from outside.
    if (widget.query != oldWidget.query &&
        widget.query != _controller.text.trim()) {
      _controller.text = widget.query;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _typed(String value) {
    _timer?.cancel();
    _timer = Timer(_pause, () => widget.onQuery(value));
    setState(() {});
  }

  void _submitted(String value) {
    _timer?.cancel();
    widget.onQuery(value);
  }

  void _clear() {
    _timer?.cancel();
    _controller.clear();
    widget.onQuery('');
    setState(() {});
  }

  Future<void> _pickDates() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final current = widget.dateRange;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: today,
      initialDateRange: current == null
          ? null
          : DateTimeRange(start: current.from, end: current.to),
    );
    if (picked == null || !mounted) return;
    widget.onDateRange((from: picked.start, to: picked.end));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final range = widget.dateRange;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final search = Expanded(
              child: AppTextField(
                fieldKey: const Key('ride-search'),
                controller: _controller,
                textInputAction: TextInputAction.search,
                onChanged: _typed,
                onDone: _submitted,
                label: l10n.rideFilterSearch,
                hint: l10n.rideFilterSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        key: const Key('ride-search-clear'),
                        tooltip: l10n.rideFilterClearSearch,
                        onPressed: _clear,
                        icon: const Icon(Icons.close),
                      ),
              ),
            );
            final buttons = [
              ?widget.type,
              FilledButton.icon(
                key: const Key('ride-dates'),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainer,
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                ),
                onPressed: _pickDates,
                icon: const Icon(Icons.calendar_today_outlined),
                label: AppText(l10n.rideFilterDatesTooltip),
              ),
            ];
            // A narrow window cannot hold the search and both buttons side by side.
            if (constraints.maxWidth < AppBreakpoint.compactWidth * 1.5) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  Row(children: [search]),
                  Wrap(spacing: AppSpacing.sm, children: buttons),
                ],
              );
            }
            return Row(spacing: AppSpacing.sm, children: [search, ...buttons]);
          },
        ),
        if (range != null)
          InputChip(
            key: const Key('ride-dates-chip'),
            label: AppText(
              l10n.rideDateRange(dateOnly(range.from), dateOnly(range.to)),
            ),
            deleteButtonTooltipMessage: l10n.rideFilterRemoveDates,
            onPressed: _pickDates,
            onDeleted: () => widget.onDateRange(null),
          ),
      ],
    );
  }
}
