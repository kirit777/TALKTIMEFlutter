import 'package:flutter/material.dart';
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

  void _openCustomizer() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const WatchFaceCustomizerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final HomeDashboardState dashboardState = ref.watch(homeDashboardProvider);
    final HomeDashboardNotifier dashboardNotifier =
        ref.read(homeDashboardProvider.notifier);
    final WatchFaceCustomization customization =
        ref.watch(watchFaceCustomizationProvider);
    final WatchFaceCustomizationNotifier customNotifier =
        ref.read(watchFaceCustomizationProvider.notifier);
    final DateTime now = ref.watch(liveClockProvider);
    final clockService = ref.read(clockServiceProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);

    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final List<WatchFaceDescriptor> filteredFaces =
        WatchFaceDescriptor.allFaces.where((face) {
      if (_filter == _WatchFaceFilter.favorites &&
          !customization.isFavorite(face.id)) {
        return false;
      }
      if (_filter == _WatchFaceFilter.analog && !face.isAnalog) return false;
      if (_filter == _WatchFaceFilter.digital && face.isAnalog) return false;
      if (_searchQuery.isNotEmpty) {
        final String q = _searchQuery.toLowerCase();
        return face.name.toLowerCase().contains(q) ||
            face.description.toLowerCase().contains(q);
      }
      return true;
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
            child: FilledButton.tonalIcon(
              key: const Key('open_customizer_studio_button'),
              onPressed: _openCustomizer,
              icon: const Icon(Icons.palette_rounded, size: 18),
              label: Text(l10n.text('customize_face')),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const Key('watch_face_search_input'),
                    decoration: InputDecoration(
                      hintText: l10n.text('search_faces'),
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: colorScheme.outline),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.trim();
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterPill(
                          label: l10n.text('all_faces'),
                          selected: _filter == _WatchFaceFilter.all,
                          onTap: () =>
                              setState(() => _filter = _WatchFaceFilter.all),
                        ),
                        const SizedBox(width: 8),
                        _FilterPill(
                          label:
                              '${l10n.text('favorites')} (${customization.favoriteIds.length})',
                          selected: _filter == _WatchFaceFilter.favorites,
                          onTap: () => setState(
                            () => _filter = _WatchFaceFilter.favorites,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _FilterPill(
                          label: l10n.text('analog_faces'),
                          selected: _filter == _WatchFaceFilter.analog,
                          onTap: () =>
                              setState(() => _filter = _WatchFaceFilter.analog),
                        ),
                        const SizedBox(width: 8),
                        _FilterPill(
                          label: l10n.text('digital_faces'),
                          selected: _filter == _WatchFaceFilter.digital,
                          onTap: () => setState(
                            () => _filter = _WatchFaceFilter.digital,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: filteredFaces.length,
                itemBuilder: (context, index) {
                  final WatchFaceDescriptor face = filteredFaces[index];
                  final bool isSelected =
                      dashboardState.activeWatchFace.id == face.id;
                  final bool isFav = customization.isFavorite(face.id);
                  final ClockSnapshot snapshot = clockService.buildSnapshot(
                    timestamp: now,
                    use24HourFormat: dashboardState.use24HourFormat,
                    showSeconds: dashboardState.showSeconds,
                    showDate: dashboardState.showDate,
                    watchFaceName: face.name,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AccessibleCard(
                      enableHaptics: themeState.hapticFeedbackEnabled,
                      semanticLabel:
                          '${face.name}. ${face.description}. ${isSelected ? 'Selected' : 'Tap to select'}',
                      onTap: () => dashboardNotifier.selectWatchFace(face),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            face.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.titleLarge,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Chip(
                                          visualDensity: VisualDensity.compact,
                                          label: Text(
                                            face.isAnalog
                                                ? 'Analog'
                                                : 'Digital',
                                            style: theme.textTheme.labelMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      face.description,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                key: Key('favorite_face_${face.id}'),
                                tooltip: 'Favorite ${face.name}',
                                onPressed: () =>
                                    customNotifier.toggleFavorite(face.id),
                                icon: Icon(
                                  isFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  color: isFav
                                      ? const Color(0xFFEF4444)
                                      : colorScheme.onSurfaceVariant,
                                ),
                              ),
                              Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                                size: 28,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Center(
                            child: LiveWatchFaceView(
                              snapshot: snapshot,
                              face: face,
                              dialDiameter: 204,
                              customization: customization,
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}