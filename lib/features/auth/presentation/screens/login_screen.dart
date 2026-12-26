import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../design_system/design_system.dart';
import '../../../word_bank/presentation/screens/guest_flashcards_screen.dart';
import '../../data/auth_service.dart';
import '../widgets/login_welcome_artwork.dart';
import 'app_review_sign_in_screen.dart';

class _OnboardingSlide {
  final DSHeroIllustrationVariant illustration;
  final String title;
  final String subtitle;

  const _OnboardingSlide({
    required this.illustration,
    required this.title,
    required this.subtitle,
  });
}

class LoginScreen extends StatefulWidget {
  final VoidCallback? onGooglePressed;
  final VoidCallback? onApplePressed;
  final VoidCallback? onLoginPressed;

  const LoginScreen({
    super.key,
    this.onGooglePressed,
    this.onApplePressed,
    this.onLoginPressed,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final PageController _pageController;
  Timer? _autoStepTimer;
  int _currentStep = 0;
  bool _reduceMotion = false;

  bool? _signingInWithApple;

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      illustration: DSHeroIllustrationVariant.aiPractice,
      title: 'Personalized AI Practice.',
      subtitle: 'Adaptive IELTS exercises tailored to your level.',
    ),
    _OnboardingSlide(
      illustration: DSHeroIllustrationVariant.progress,
      title: 'Track Your Progress.',
      subtitle: 'See words learned, grammar topics completed, and IELTS bands.',
    ),
    _OnboardingSlide(
      illustration: DSHeroIllustrationVariant.vocabulary,
      title: 'Build Your Vocabulary.',
      subtitle:
          'Save words to your Word Bank and practise them with flashcards.',
    ),
    _OnboardingSlide(
      illustration: DSHeroIllustrationVariant.grammarBreakdown,
      title: 'Grammar Breakdown',
      subtitle:
          'Break down sentences and practise grammar topics you’ve learned.',
    ),
    _OnboardingSlide(
      illustration: DSHeroIllustrationVariant.wordLookups,
      title: 'Word Lookups',
      subtitle: 'Tap unfamiliar words to see their meanings as you read.',
    ),
    _OnboardingSlide(
      illustration: DSHeroIllustrationVariant.youListen,
      title: 'YouListen',
      subtitle:
          'Practise listening with real videos and interactive subtitles.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _startAutoStepTimer();
  }

  void _startAutoStepTimer() {
    _autoStepTimer?.cancel();
    if (_reduceMotion) return;
    _autoStepTimer = Timer.periodic(
      const Duration(seconds: 3, milliseconds: 500),
      (_) {
        if (!mounted) return;
        final nextStep = (_currentStep + 1) % _slides.length;
        _goToPage(nextStep);
      },
    );
  }

  void _goToPage(int pageIndex) {
    if (!_pageController.hasClients) return;
    if (_reduceMotion) {
      _pageController.jumpToPage(pageIndex);
    } else {
      _pageController.animateToPage(
        pageIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _onPageChanged(int nextIndex) {
    setState(() => _currentStep = nextIndex);
    _startAutoStepTimer();
  }

  @override
  void dispose() {
    _autoStepTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _signIn({required bool withApple}) async {
    if (_signingInWithApple != null) return;
    final onPressed = withApple
        ? widget.onApplePressed
        : widget.onGooglePressed;
    if (onPressed != null) {
      onPressed();
      return;
    }
    setState(() => _signingInWithApple = withApple);
    try {
      final auth = AuthService();
      final session = await (withApple
          ? auth.signInWithApple()
          : auth.signInWithGoogle());
      if (mounted) {
        if (session != null) {
          final userName = session.user.fullName.isNotEmpty
              ? session.user.fullName
              : session.user.email;

          DSSnackbar.show(
            context,
            message: 'Signed in successfully as $userName',
            variant: DSSnackbarVariant.success,
          );

          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        } else if (!withApple &&
            !kIsWeb &&
            defaultTargetPlatform == TargetPlatform.android) {
          DSSnackbar.show(
            context,
            message: 'Google sign-in didn’t finish. Please try again.',
            variant: DSSnackbarVariant.warning,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        DSSnackbar.show(
          context,
          message: withApple
              ? 'Could not sign in. Check your connection and try again.'
              : 'Google sign-in failed. Please try again.',
          variant: DSSnackbarVariant.danger,
        );
      }
    } finally {
      if (mounted) setState(() => _signingInWithApple = null);
    }
  }

  void _openGuestFlashcards() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const GuestFlashcardsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = colors.brightness == Brightness.dark;
    final accent = isDark ? AppColors.accentGreen : AppColors.accentGreenDark;
    final showApple =
        widget.onApplePressed != null ||
        (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);
    final showAppReview =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

    final sheetHeight = MediaQuery.sizeOf(context).height * 0.45;
    final slideProgress = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 240),
        child: DSSegmentedProgressIndicator(
          totalSegments: _slides.length,
          activeSegments: _currentStep + 1,
          autoStep: false,
          showCompletedSegments: false,
          activeColor: accent,
          inactiveColor: colors.onSurfaceVariant.withValues(alpha: 0.62),
          height: 4,
          gap: 8,
          padding: EdgeInsets.zero,
          onStepChanged: (step) => _goToPage(step - 1),
        ),
      ),
    );

    final sheet = Material(
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: sheetHeight),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    slideProgress,
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 300),
                        child: IndexedStack(
                          alignment: Alignment.topCenter,
                          index: _currentStep,
                          children: [
                            for (final slide in _slides)
                              _LoginSlideCopy(slide: slide),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.lg),
                  child: _LoginActions(
                    showApple: showApple,
                    signingInWithApple: _signingInWithApple,
                    onGuestPressed: _openGuestFlashcards,
                    onGooglePressed: () => _signIn(withApple: false),
                    onApplePressed: () => _signIn(withApple: true),
                    onAppReviewPressed: showAppReview
                        ? () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => const AppReviewSignInScreen(),
                            ),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 472),
          child: ColoredBox(
            color: isDark ? const Color(0xFF16281B) : const Color(0xFFE5F1DB),
            child: SafeArea(
              left: false,
              right: false,
              bottom: false,
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: SizedBox(
                            // Reserve space for artwork before the page scrolls.
                            height: 152,
                            child: LoginWelcomeArtwork(
                              controller: _pageController,
                              illustrations: [
                                for (final slide in _slides) slide.illustration,
                              ],
                              currentIndex: _currentStep,
                              accentColor: accent,
                              onPageChanged: _onPageChanged,
                            ),
                          ),
                        ),
                        sheet,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginSlideCopy extends StatelessWidget {
  final _OnboardingSlide slide;

  const _LoginSlideCopy({required this.slide});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          header: true,
          child: Text(
            slide.title,
            textAlign: TextAlign.center,
            style: AppTypography.display.copyWith(
              color: colors.onSurface,
              letterSpacing: -1.1,
              height: 1.08,
            ),
          ),
        ),
        AppSpacing.gapVerticalSm,
        Text(
          slide.subtitle,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMd.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _LoginActions extends StatelessWidget {
  final bool showApple;
  final bool? signingInWithApple;
  final VoidCallback onGuestPressed;
  final VoidCallback onGooglePressed;
  final VoidCallback onApplePressed;
  final VoidCallback? onAppReviewPressed;

  const _LoginActions({
    required this.showApple,
    required this.signingInWithApple,
    required this.onGuestPressed,
    required this.onGooglePressed,
    required this.onApplePressed,
    required this.onAppReviewPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSigningIn = signingInWithApple != null;
    final buttonStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(54)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      textStyle: WidgetStatePropertyAll(
        theme.textTheme.labelLarge?.merge(
          AppTypography.button.copyWith(fontSize: AppTypography.fontMd),
        ),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: isSigningIn ? null : onGuestPressed,
          style: buttonStyle,
          child: const Text('Try flashcards', textAlign: TextAlign.center),
        ),
        AppSpacing.gapVerticalSm,
        OutlinedButton.icon(
          onPressed: isSigningIn ? null : onGooglePressed,
          style: buttonStyle.merge(
            OutlinedButton.styleFrom(
              foregroundColor: colors.onSurface,
              backgroundColor: colors.surface,
              side: BorderSide(color: colors.outline),
            ),
          ),
          icon: signingInWithApple == false
              ? const _LoginProgress(provider: 'Google')
              : const DSGoogleLogo(size: 20),
          label: const Text(
            'Continue with Google',
            textAlign: TextAlign.center,
          ),
        ),
        if (showApple) ...[
          AppSpacing.gapVerticalSm,
          FilledButton.icon(
            onPressed: isSigningIn ? null : onApplePressed,
            style: buttonStyle,
            icon: signingInWithApple == true
                ? const _LoginProgress(provider: 'Apple')
                : const Icon(Icons.apple, size: 22),
            label: const Text(
              'Continue with Apple',
              textAlign: TextAlign.center,
            ),
          ),
        ],
        if (onAppReviewPressed != null)
          TextButton(
            onPressed: isSigningIn ? null : onAppReviewPressed,
            child: const Text('App Review sign-in'),
          ),
      ],
    );
  }
}

class _LoginProgress extends StatelessWidget {
  final String provider;

  const _LoginProgress({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          semanticsLabel: 'Signing in with $provider',
        ),
      ),
    );
  }
}
