import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/scheduler/domain/announcement_schedule.dart';
import 'package:talktime/features/scheduler/presentation/providers/scheduler_provider.dart';
import 'package:talktime/features/talking_clock/presentation/providers/tts_provider.dart';
import 'package:talktime/features/talking_clock/services/tts_service.dart';

class AnnouncementHistoryScreen extends ConsumerWidget {
  const AnnouncementHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SchedulerState schedulerState = ref.watch(schedulerProvider);
    final SchedulerNotifier schedulerNotifier =
        ref.read(schedulerProvider.notifier);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text(l10n.text('announcement_history')),
        ),
        actions: [
          if (schedulerState.history.isNotEmpty)
            IconButton(
              tooltip: l10n.text('clear_history'),
              icon: const Icon(Icons.delete_sweep_rounded),
              onPressed: schedulerNotifier.clearHistory,
            ),
        ],
      ),
      body: SafeArea(
        child: schedulerState.history.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    l10n.text('no_history'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: schedulerState.history.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final AnnouncementHistoryEntry entry =
                      schedulerState.history[index];
                  final String formattedTime =
                      DateFormat('MMM d, h:mm a').format(entry.timestamp);
                  final String badge = entry.scheduleName != null
                      ? '${entry.sourceType.label} • ${entry.scheduleName}'
                      : entry.sourceType.label;

                  return AccessibleCard(
                    onTap: () {
                      final AppLanguage lang =
                          AppLanguage.fromCode(entry.languageCode);
                      final ttsSettings = ref.read(ttsSettingsProvider);
                      ref.read(ttsServiceProvider).speakImmediate(
                            SpeechRequest(
                              text: entry.spokenText,
                              ttsLocale: lang.ttsLocale,
                              rate: ttsSettings.speechRate,
                              pitch: ttsSettings.speechPitch,
                              volume: ttsSettings.speechVolume,
                              voice: ttsSettings.selectedVoice,
                            ),
                          );
                    },
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$badge • $formattedTime',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                entry.spokenText,
                                style: theme.textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.replay_rounded,
                          color: colorScheme.primary,
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}