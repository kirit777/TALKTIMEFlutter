import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_action_button.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/talking_clock/domain/tts_settings.dart';
import 'package:talktime/features/talking_clock/presentation/providers/tts_provider.dart';

class VoiceSettingsScreen extends ConsumerWidget {
  const VoiceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TtsSettingsState ttsState = ref.watch(ttsSettingsProvider);
    final TtsSettingsNotifier ttsNotifier =
        ref.read(ttsSettingsProvider.notifier);
    final HomeDashboardState dashboardState = ref.watch(homeDashboardProvider);
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final AppLanguage language = ref.watch(localeProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final String samplePreviewText = l10n.buildSpokenTimeAnnouncement(
      timestamp: DateTime(2026, 12, 6, 9, 30),
      use24HourFormat: dashboardState.use24HourFormat,
      includeDate: dashboardState.showDate,
      format: ttsState.announcementFormat,
      includeAmPm: ttsState.includeAmPm,
    );

    final List<TtsVoiceOption> matchingVoices = ttsState.availableVoices
        .where(
          (v) => v.locale
              .toLowerCase()
              .startsWith(language.code.toLowerCase()),
        )
        .toList();
    final List<TtsVoiceOption> displayedVoices = matchingVoices.isNotEmpty
        ? matchingVoices
        : ttsState.availableVoices.take(15).toList();

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text(l10n.text('voice_studio_title')),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // 1. Live Sample Phrase & Preview Button
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colorScheme.outline),
                    ),
                    child: Text(
                      '"$samplePreviewText"',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AccessibleActionButton(
                    key: const Key('preview_voice_button'),
                    label: ttsState.isSpeaking
                        ? l10n.text('speaking')
                        : l10n.text('preview_voice'),
                    icon: Icons.play_arrow_rounded,
                    isPrimary: true,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: () {
                      ttsNotifier.speakTime(
                        timestamp: DateTime.now(),
                        use24HourFormat: dashboardState.use24HourFormat,
                        includeDate: dashboardState.showDate,
                        immediate: true,
                        forceChime: ttsState.hourlyChimeEnabled,
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 2. Announcement Format Selection
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.text('announcement_format'),
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _FormatOptionTile(
                    title: l10n.text('format_greeting_time'),
                    selected: ttsState.announcementFormat ==
                        AnnouncementFormat.greetingAndTime,
                    onTap: () => ttsNotifier
                        .setAnnouncementFormat(AnnouncementFormat.greetingAndTime),
                  ),
                  _FormatOptionTile(
                    title: l10n.text('format_concise'),
                    selected:
                        ttsState.announcementFormat == AnnouncementFormat.concise,
                    onTap: () =>
                        ttsNotifier.setAnnouncementFormat(AnnouncementFormat.concise),
                  ),
                  _FormatOptionTile(
                    title: l10n.text('format_detailed'),
                    selected:
                        ttsState.announcementFormat == AnnouncementFormat.detailed,
                    onTap: () => ttsNotifier
                        .setAnnouncementFormat(AnnouncementFormat.detailed),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 3. Speech Rate, Pitch & Volume Sliders
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SliderControlRow(
                    sliderKey: const Key('speech_rate_slider'),
                    label: l10n.text('speech_rate'),
                    valueLabel: '${(ttsState.speechRate * 2.0).toStringAsFixed(2)}x',
                    value: ttsState.speechRate,
                    min: 0.2,
                    max: 1.0,
                    onChanged: ttsNotifier.setSpeechRate,
                  ),
                  const Divider(),
                  _SliderControlRow(
                    sliderKey: const Key('speech_pitch_slider'),
                    label: l10n.text('speech_pitch'),
                    valueLabel: ttsState.speechPitch.toStringAsFixed(2),
                    value: ttsState.speechPitch,
                    min: 0.5,
                    max: 2.0,
                    onChanged: ttsNotifier.setSpeechPitch,
                  ),
                  const Divider(),
                  _SliderControlRow(
                    sliderKey: const Key('speech_volume_slider'),
                    label: l10n.text('speech_volume'),
                    valueLabel: '${(ttsState.speechVolume * 100).round()}%',
                    value: ttsState.speechVolume,
                    min: 0.1,
                    max: 1.0,
                    onChanged: ttsNotifier.setSpeechVolume,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 4. Hourly Chime & AM/PM Toggles
            AccessibleCard(
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    key: const Key('hourly_chime_switch'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.text('hourly_chime'),
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      l10n.text('hourly_chime_desc'),
                      style: theme.textTheme.bodyMedium,
                    ),
                    value: ttsState.hourlyChimeEnabled,
                    onChanged: ttsNotifier.setHourlyChimeEnabled,
                  ),
                  const Divider(),
                  SwitchListTile.adaptive(
                    key: const Key('include_am_pm_switch'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.text('include_am_pm'),
                      style: theme.textTheme.titleMedium,
                    ),
                    value: ttsState.includeAmPm,
                    onChanged: ttsNotifier.setIncludeAmPm,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 5. Installed Device TTS Voices
            AccessibleCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.text('installed_voices'),
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh voices',
                        onPressed: ttsNotifier.refreshInstalledVoices,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _FormatOptionTile(
                    title: l10n.text('system_default_voice'),
                    selected: ttsState.selectedVoice == null,
                    onTap: () => ttsNotifier.selectVoice(null),
                  ),
                  ...displayedVoices.map(
                    (voice) => _FormatOptionTile(
                      title: voice.displayLabel,
                      selected: ttsState.selectedVoice == voice,
                      onTap: () => ttsNotifier.selectVoice(voice),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormatOptionTile extends StatelessWidget {
  const _FormatOptionTile({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? colorScheme.primary.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outline.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SliderControlRow extends StatelessWidget {
  const _SliderControlRow({
    required this.sliderKey,
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final Key sliderKey;
  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
            ),
            Text(
              valueLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        Slider(
          key: sliderKey,
          value: value,
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}