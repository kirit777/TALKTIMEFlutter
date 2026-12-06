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

class _IntroSlide {
  const _IntroSlide({
    required this.titleKey,
    required this.descKey,
    required this.icon,
    required this.accentColor,
    this.showAppLogo = false,
  });

  final String titleKey;
  final String descKey;
  final IconData icon;
  final Color accentColor;
  final bool showAppLogo;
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
      titleKey: 'intro_p1_title',
      descKey: 'intro_p1_desc',
      icon: Icons.record_voice_over_rounded,
      accentColor: Color(0xFF38BDF8),
      showAppLogo: true,
    ),
    _IntroSlide(
      titleKey: 'intro_p2_title',
      descKey: 'intro_p2_desc',
      icon: Icons.watch_rounded,
      accentColor: Color(0xFFD4AF37),
    ),
    _IntroSlide(
      titleKey: 'intro_p3_title',
      descKey: 'intro_p3_desc',
      icon: Icons.schedule_rounded,
      accentColor: Color(0xFF10B981),
    ),
    _IntroSlide(
      titleKey: 'intro_p4_title',
      descKey: 'intro_p4_desc',
      icon: Icons.widgets_rounded,
      accentColor: Color(0xFFE879F9),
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
            // Top Bar: Language Quick Switcher + Skip Button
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
                  ActionChip(
                    key: const Key('onboarding_language_chip'),
                    avatar: Text(
                      selectedLanguage.flag,
                      style: const TextStyle(fontSize: 16),
                    ),
                    label: Text(selectedLanguage.nativeName),
                    onPressed: () => _openQuickLanguageSheet(
                      context,
                      selectedLanguage,
                      localeNotifier,
                      l10n,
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
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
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
                                  child: _SlideEmblem(
                                    slide: slide,
                                    diameter: 148,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.lg),
                              Expanded(
                                flex: 2,
                                child: _SlideTextAndActions(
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
                              _SlideEmblem(slide: slide, diameter: 176),
                              const SizedBox(height: AppSpacing.xl),
                              _SlideTextAndActions(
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

            // Page Dots + Next / Get Started Button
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
                        margin: const EdgeInsets.only(right: 8),
                        width: active ? 26 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: active
                              ? colorScheme.primary
                              : colorScheme.outline,
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    key: const Key('onboarding_next_button'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(156, AppConstants.minTouchTarget),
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
                    icon: Icon(
                      isLastPage
                          ? Icons.check_circle_rounded
                          : Icons.arrow_forward_rounded,
                    ),
                    label: Text(
                      isLastPage
                          ? l10n.text('intro_get_started')
                          : l10n.text('intro_next'),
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

class _SlideEmblem extends StatelessWidget {
  const _SlideEmblem({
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
        color: slide.accentColor.withValues(alpha: 0.14),
        border: Border.all(
          color: slide.accentColor.withValues(alpha: 0.65),
          width: 3.0,
        ),
        boxShadow: [
          BoxShadow(
            color: slide.accentColor.withValues(alpha: 0.22),
            blurRadius: 24,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: slide.showAppLogo
          ? Image.asset(
              'assets/icon/app_icon.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Icon(
                slide.icon,
                size: diameter * 0.46,
                color: colorScheme.primary,
              ),
            )
          : Icon(
              slide.icon,
              size: diameter * 0.46,
              color: slide.accentColor,
            ),
    );
  }
}

class _SlideTextAndActions extends StatelessWidget {
  const _SlideTextAndActions({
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.text(slide.titleKey),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.text(slide.descKey),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            height: 1.45,
          ),
        ),
        if (slide.showAppLogo) ...[
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            key: const Key('onboarding_sample_voice_button'),
            onPressed: onTestVoice,
            icon: const Icon(Icons.volume_up_rounded, size: 20),
            label: Text(l10n.text('intro_test_voice')),
          ),
        ],
      ],
    );
  }
}