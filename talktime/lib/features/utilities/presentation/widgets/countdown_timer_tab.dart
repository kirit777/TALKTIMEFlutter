import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/utilities/presentation/providers/utilities_provider.dart';

class CountdownTimerTab extends ConsumerWidget {
  const CountdownTimerTab({super.key});

  static const List<int> _presetMinutes = [1, 3, 5, 10, 15, 25, 30, 60];

  Future<void> _showCustomTimerDialog(
    BuildContext context,
    CountdownTimerNotifier notifier,
    AppLocalizations l10n,
  ) async {
    final TextEditingController minController = TextEditingController(text: '5');
    final TextEditingController secController = TextEditingController(text: '0');

    final Duration? custom = await showDialog<Duration>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(l10n.text('custom_timer')),
          content: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: minController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Min',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: secController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Sec',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(l10n.text('cancel')),
            ),
            FilledButton(
              onPressed: () {
                final int mins =
                    (int.tryParse(minController.text.trim()) ?? 0).clamp(0, 600);
                final int secs =
                    (int.tryParse(secController.text.trim()) ?? 0).clamp(0, 59);
                final Duration d = Duration(minutes: mins, seconds: secs);
                if (d > Duration.zero) {
                  Navigator.of(dialogCtx).pop(d);
                }
              },
              child: Text(l10n.text('apply')),
            ),
          ],
        );
      },
    );

    minController.dispose();
    secController.dispose();
    if (custom != null) {
      notifier.setDuration(custom);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final CountdownTimerState timerState = ref.watch(countdownTimerProvider);
    final CountdownTimerNotifier timerNotifier =
        ref.read(countdownTimerProvider.notifier);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AccessibleCard(
          child: Column(
            children: [
              TextField(
                key: const Key('timer_label_input'),
                decoration: InputDecoration(
                  hintText: l10n.text('timer_label_hint'),
                  prefixIcon: const Icon(Icons.label_outline_rounded),
                  border: const OutlineInputBorder(),
                ),
                onChanged: timerNotifier.setLabel,
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: 210,
                height: 210,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: timerState.progress,
                      strokeWidth: 10,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      color: timerState.isCompleted
                          ? colorScheme.secondary
                          : colorScheme.primary,
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            timerState.formattedRemaining,
                            key: const Key('timer_remaining_text'),
                            style: theme.textTheme.displayMedium?.copyWith(
                              fontSize: 44,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('timer_start_pause_button'),
                      onPressed: timerState.isRunning
                          ? timerNotifier.pause
                          : timerNotifier.start,
                      icon: Icon(
                        timerState.isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        timerState.isRunning
                            ? l10n.text('pause')
                            : l10n.text('start'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('timer_reset_button'),
                      onPressed: timerNotifier.reset,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(
                        l10n.text('reset'),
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
                  l10n.text('speak_timer_alerts'),
                  style: theme.textTheme.titleMedium,
                ),
                value: timerState.speakAlertsEnabled,
                onChanged: timerNotifier.setSpeakAlertsEnabled,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ..._presetMinutes.map((min) {
              final bool selected =
                  timerState.totalDuration.inMinutes == min &&
                      timerState.totalDuration.inSeconds == min * 60;
              return ChoiceChip(
                key: Key('timer_preset_${min}m'),
                label: Text('${min}m'),
                selected: selected,
                onSelected: (_) =>
                    timerNotifier.setDuration(Duration(minutes: min)),
              );
            }),
            ActionChip(
              avatar: const Icon(Icons.tune_rounded, size: 16),
              label: Text(l10n.text('custom_timer')),
              onPressed: () =>
                  _showCustomTimerDialog(context, timerNotifier, l10n),
            ),
          ],
        ),
      ],
    );
  }
}