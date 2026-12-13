import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text.dart';
import 'training_text.dart';

/// One day of a week's plan as a card: the weekday (marked today) and how it went, its length, its name and one line of
/// what stands out. The rider's Training page and a coach's view of the athlete draw the same card, each with its own
/// words for the state and the line.
class SessionDayCard extends StatelessWidget {
  const SessionDayCard({
    super.key,
    required this.date,
    required this.today,
    required this.minutes,
    required this.name,
    this.state,
    this.line,
    this.onTap,
  });

  final DateTime date;
  final DateTime today;
  final int minutes;
  final String name;

  /// How the session is going, in words, or null for a planned one.
  final String? state;

  /// What stands out about the session, or null for none.
  final String? line;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final day = weekdayLong(l10n, date);
    final caption = [
      DateUtils.isSameDay(date, today) ? l10n.trainingTodayCaption(day) : day,
      ?state,
    ].join(' · ');
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: AppText(
                  caption,
                  token: TextToken.caption,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              AppText(
                sessionLength(minutes),
                token: TextToken.caption,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          AppText(name, token: TextToken.cardTitle),
          if (line case final line?)
            AppText(
              line,
              token: TextToken.body,
              color: scheme.onSurfaceVariant,
            ),
        ],
      ),
    );
  }
}
