import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/utilities/presentation/providers/utilities_provider.dart';

class StopwatchTab extends ConsumerWidget {
  const StopwatchTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StopwatchState swState = ref.watch(stopwatchProvider);
    final StopwatchNotifier swNotifier = ref.read(stopwatchProvider.notifier);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AccessibleCard(
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.md),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  StopwatchState.formatDuration(swState.elapsed),
                  key: const Key('stopwatch_readout_text'),
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 58,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('stopwatch_primary_button'),
                      onPressed: swState.isRunning
                          ? swNotifier.pause
                          : swNotifier.start,
                      icon: Icon(
                        swState.isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        swState.isRunning
                            ? l10n.text('pause')
                            : swState.elapsed > Duration.zero
                                ? l10n.text('resume')
                                : l10n.text('start'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('stopwatch_secondary_button'),
                      onPressed: swState.isRunning
                          ? swNotifier.recordLap
                          : swState.elapsed > Duration.zero
                              ? swNotifier.reset
                              : null,
                      icon: Icon(
                        swState.isRunning
                            ? Icons.flag_rounded
                            : Icons.refresh_rounded,
                      ),
                      label: Text(
                        swState.isRunning
                            ? l10n.text('lap')
                            : l10n.text('reset'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.text('speak_laps'),
                  style: theme.textTheme.titleMedium,
                ),
                value: swState.speakLapsAloud,
                onChanged: swNotifier.setSpeakLapsAloud,
              ),
            ],
          ),
        ),
        if (swState.laps.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          AccessibleCard(
            child: Column(
              children: swState.laps.map((lap) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Lap ${lap.lapNumber}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '+${StopwatchState.formatDuration(lap.lapSplit)}',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        StopwatchState.formatDuration(lap.totalElapsed),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}