
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/routes/app_routes.dart';
import '../../shared/constants/app_constants.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/theme/app_text_styles.dart';

/// Écran de démarrage animé de LOBOKO.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with TickerProviderStateMixin {
  Timer? _timer;
  bool _hasNavigated = false;

  late final AnimationController _logoController;
  late final AnimationController _loadingController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _contentOpacity;
  late final Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    _logoScale = Tween<double>(
      begin: 0.75,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: Curves.easeOutBack,
      ),
    );

    _logoOpacity = CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0, 0.7, curve: Curves.easeIn),
    );

    _contentOpacity = CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.35, 1, curve: Curves.easeIn),
    );

    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.3, 1, curve: Curves.easeOutCubic),
      ),
    );

    _logoController.forward();
    _startSplashTimer();
  }

  void _startSplashTimer() {
    _timer = Timer(
      const Duration(seconds: 3),
      _navigateToOnboarding,
    );
  }

  void _navigateToOnboarding() {
    if (!mounted || _hasNavigated) return;

    _hasNavigated = true;

    Navigator.of(context).pushReplacementNamed(
      AppRoutes.onboarding,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _logoController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Stack(
          children: [
            // Décoration supérieure.
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondary.withValues(alpha: 0.12),
                ),
              ),
            ),

            // Décoration inférieure.
            Positioned(
              bottom: -140,
              left: -110,
              child: Container(
                width: 330,
                height: 330,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gold.withValues(alpha: 0.08),
                ),
              ),
            ),

            // Ligne décorative.
            Positioned(
              top: screenHeight * 0.24,
              left: 35,
              right: 35,
              child: Container(
                height: 1,
                color: AppColors.white.withValues(alpha: 0.08),
              ),
            ),

            // Contenu principal.
            Center(
              child: Padding(
                padding: AppConstants.screenPadding,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo animé.
                    AnimatedBuilder(
                      animation: _logoController,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _logoOpacity.value,
                          child: Transform.scale(
                            scale: _logoScale.value,
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        width: 154,
                        height: 154,
                        padding: const EdgeInsets.all(17),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(38),
                          border: Border.all(
                            color: AppColors.gold,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 35,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/images/Logo/logo.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.image_not_supported_rounded,
                              color: AppColors.primary,
                              size: 55,
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    // Nom et slogan animés.
                    FadeTransition(
                      opacity: _contentOpacity,
                      child: SlideTransition(
                        position: _contentSlide,
                        child: Column(
                          children: [
                            Text(
                              'LOBOKO',
                              style: AppTextStyles.h1.copyWith(
                                color: AppColors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 5,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Container(
                              width: 48,
                              height: 3,
                              decoration: BoxDecoration(
                                color: AppColors.gold,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),

                            const SizedBox(height: 18),

                            Text(
                              'Vos services urbains\nà portée de main',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.lightGreen,
                                fontSize: 16,
                                height: 1.6,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 55),

                    // Chargement animé.
                    FadeTransition(
                      opacity: _contentOpacity,
                      child: AnimatedBuilder(
                        animation: _loadingController,
                        builder: (context, child) {
                          return SizedBox(
                            width: 42,
                            height: 5,
                            child: Row(
                              children: List.generate(3, (index) {
                                final value =
                                (_loadingController.value * 3 - index)
                                    .clamp(0.0, 1.0);

                                return Expanded(
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: Color.lerp(
                                        AppColors.white.withValues(
                                          alpha: 0.25,
                                        ),
                                        AppColors.gold,
                                        value,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Pied de page.
            Positioned(
              bottom: AppConstants.spacing6,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _contentOpacity,
                child: Column(
                  children: [
                    Text(
                      'BRAZZAVILLE',
                      style: AppTextStyles.small.copyWith(
                        color: AppColors.white.withValues(alpha: 0.85),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'RÉPUBLIQUE DU CONGO',
                      style: AppTextStyles.small.copyWith(
                        color: AppColors.lightGreen.withValues(alpha: 0.7),
                        fontSize: 10,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
