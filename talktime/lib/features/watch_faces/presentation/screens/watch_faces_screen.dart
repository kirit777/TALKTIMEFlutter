import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/clock_engine/presentation/providers/clock_engine_provider.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';
import 'package:talktime/features/watch_faces/presentation/providers/watch_face_customization_provider.dart';
import 'package:talktime/features/watch_faces/presentation/widgets/watch_face_customizer_sheet.dart';
import 'package:talktime/features/watch_faces/widgets/live_watch_face_view.dart';

enum _WatchFaceFilter { all, favorites, analog, digital }

class WatchFacesScreen extends ConsumerStatefulWidget {
  const WatchFacesScreen({super.key});

  @override
  ConsumerState<WatchFacesScreen> createState() => _WatchFacesScreenState();
}

class _WatchFacesScreenState extends ConsumerState<WatchFacesScreen> {
  _WatchFaceFilter _filter = _WatchFaceFilter.all;
  String _searchQuery = '';

  void _openCustomizer(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const WatchFaceCustomizerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = ref.watch(liveClockProvider);
    final HomeDashboardState dashboardState = ref.watch(homeDashboardProvider);
    final HomeDashboardNotifier dashboardNotifier =
        ref.read(homeDashboardProvider.notifier);
    final WatchFaceCustomization customization =
        ref.watch(watchFaceCustomizationProvider);
    final WatchFaceCustomizationNotifier customNotifier =
        ref.read(watchFaceCustomizationProvider.notifier);
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final clockService = ref.read(clockServiceProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final List<WatchFaceDescriptor> faces =
        WatchFaceDescriptor.allFaces.where((face) {
      final bool matchesTab = switch (_filter) {
        _WatchFaceFilter.all => true,
        _WatchFaceFilter.favorites => customization.isFavorite(face.id),
        _WatchFaceFilter.analog => face.isAnalog,
        _WatchFaceFilter.digital => !face.isAnalog,
      };
      if (!matchesTab) return false;
      if (_searchQuery.isEmpty) return true;
      final String q = _searchQuery.toLowerCase();
      return face.name.toLowerCase().contains(q) ||
          face.description.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text(
            '${l10n.text('watch_faces')} (${WatchFaceDescriptor.allFaces.length})',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: FilledButton.icon(
              key: const Key('open_customizer_studio_button'),
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.secondary,
                foregroundColor: const Color(0xFF0E1117),
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: const StadiumBorder(),
              ),
              onPressed: () => _openCustomizer(context),
              icon: const Icon(Icons.palette_rounded, size: 17),
              label: const Text(
                'Customize',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: TextField(
                key: const Key('watch_face_search_input'),
                decoration: InputDecoration(
                  hintText: l10n.text('search_faces'),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () => setState(() => _searchQuery = ''),
                          icon: const Icon(Icons.clear_rounded, size: 18),
                        )
                      : null,
                ),
                onChanged: (value) =>
                    setState(() => _searchQuery = value.trim()),
              ),
            ),

            // Filter Pills (Warm Gold Active Pill)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text(l10n.text('all_faces')),
                    selected: _filter == _WatchFaceFilter.all,
                    onSelected: (_) =>
                        setState(() => _filter = _WatchFaceFilter.all),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(
                      '${l10n.text('favorites')} (${customization.favoriteIds.length})',
                    ),
                    selected: _filter == _WatchFaceFilter.favorites,
                    onSelected: (_) =>
                        setState(() => _filter = _WatchFaceFilter.favorites),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(l10n.text('analog_faces')),
                    selected: _filter == _WatchFaceFilter.analog,
                    onSelected: (_) =>
                        setState(() => _filter = _WatchFaceFilter.analog),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(l10n.text('digital_faces')),
                    selected: _filter == _WatchFaceFilter.digital,
                    onSelected: (_) =>
                        setState(() => _filter = _WatchFaceFilter.digital),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Watch Face Cards Grid/List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: faces.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final WatchFaceDescriptor face = faces[index];
                  final bool isSelected =
                      face.id == dashboardState.activeWatchFaceId;
                  final bool isFav = customization.isFavorite(face.id);

                  final ClockSnapshot snapshot = clockService.buildSnapshot(
                    timestamp: now,
                    use24HourFormat: dashboardState.use24HourFormat,
                    showSeconds: dashboardState.showSeconds,
                    showDate: dashboardState.showDate,
                    watchFaceName: face.name,
                  );

                  return AccessibleCard(
                    enableHaptics: themeState.hapticFeedbackEnabled,
                    semanticLabel:
                        '${face.name}. ${face.description}. ${isSelected ? 'Currently selected.' : 'Tap to activate.'}',
                    onTap: () {
                      dashboardNotifier.selectWatchFace(face);
                      if (themeState.hapticFeedbackEnabled) {
                        HapticFeedback.mediumImpact();
                      }
                      Navigator.of(context).pop();
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      face.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme
                                          .surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      face.isAnalog ? 'Analog' : 'Digital',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(fontSize: 11),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.text('favorites'),
                              onPressed: () =>
                                  customNotifier.toggleFavorite(face.id),
                              icon: Icon(
                                isFav
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 20,
                                color: isFav
                                    ? colorScheme.secondary
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (isSelected)
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colorScheme.secondary,
                                ),
                              ),
                          ],
                        ),
                        Text(
                          face.description,
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Center(
                          child: LiveWatchFaceView(
                            snapshot: snapshot,
                            face: face,
                            dialDiameter: 185,
                            customization: customization,
                          ),
                        ),
                      ],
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