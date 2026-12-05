import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';

class WatchFaceSliderOverlay extends StatefulWidget {
  const WatchFaceSliderOverlay({
    super.key,
    required this.activeFace,
    required this.l10n,
    required this.hapticEnabled,
    required this.onSelectFace,
    required this.onOpenWallpaperPicker,
    required this.onClose,
  });

  final WatchFaceDescriptor activeFace;
  final AppLocalizations l10n;
  final bool hapticEnabled;
  final ValueChanged<WatchFaceDescriptor> onSelectFace;
  final VoidCallback onOpenWallpaperPicker;
  final VoidCallback onClose;

  @override
  State<WatchFaceSliderOverlay> createState() => _WatchFaceSliderOverlayState();
}

class _WatchFaceSliderOverlayState extends State<WatchFaceSliderOverlay> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    final int initialIdx = WatchFaceDescriptor.allFaces.indexWhere(
      (f) => f.id == widget.activeFace.id,
    );
    _scrollController = ScrollController(
      initialScrollOffset: (initialIdx < 0 ? 0 : initialIdx) * 136.0,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _selectIndex(int index) {
    final List<WatchFaceDescriptor> faces = WatchFaceDescriptor.allFaces;
    final int safeIndex = index.clamp(0, faces.length - 1);
    if (widget.hapticEnabled) {
      HapticFeedback.selectionClick();
    }
    widget.onSelectFace(faces[safeIndex]);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        safeIndex * 136.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final List<WatchFaceDescriptor> faces = WatchFaceDescriptor.allFaces;
    final int currentIndex = faces
        .indexWhere((f) => f.id == widget.activeFace.id)
        .clamp(0, faces.length - 1);

    return Container(
      key: const Key('watch_face_slider_overlay'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.96),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: colorScheme.primary, width: 2.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.tune_rounded, color: colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '${widget.activeFace.name} (${currentIndex + 1}/${faces.length})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton(
                  key: const Key('slider_done_button'),
                  onPressed: widget.onClose,
                  child: Text(widget.l10n.text('done')),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              key: const Key('slider_wallpaper_button'),
              onPressed: widget.onOpenWallpaperPicker,
              icon: const Icon(Icons.wallpaper_rounded, size: 18),
              label: Text(
                widget.l10n.text('background_photo'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Draggable Slider Scrubber for Instant Face Switching
            Slider(
              key: const Key('watch_face_scrubber_slider'),
              value: currentIndex.toDouble(),
              min: 0,
              max: (faces.length - 1).toDouble(),
              divisions: faces.length - 1,
              label: widget.activeFace.name,
              onChanged: (value) => _selectIndex(value.round()),
            ),
            // Horizontal Quick-Tap Watch Face Strip
            SizedBox(
              height: 68,
              child: ListView.separated(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                itemCount: faces.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final WatchFaceDescriptor face = faces[index];
                  final bool isSelected = face.id == widget.activeFace.id;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _selectIndex(index),
                    child: Container(
                      width: 128,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? colorScheme.primary
                              : colorScheme.outline,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            face.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: isSelected
                                  ? colorScheme.onPrimary
                                  : colorScheme.onSurface,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            face.isAnalog ? 'Analog' : 'Digital',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 11,
                              color: isSelected
                                  ? colorScheme.onPrimary.withValues(alpha: 0.85)
                                  : colorScheme.onSurfaceVariant,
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