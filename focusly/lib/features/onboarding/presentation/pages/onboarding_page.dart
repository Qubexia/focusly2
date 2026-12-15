import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/language_toggle.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingData> _pages = [
    _OnboardingData(
      image: 'assets/images/onboarding_1',
      icon: Icons.menu_book_rounded,
      color: AppColors.primary,
    ),
    _OnboardingData(
      image: 'assets/images/onboarding_2',
      icon: Icons.timer_rounded,
      color: AppColors.secondary,
    ),
    _OnboardingData(
      image: 'assets/images/onboarding_3',
      icon: Icons.auto_awesome_rounded,
      color: AppColors.premium,
    ),
  ];

  String _titleFor(AppLocalizations l10n, int index) => switch (index) {
        0 => l10n.onboardingSlide1Title,
        1 => l10n.onboardingSlide2Title,
        _ => l10n.onboardingSlide3Title,
      };

  String _subtitleFor(AppLocalizations l10n, int index) => switch (index) {
        0 => l10n.onboardingSlide1Subtitle,
        1 => l10n.onboardingSlide2Subtitle,
        _ => l10n.onboardingSlide3Subtitle,
      };

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    if (mounted) context.go('/login');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: language on one side, skip on the other.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
              child: Row(
                children: [
                  const LanguageToggle(),
                  const Spacer(),
                  AnimatedOpacity(
                    opacity: isLast ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: TextButton(
                      onPressed: isLast ? null : _completeOnboarding,
                      child: Text(
                        l10n.commonSkip,
                        style: TextStyle(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) => _OnboardingSlide(
                  data: _pages[index],
                  title: _titleFor(l10n, index),
                  subtitle: _subtitleFor(l10n, index),
                  isDark: isDark,
                ),
              ),
            ),

            // Dots + button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == index ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: _currentPage == index
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.borderDark
                                  : AppColors.borderLight),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        isLast ? l10n.onboardingGetStarted : l10n.commonNext,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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

class _OnboardingData {
  const _OnboardingData({
    required this.image,
    required this.icon,
    required this.color,
  });

  /// Image path without the language suffix; `_ar.jpg` / `_en.jpg` is
  /// added so each language shows its own app screens.
  final String image;

  /// Shown instead of the photo if it is missing.
  final IconData icon;
  final Color color;
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.data,
    required this.title,
    required this.subtitle,
    required this.isDark,
  });

  final _OnboardingData data;
  final String title;
  final String subtitle;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: data.color.withValues(alpha: isDark ? 0.15 : 0.08),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: data.color.withValues(alpha: 0.18),
                    blurRadius: 30,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Image.asset(
                '${data.image}_${Localizations.localeOf(context).languageCode == 'ar' ? 'ar' : 'en'}.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _IconIllustration(data: data, isDark: isDark),
              ),
            )
                .animate()
                .fadeIn(duration: 450.ms)
                .scale(
                  begin: const Offset(0.96, 0.96),
                  end: const Offset(1, 1),
                  duration: 450.ms,
                  curve: Curves.easeOutCubic,
                ),
          ),
          const SizedBox(height: 28),
          Text(
            title.replaceAll('\n', ' '),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
          ).animate(delay: 150.ms).fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 10),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                  height: 1.55,
                ),
          ).animate(delay: 250.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _IconIllustration extends StatelessWidget {
  const _IconIllustration({required this.data, required this.isDark});

  final _OnboardingData data;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          color: data.color.withValues(alpha: isDark ? 0.25 : 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(data.icon, size: 64, color: data.color),
      ),
    );
  }
}
