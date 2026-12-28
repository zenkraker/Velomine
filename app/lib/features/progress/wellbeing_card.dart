import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:velomine_api/api.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/widgets/area_chart.dart';
import '../../core/tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/segmented_control.dart';

/// What a check-in says: six numbers from 1 to 5, in the order the server stores them.
typedef CheckInScores = ({
  int fatigue,
  int soreness,
  int mood,
  int stress,
  int motivation,
  int sleep,
});

/// Asks how the rider feels, in a sheet. Returns the six numbers, or null when the sheet is dismissed.
Future<CheckInScores?> showCheckInSheet(BuildContext context) =>
    showSheet(context, builder: (_) => const _CheckInSheet());

class _CheckInSheet extends StatefulWidget {
  const _CheckInSheet();

  @override
  State<_CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends State<_CheckInSheet> {
  final _values = <String, int>{
    'sleep': 3,
    'fatigue': 3,
    'soreness': 3,
    'mood': 3,
    'stress': 3,
    'motivation': 3,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormSheet(
      title: l10n.wellbeingToday,
      saveKey: const Key('wellbeing-save'),
      saveLabel: l10n.wellbeingSave,
      onSave: () => Navigator.pop(context, (
        fatigue: _values['fatigue']!,
        soreness: _values['soreness']!,
        mood: _values['mood']!,
        stress: _values['stress']!,
        motivation: _values['motivation']!,
        sleep: _values['sleep']!,
      )),
      children: [
        for (final (id, label) in [
          ('sleep', l10n.wellbeingSleep),
          ('fatigue', l10n.wellbeingFatigue),
          ('soreness', l10n.wellbeingSoreness),
          ('mood', l10n.wellbeingMood),
          ('stress', l10n.wellbeingStress),
          ('motivation', l10n.wellbeingMotivation),
        ])
          _ScoreRow(
            label: label,
            keyName: id,
            value: _values[id]!,
            onChanged: (v) => setState(() => _values[id] = v),
          ),
      ],
    );
  }
}

/// What the page is before the rider agrees: the whole page, with no form, no readiness and no trend, and nothing saved
/// until the one button is pressed.
class WellbeingConsentCard extends StatelessWidget {
  const WellbeingConsentCard({
    super.key,
    required this.onConsent,
    required this.saving,
  });

  final Future<bool> Function() onConsent;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EmptyState(
      key: const Key('wellbeing-consent-card'),
      icon: Icons.favorite_outline,
      title: l10n.wellbeingConsentTitle,
      message: l10n.wellbeingConsentBody,
      action: FilledButton(
        key: const Key('wellbeing-consent'),
        onPressed: saving ? null : onConsent,
        child: AppText(l10n.wellbeingConsentAction),
      ),
    );
  }
}

/// The daily check-in: today's scores and how the rider felt over two weeks.
/// Checking in is the page's own action, so the card only says what is stored.
class WellbeingCard extends StatelessWidget {
  const WellbeingCard({
    super.key,
    required this.wellbeing,
    required this.checkIns,
    required this.onEdit,
    required this.saving,
  });

  final WellbeingResponse? wellbeing;
  final CheckInsResponse? checkIns;

  /// Opens the check-in sheet, from the card's Edit.
  final VoidCallback onEdit;
  final bool saving;

  /// The last two weeks of check-ins, the oldest first.
  static List<CheckInResponse> _days(CheckInsResponse checkIns) =>
      checkIns.checkIns.reversed.take(14).toList().reversed.toList();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final wellbeing = this.wellbeing;
    final days = checkIns == null
        ? const <CheckInResponse>[]
        : _days(checkIns!);

    if (wellbeing == null) {
      return const SizedBox.shrink();
    }

    final today = wellbeing.today;

