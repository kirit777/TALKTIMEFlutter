import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_action_button.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/voice_control/presentation/providers/voice_control_provider.dart';

class VoiceControlScreen extends ConsumerStatefulWidget {
  const VoiceControlScreen({super.key});

  @override
  ConsumerState<VoiceControlScreen> createState() => _VoiceControlScreenState();
}

class _VoiceControlScreenState extends ConsumerState<VoiceControlScreen> {
  final TextEditingController _commandController = TextEditingController();

  static const List<String> _exampleCommands = [
    'What time is it?',
    'Next announcement',
    'Next reminder',
    'Start timer for 5 minutes',
    'Switch watch face',
    'Turn on talking clock',
  ];

  @override
  void dispose() {
    _commandController.dispose();
    super.dispose();
  }

  void _runTypedCommand(VoiceControlNotifier notifier) {
    final String text = _commandController.text.trim();
    if (text.isEmpty) return;
    _commandController.clear();
    notifier.executeTranscript(text);
  }

  @override
  Widget build(BuildContext context) {
    final VoiceControlState voiceState = ref.watch(voiceControlProvider);
    final VoiceControlNotifier voiceNotifier =
        ref.read(voiceControlProvider.notifier);
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text(
            l10n.text('voice_control_title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // 1. Microphone Trigger Card
            AccessibleCard(
              child: Column(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: voiceState.isListening
                          ? colorScheme.error.withValues(alpha: 0.16)
                          : colorScheme.primary.withValues(alpha: 0.16),
                      border: Border.all(
                        color: voiceState.isListening
                            ? colorScheme.error
                            : colorScheme.primary,
                        width: 2.5,
                      ),
                    ),
                    child: Icon(
                      voiceState.isListening
                          ? Icons.graphic_eq_rounded
                          : Icons.mic_rounded,
                      size: 40,
                      color: voiceState.isListening
                          ? colorScheme.error
                          : colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    voiceState.isListening
                        ? l10n.text('listening_now')
                        : l10n.text('voice_control_subtitle'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (voiceState.liveTranscript.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '"${voiceState.liveTranscript}"',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (voiceState.lastExecutedResponse != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        voiceState.lastExecutedResponse!,
                        key: const Key('voice_command_response_text'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  if (voiceState.permissionDenied) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.text('mic_permission_denied'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  AccessibleActionButton(
                    key: const Key('voice_listen_toggle_button'),
                    label: voiceState.isListening
                        ? l10n.text('stop_listening')
                        : l10n.text('tap_to_listen'),
                    icon: voiceState.isListening
                        ? Icons.stop_rounded
                        : Icons.mic_rounded,
                    isPrimary: true,
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    onPressed: voiceNotifier.toggleListening,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 2. Direct Text-Command Input Fallback
            AccessibleCard(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('voice_text_command_input'),
                      controller: _commandController,
                      decoration: InputDecoration(
                        hintText: l10n.text('type_command_hint'),
                        border: const OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _runTypedCommand(voiceNotifier),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton(
                    key: const Key('voice_run_command_button'),
                    onPressed: () => _runTypedCommand(voiceNotifier),
                    child: Text(l10n.text('run_command')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 3. One-Tap Example Voice Commands
            Text(
              l10n.text('voice_commands_examples'),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _exampleCommands.map((cmd) {
                return ActionChip(
                  key: Key('example_cmd_$cmd'),
                  avatar: const Icon(Icons.record_voice_over_rounded, size: 16),
                  label: Text(cmd),
                  onPressed: () => voiceNotifier.executeTranscript(cmd),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}