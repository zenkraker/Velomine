import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'app_text.dart';

import '../tokens.dart';
import 'app_card.dart';
import 'card_link.dart';

/// One fact on a card: a title, one big number with its unit, one sentence that explains it and,
/// at most, one link to the page that shows the details.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    this.title,
    required this.value,
    this.unit,
    this.sentence,
    this.state,
    this.stateCare = false,
    this.link,
    this.onLink,
    this.valueKey,
    this.compact = false,
    this.onTap,
  });

  /// The card's name; null when a heading above the card already says it.
  final String? title;
  final String value;

  /// The unit beside the number, in the muted caption size.
  final String? unit;

  /// What the number means for the rider. It wraps.
  final String? sentence;

  /// A word such as "Go easy", shown as a chip after the number.
  final String? state;

  /// A state that asks for care is drawn in the signal colour.
  final bool stateCare;

  /// The name of the detail page, with an arrow. It and [onLink] come together.
  final String? link;
  final VoidCallback? onLink;

  /// A key on the number alone, for a test that reads it.
  final Key? valueKey;

  /// A card drawn narrow, two across on a phone: its number drops from the kpi size to the stat size.
  final bool compact;

  /// Makes the whole card open the page that answers the next question, for a card with no link.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          if (title case final title?)
            AppText(title, token: TextToken.cardTitle),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppText.rich(
                TextSpan(
                  children: [
                    AppSpan(
                      context,
                      text: value,
                      token: compact
                          ? TextToken.stat
                          : TextToken.kpiFor(MediaQuery.sizeOf(context).width),
                    ),
                    if (unit case final unit?)
                      AppSpan(
                        context,
                        text: ' $unit',
                        token: TextToken.caption,
                        color: scheme.onSurfaceVariant,
                      ),
                  ],
                ),
                key: valueKey,
              ),
              if (state case final state?) _StateChip(state, care: stateCare),
            ],
          ),
          if (sentence case final sentence?)
            AppText(
              sentence,
              token: TextToken.body,
              color: scheme.onSurfaceVariant,
            ),
          if (link case final link?) CardLink(link, onPressed: onLink),
        ],
      ),
    );
  }
}

/// The cards of one summary row: equal height, four across on a desktop window, two on a tablet and
/// one under the other on a phone. It holds [StatCard]s only: a chart card would break the row.
class StatCardRow extends StatelessWidget {
  const StatCardRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final perRow = width >= AppBreakpoint.expandedWidth
        ? 4
        : width >= AppBreakpoint.compactWidth
        ? 2
        : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        for (var i = 0; i < children.length; i += perRow)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [
                for (final card in children.skip(i).take(perRow))
                  Expanded(child: card),
              ],
            ),
          ),
      ],
    );
  }
}

/// A secondary number with the name of what it counts, inside a chart card.
class StatFigure extends StatelessWidget {
  const StatFigure({
    super.key,
    required this.label,
    required this.value,
    this.valueKey,
  });

  final String label;
  final String value;

  /// A key on the number alone, for a test that reads it.
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs / 2,
      children: [
        AppText(
          label,
          token: TextToken.caption,
          color: scheme.onSurfaceVariant,
        ),
        AppText(value, key: valueKey, token: TextToken.stat),
      ],
    );
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip(this.label, {required this.care});

  final String label;
  final bool care;

  @override
  Widget build(BuildContext context) {
    final colors = VelomineColors.of(context);
    return Container(
      height: AppStatCard.stateHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: care ? colors.signalSoft : colors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: AppText(
        label,
        // A compact status pill is `axis`.
        token: TextToken.axis,
        color: care ? colors.signal : colors.onAccentSoft,
      ),
    );
  }
}
