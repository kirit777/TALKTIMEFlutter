import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/features/watch_faces/presentation/providers/wallpaper_provider.dart';
import 'package:talktime/features/watch_faces/services/clock_wallpaper_service.dart';

class WallpaperPickerSheet extends ConsumerWidget {
  const WallpaperPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final WallpaperState wallpaperState = ref.watch(wallpaperProvider);
    final WallpaperNotifier wallpaperNotifier =
        ref.read(wallpaperProvider.notifier);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.wallpaper_rounded, color: colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.text('background_photo'),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Switch.adaptive(
                  key: const Key('wallpaper_enabled_switch'),
                  value: wallpaperState.enabled,
                  onChanged: wallpaperNotifier.setEnabled,
                ),
              ],
            ),
            Text(
              l10n.text('background_photo_desc'),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Flexible(
                  child: Text(
                    l10n.text('dim_overlay'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Slider(
                    value: wallpaperState.scrimOpacity,
                    min: 0.2,
                    max: 0.85,
                    onChanged: wallpaperState.enabled
                        ? wallpaperNotifier.setScrimOpacity
                        : null,
                  ),
                ),
                Flexible(
                  child: OutlinedButton.icon(
                    onPressed: wallpaperState.isLoading
                        ? null
                        : wallpaperNotifier.loadMoreFromInternet,
                    icon: wallpaperState.isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(
                      l10n.text('refresh_photos'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 156,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: wallpaperState.gallery.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final ClockWallpaperItem item = wallpaperState.gallery[index];
                  final bool isSelected = wallpaperState.enabled &&
                      wallpaperState.selectedImageUrl == item.fullImageUrl;

                  return GestureDetector(
                    onTap: () => wallpaperNotifier.selectWallpaper(item),
                    child: Container(
                      width: 104,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? colorScheme.primary
                              : colorScheme.outline,
                          width: isSelected ? 2.5 : 1.0,
                        ),
                        color: colorScheme.surfaceContainerHighest,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            item.thumbnailUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Center(
                              child: Icon(
                                Icons.landscape_rounded,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 6,
                            right: 6,
                            bottom: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: CircleAvatar(
                                radius: 12,
                                backgroundColor: colorScheme.primary,
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: colorScheme.onPrimary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}