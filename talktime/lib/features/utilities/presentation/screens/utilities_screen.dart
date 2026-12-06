import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/features/utilities/presentation/widgets/countdown_timer_tab.dart';
import 'package:talktime/features/utilities/presentation/widgets/stopwatch_tab.dart';
import 'package:talktime/features/utilities/presentation/widgets/world_clock_tab.dart';

enum _UtilityTab { worldClock, stopwatch, timer }

class UtilitiesScreen extends ConsumerStatefulWidget {
  const UtilitiesScreen({super.key});

  @override
  ConsumerState<UtilitiesScreen> createState() => _UtilitiesScreenState();
}

class _UtilitiesScreenState extends ConsumerState<UtilitiesScreen> {
  _UtilityTab _selectedTab = _UtilityTab.worldClock;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = ref.watch(l10nProvider);

    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text(
            l10n.text('utilities_title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: SegmentedButton<_UtilityTab>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _UtilityTab.worldClock,
                    icon: const Icon(Icons.public_rounded, size: 18),
                    label: Text(
                      l10n.text('world_clock_tab'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: _UtilityTab.stopwatch,
                    icon: const Icon(Icons.timer_outlined, size: 18),
                    label: Text(
                      l10n.text('stopwatch_tab'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: _UtilityTab.timer,
                    icon: const Icon(Icons.hourglass_bottom_rounded, size: 18),
                    label: Text(
                      l10n.text('timer_tab'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                selected: {_selectedTab},
                onSelectionChanged: (selection) {
                  setState(() {
                    _selectedTab = selection.first;
                  });
                },
              ),
            ),
            Expanded(
              child: switch (_selectedTab) {
                _UtilityTab.worldClock => const WorldClockTab(),
                _UtilityTab.stopwatch => const StopwatchTab(),
                _UtilityTab.timer => const CountdownTimerTab(),
              },
            ),
          ],
        ),
      ),
    );
  }
}