    return SectionCard(
      key: const Key('wellbeing-card'),
      title: l10n.wellbeingHowYouFeel,
      children: [
        if (today != null) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(l10n.wellbeingSaved, token: TextToken.cardTitle),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.lg,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _Score(
                          label: l10n.wellbeingFatigue,
                          value: today.fatigue,
                        ),
                        _Score(
                          label: l10n.wellbeingSoreness,
                          value: today.soreness,
                        ),
                        _Score(label: l10n.wellbeingMood, value: today.mood),
                        _Score(
                          label: l10n.wellbeingStress,
                          value: today.stress,
                        ),
                        _Score(
                          label: l10n.wellbeingMotivation,
                          value: today.motivation,
                        ),
                        // A check-in saved before sleep was asked has none: no sleep is not a zero.
                        if (today.sleep.orElse(null) case final sleep?)
                          _Score(label: l10n.wellbeingSleep, value: sleep),
                      ],
                    ),
                  ],
                ),
              ),
              // Flexible, so a long label wraps beside the scores instead of pushing them out of the card.
              Flexible(
                child: TextButton(
                  key: const Key('wellbeing-edit'),
                  onPressed: onEdit,
                  child: AppText(l10n.wellbeingEdit),
                ),
              ),
            ],
          ),
        ] else if (days.isNotEmpty)
          AppText(l10n.wellbeingNoToday, token: TextToken.caption),
        if (days.isEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          // Consented, but nothing said yet: the history says there is nothing rather than vanishing,
          // and it is the one place that says it.
          if (checkIns != null && today == null)
            EmptyState(
              key: const Key('wellbeing-empty'),
              message: l10n.wellbeingNoToday,
              framed: false,
            ),
        ] else ...[
          const SizedBox(height: AppSpacing.lg),
          AppText(l10n.wellbeingHistory14, token: TextToken.bodyStrong),
          // What the line says in words, as the design puts it above the trend.
          if (_feelSentence(today, days) case (final todayScore, final usual))
            AppText(
              l10n.wellbeingFeelSentence(todayScore, usual),
              key: const Key('wellbeing-feel-sentence'),
              token: TextToken.caption,
            ),
          const SizedBox(height: AppSpacing.xs),
          // Two weeks of how the rider felt, as a line: the latest point carries today's score. The design
          // draws the trend, not a row per day.
          AreaChart(
            key: const Key('wellbeing-history-chart'),
            values: [for (final checkIn in days) _feelScore(checkIn)],
            labels: [
              for (final checkIn in days)
                monthDay(checkIn.date, locale: locale),
            ],
            format: (value) => decimal(value, 1),
            semanticLabel: l10n.wellbeingHistory14,
            emptyMessage: l10n.wellbeingNoToday,
            height: AppProgress.fitnessChartHeight,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        AppText(
          l10n.wellbeingPrivateNotes,
          key: const Key('wellbeing-private-notes'),
          token: TextToken.caption,
        ),
      ],
    );
  }
}

class _Score extends StatelessWidget {
  const _Score({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) =>
      AppText('$label $value', token: TextToken.caption);
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({
    required this.label,
    required this.keyName,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String keyName;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        SizedBox(
          width: AppProgress.scoreLabelWidth,
          child: AppText(label, token: TextToken.caption),
        ),
        Expanded(
          child: SegmentedControl<int>(
            buttonKey: Key('wellbeing-$keyName'),
            segments: [
              for (var i = 1; i <= 5; i++)
                ButtonSegment(value: i, label: AppText('$i')),
            ],
            selected: value,
            onChanged: onChanged,
          ),
        ),
      ],
    ),
  );
}

/// Today's feel and the rider's usual one, one decimal each, as the card's sentence reads them.
/// The usual one is the mean of every saved day that has a score; a missing side is a dash.
(String, String) _feelSentence(
  CheckInResponse? today,
  List<CheckInResponse> days,
) {
  final todayScore = today == null ? '–' : decimal(_feelScore(today), 1);
  if (days.isEmpty) return (todayScore, '–');
  final mean = days.map(_feelScore).reduce((a, b) => a + b) / days.length;
  return (todayScore, decimal(mean, 1));
}

/// How the rider felt that day, 5 the best: the same mean the server's readiness uses, so tired, sore and stressed count
/// the other way round, and sleep joins when the check-in has it.
double _feelScore(CheckInResponse checkIn) {
  final good = [
    checkIn.mood,
    checkIn.motivation,
    ?checkIn.sleep.orElse(null),
    6 - checkIn.fatigue,
    6 - checkIn.soreness,
    6 - checkIn.stress,
  ];
  return good.reduce((a, b) => a + b) / good.length;
}
