import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/glass_card.dart';
import 'recorder.dart';

/// A ride in progress, shown over every screen but the recorder: the state, the elapsed time and the
/// distance, in tabular figures so they do not jitter. Tapping it opens the recorder.
class LiveRideBanner extends ConsumerWidget {
  const LiveRideBanner({super.key, required this.snapshot});

  final RecorderSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final paused = snapshot.isPaused;
    final state = paused ? l10n.navRecordingPaused : l10n.navRecording;
    final time = stopwatch(snapshot.elapsedS);
    final distance = km(units, snapshot.distanceM);
    return Semantics(
      container: true,
      button: true,
      label: '$state, $time, $distance',
      child: ExcludeSemantics(
        child: GlassCard(
          key: const Key('live-ride-banner'),
          padding: EdgeInsets.zero,
          radius: AppRadius.pill,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => context.push('/record'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppNav.bannerHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    spacing: AppSpacing.md,
                    children: [
                      Icon(
                        paused
                            ? Icons.pause_circle_outline
                            : Icons.fiber_manual_record,
                        size: AppIconSize.medium,
                        color: paused
                            ? scheme.onSecondaryContainer
                            : scheme.error,
                      ),
                      Expanded(
                        child: AppText(
                          state,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          token: TextToken.bodyStrong,
                          color: scheme.onSurface,
                        ),
                      ),
                      AppText(
                        time,
                        key: const Key('live-ride-time'),
                        token: TextToken.cardTitle,
                        color: scheme.onSurface,
                      ),
                      AppText(
                        distance,
                        key: const Key('live-ride-distance'),
                        token: TextToken.cardTitle,
                        color: scheme.onSurface,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
