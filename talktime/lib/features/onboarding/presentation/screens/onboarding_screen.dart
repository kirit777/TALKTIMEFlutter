import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:talktime/core/constants/app_constants.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/locale_provider.dart';
import 'package:talktime/core/providers/theme_provider.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/onboarding/presentation/providers/onboarding_provider.dart';

class _IntroTag {
  const _IntroTag({
    required this.icon,
    required this.label,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color iconColor;
}

class _IntroSlide {
  const _IntroSlide({
    required this.title,
    required this.description,
    required this.assetPath,
    required this.fallbackIcon,
    required this.glowColor,
    this.isWelcomeSlide = false,
    this.tags = const [],
  });

  final String title;
  final String description;
  final String assetPath;
  final IconData fallbackIcon;
  final Color glowColor;
  final bool isWelcomeSlide;
  final List<_IntroTag> tags;
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_IntroSlide> _slides = [
    _IntroSlide(
      title: 'Welcome to TalkTime',
      description:
          'Your hands-free talking clock. Tap anywhere on the full-screen dial to hear the exact time and date spoken aloud in 14 languages.',
      assetPath: 'assets/intro/intro_1.png',
      fallbackIcon: Icons.record_voice_over_rounded,
      glowColor: Color(0xFF7DD3FC),
      isWelcomeSlide: true,
    ),
    _IntroSlide(
      title: '80 Analog & Digital Faces',
      description:
          'Switch effortlessly between 40 classic analog dials and 40 futuristic digital faces. Long-press the clock anytime to customize colors and fonts.',
      assetPath: 'assets/intro/intro_2.png',
      fallbackIcon: Icons.watch_rounded,
      glowColor: Color(0xFFFACC15),
      tags: [
        _IntroTag(
          icon: Icons.watch_later_outlined,
          label: '40 Classic Analog',
          iconColor: Color(0xFFFACC15),
        ),
        _IntroTag(
          icon: Icons.grid_view_rounded,
          label: '40 Futuristic Digital',
          iconColor: Color(0xFF7DD3FC),
        ),
      ],
    ),
    _IntroSlide(
      title: 'Smart Schedules & Reminders',
      description:
          'Set Day & Night announcement profiles, automatic Sleep Quiet Hours, spoken Birthday & Anniversary alerts, World Clock, and Timer.',
      assetPath: 'assets/intro/intro_3.png',
      fallbackIcon: Icons.schedule_rounded,
      glowColor: Color(0xFF34D399),
      tags: [
        _IntroTag(
          icon: Icons.nightlight_round,
          label: 'Quiet Hours',
          iconColor: Color(0xFFFACC15),
        ),
        _IntroTag(
          icon: Icons.public_rounded,
          label: 'World Clock',
          iconColor: Color(0xFF7DD3FC),
        ),
      ],
    ),
    _IntroSlide(
      title: 'Widgets & Hands-Free Voice',
      description:
          'Pin translucent Small, Medium, or Large watch widgets to your home screen—hear the time with a single tap, even without opening the app.',
      assetPath: 'assets/intro/intro_4.png',
      fallbackIcon: Icons.widgets_rounded,
      glowColor: Color(0xFFC084FC),
      tags: [
        _IntroTag(
          icon: Icons.widgets_outlined,
          label: 'Small • Medium • Large',
          iconColor: Color(0xFFFACC15),
        ),
        _IntroTag(
          icon: Icons.mic_rounded,
          label: 'Voice Control',
          iconColor: Color(0xFF7DD3FC),
        ),
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await ref.read(onboardingProvider.notifier).completeOnboarding();
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppConstants.homeRoute);
    }
  }

  void _openQuickLanguageSheet(
    BuildContext context,
    AppLanguage selectedLanguage,
    LocaleNotifier localeNotifier,
    AppLocalizations l10n,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final ThemeData theme = Theme.of(sheetContext);
        final ColorScheme colorScheme = theme.colorScheme;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.72,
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
                  child: Text(
                    l10n.text('select_language'),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    itemCount: AppLanguage.values.length,
                    itemBuilder: (_, idx) {
                      final AppLanguage lang = AppLanguage.values[idx];
                      final bool isSelected = selectedLanguage == lang;
                      return ListTile(
                        leading: Text(
                          lang.flag,
                          style: const TextStyle(fontSize: 22),
                        ),
                        title: Text(lang.nativeName),
                        subtitle: Text(lang.englishName),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: colorScheme.primary,
                              )
                            : null,
                        onTap: () async {
                          Navigator.of(sheetContext).pop();
                          await localeNotifier.setLanguage(lang);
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
  }

  @override
  Widget build(BuildContext context) {
    final ThemeSettingsState themeState = ref.watch(themeSettingsProvider);
    final AppLanguage selectedLanguage = ref.watch(localeProvider);
    final LocaleNotifier localeNotifier = ref.read(localeProvider.notifier);
    final AppLocalizations l10n = ref.watch(l10nProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final bool isLastPage = _currentPage == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Language Pill Chip + Skip
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    key: const Key('onboarding_language_chip'),
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => _openQuickLanguageSheet(
                      context,
                      selectedLanguage,
                      localeNotifier,
                      l10n,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: colorScheme.outline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.language_rounded,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            selectedLanguage.englishName,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isLastPage)
                    TextButton(
                      key: const Key('onboarding_skip_button'),
                      onPressed: () {
                        if (themeState.hapticFeedbackEnabled) {
                          HapticFeedback.selectionClick();
                        }
                        _finishOnboarding();
                      },
                      child: Text(
                        l10n.text('intro_skip'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Swipeable Intro Slides
            Expanded(
              child: PageView.builder(
                key: const Key('onboarding_page_view'),
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final _IntroSlide slide = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    child: isLandscape
                        ? Row(
                            children: [
                              Expanded(
                                child: Center(
                                  child: _IntroMedallion(
                                    slide: slide,
                                    diameter: 146,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.lg),
                              Expanded(
                                flex: 2,
                                child: _IntroContent(
                                  slide: slide,
                                  l10n: l10n,
                                  onTestVoice: () => ref
                                      .read(homeDashboardProvider.notifier)
                                      .speakCurrentTime(),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _IntroMedallion(slide: slide, diameter: 168),
                              const SizedBox(height: AppSpacing.xl),
                              _IntroContent(
                                slide: slide,
                                l10n: l10n,
                                onTestVoice: () => ref
                                    .read(homeDashboardProvider.notifier)
                                    .speakCurrentTime(),
                              ),
                            ],
                          ),
                  );
                },
              ),
            ),

            // Bottom Pagination Dots + Primary Sky-Blue CTA Pill
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Row(
                    children: List.generate(_slides.length, (idx) {
                      final bool active = idx == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 22 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: active
                              ? colorScheme.primary
                              : colorScheme.outline,
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  FilledButton(
                    key: const Key('onboarding_next_button'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(134, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 12,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () {
                      if (themeState.hapticFeedbackEnabled) {
                        HapticFeedback.mediumImpact();
                      }
                      if (isLastPage) {
                        _finishOnboarding();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                        );
                      }
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isLastPage) ...[
                          const Icon(Icons.check_circle_rounded, size: 18),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          isLastPage
                              ? l10n.text('intro_get_started')
                              : l10n.text('intro_next'),
                        ),
                        if (!isLastPage) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_rounded, size: 18),
                        ],
                      ],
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

class _IntroMedallion extends StatelessWidget {
  const _IntroMedallion({
    required this.slide,
    required this.diameter,
  });

  final _IntroSlide slide;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            slide.glowColor.withValues(alpha: 0.24),
            colorScheme.surface,
          ],
          stops: const [0.15, 1.0],
        ),
        border: Border.all(
          color: colorScheme.outline,
          width: 2.0,
        ),
        boxShadow: [
          BoxShadow(
            color: slide.glowColor.withValues(alpha: 0.16),
            blurRadius: 32,
            spreadRadius: 4,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        slide.assetPath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Icon(
          slide.fallbackIcon,
          size: diameter * 0.42,
          color: slide.glowColor,
        ),
      ),
    );
  }
}

class _IntroContent extends StatelessWidget {
  const _IntroContent({
    required this.slide,
    required this.l10n,
    required this.onTestVoice,
  });

  final _IntroSlide slide;
  final AppLocalizations l10n;
  final VoidCallback onTestVoice;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          slide.title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          slide.description,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.5,
          ),
        ),
        if (slide.isWelcomeSlide) ...[
          const SizedBox(height: AppSpacing.lg),
          InkWell(
            key: const Key('onboarding_sample_voice_button'),
            borderRadius: BorderRadius.circular(999),
            onTap: onTestVoice,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colorScheme.outline, width: 1.2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.volume_up_rounded,
                    size: 18,
                    color: colorScheme.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.text('intro_test_voice'),
                    style: theme.textTheme.labelLarge?.copyWith(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (slide.tags.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: slide.tags.map((tag) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: colorScheme.outline, width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(tag.icon, size: 15, color: tag.iconColor),
                    const SizedBox(width: 6),
                    Text(
                      tag.label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}