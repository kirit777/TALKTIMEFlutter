import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/features/settings/presentation/providers/backup_restore_provider.dart';

class BackupRestoreSheet extends ConsumerStatefulWidget {
  const BackupRestoreSheet({super.key});

  @override
  ConsumerState<BackupRestoreSheet> createState() => _BackupRestoreSheetState();
}

class _BackupRestoreSheetState extends ConsumerState<BackupRestoreSheet> {
  late final TextEditingController _jsonController;

  @override
  void initState() {
    super.initState();
    final String initialJson =
        ref.read(backupRestoreProvider.notifier).generateCurrentJson();
    _jsonController = TextEditingController(text: initialJson);
  }

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final BackupRestoreState backupState = ref.watch(backupRestoreProvider);
    final BackupRestoreNotifier backupNotifier =
        ref.read(backupRestoreProvider.notifier);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.backup_rounded, color: colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.text('backup_restore_title'),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.text('backup_restore_subtitle'),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),

            // 1. Copy JSON & Save Quick Local Snapshot
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    key: const Key('copy_backup_clipboard_button'),
                    onPressed: () async {
                      final String currentJson =
                          backupNotifier.generateCurrentJson();
                      _jsonController.text = currentJson;
                      await Clipboard.setData(ClipboardData(text: currentJson));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('JSON backup copied to clipboard.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(
                      l10n.text('copy_backup_clipboard'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('save_local_snapshot_button'),
                    onPressed: () async {
                      await backupNotifier.saveQuickLocalSnapshot();
                      _jsonController.text =
                          backupNotifier.generateCurrentJson();
                    },
                    icon: const Icon(Icons.save_alt_rounded, size: 18),
                    label: Text(
                      l10n.text('save_local_snapshot'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (backupState.hasQuickSnapshot) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('restore_local_snapshot_button'),
                      onPressed: () async {
                        await backupNotifier.restoreFromQuickSnapshot();
                      },
                      icon: const Icon(Icons.restore_rounded, size: 18),
                      label: Text(
                        l10n.text('restore_local_snapshot'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // 2. Editable / Pasteable JSON Payload Box
            TextField(
              key: const Key('backup_json_text_field'),
              controller: _jsonController,
              maxLines: 6,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              decoration: InputDecoration(
                hintText: l10n.text('paste_backup_hint'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            if (backupState.statusMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  backupState.statusMessage!,
                  key: const Key('backup_status_message'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: backupState.isError
                        ? colorScheme.error
                        : colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

            FilledButton.icon(
              key: const Key('restore_from_json_button'),
              onPressed: () async {
                await backupNotifier
                    .restoreFromJsonString(_jsonController.text);
              },
              icon: const Icon(Icons.settings_backup_restore_rounded),
              label: Text(l10n.text('restore_now')),
            ),
          ],
        ),
      ),
    );
  }
}