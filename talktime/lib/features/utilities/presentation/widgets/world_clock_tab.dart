import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/core/widgets/accessible_action_button.dart';
import 'package:talktime/core/widgets/accessible_card.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/utilities/domain/world_clock_city.dart';
import 'package:talktime/features/utilities/presentation/providers/utilities_provider.dart';

class WorldClockTab extends ConsumerWidget {
  const WorldClockTab({super.key});

  void _openAddCitySheet(
    BuildContext context,
    List<WorldClockCity> existing,
    WorldClockNotifier notifier,
    AppLocalizations l10n,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        String query = '';
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final List<WorldClockCity> available =
                WorldClockCity.catalog.where((city) {
              if (existing.any((e) => e.id == city.id)) return false;
              if (query.isEmpty) return true;
              final String q = query.toLowerCase();
              return city.cityName.toLowerCase().contains(q) ||
                  city.country.toLowerCase().contains(q) ||
                  city.regionCode.toLowerCase().contains(q);
            }).toList();

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.78,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.sm,
                      ),
                      child: TextField(
                        key: const Key('world_city_search_input'),
                        decoration: InputDecoration(
                          hintText: l10n.text('search_cities'),
                          prefixIcon: const Icon(Icons.search_rounded),
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (v) =>
                            setModalState(() => query = v.trim()),
                      ),
                    ),
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: available.length,
                        itemBuilder: (_, index) {
                          final WorldClockCity city = available[index];
                          return ListTile(
                            key: Key('add_city_option_${city.id}'),
                            leading: CircleAvatar(
                              child: Text(
                                city.regionCode,
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                            title: Text(city.cityName),
                            subtitle: Text(
                              '${city.country} • ${city.formattedUtcOffset}',
                            ),
                            trailing: const Icon(Icons.add_circle_outline_rounded),
                            onTap: () {
                              notifier.addCity(city);
                              Navigator.of(sheetContext).pop();
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<WorldClockCity> cities = ref.watch(worldClockProvider);
    final WorldClockNotifier notifier = ref.read(worldClockProvider.notifier);
    final HomeDashboardState dashboard = ref.watch(homeDashboardProvider);
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final DateTime now = ref.watch(liveClockProvider);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AccessibleActionButton(
          key: const Key('open_add_city_button'),
          label: l10n.text('add_city'),
          icon: Icons.add_location_alt_rounded,
          isPrimary: true,
          enableHaptics: themeState.hapticFeedbackEnabled,
          onPressed: () =>
              _openAddCitySheet(context, cities, notifier, l10n),
        ),
        const SizedBox(height: AppSpacing.md),
        ...cities.map((city) {
          final DateTime cityTime = city.currentTimeInCity(now);
          final String formattedTime = dashboard.use24HourFormat
              ? DateFormat('HH:mm').format(cityTime)
              : DateFormat('h:mm a').format(cityTime);

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AccessibleCard(
              enableHaptics: themeState.hapticFeedbackEnabled,
              onTap: () => notifier.speakCityTime(city, now),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          city.cityName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          '${city.relativeDayLabel(now)} • ${city.relativeOffsetLabel(now)} (${city.formattedUtcOffset})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formattedTime,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  IconButton(
                    key: Key('speak_city_${city.id}'),
                    tooltip: l10n.text('speak_city_time'),
                    onPressed: () => notifier.speakCityTime(city, now),
                    icon: Icon(
                      Icons.volume_up_rounded,
                      color: colorScheme.primary,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.text('delete'),
                    onPressed: () => notifier.removeCity(city.id),
                    icon: Icon(
                      Icons.close_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}