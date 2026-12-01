import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';

class _Slide {
  const _Slide({
    required this.title,
    required this.text,
    required this.titleEn,
    required this.textEn,
  });

  final String title;
  final String text;
  final String titleEn;
  final String textEn;
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _slides = [
    _Slide(
      title: 'Choisissez vos vêtements',
      text: 'Sélectionnez le lavage, le repassage ou le pressing dont vous avez besoin, article par article.',
      titleEn: 'Choose your garments',
      textEn: 'Select the laundry, ironing or dry-cleaning service you need, item by item.',
    ),
    _Slide(
      title: 'Ramassage à domicile',
      text: 'Un coursier Heki Clean vient récupérer votre linge chez vous, au créneau qui vous arrange.',
      titleEn: 'Pickup at your door',
      textEn: 'A Heki Clean courier picks up your laundry at a time that suits you.',
    ),
    _Slide(
      title: 'Livré propre, chez vous',
      text: 'Suivez le traitement en temps réel et recevez votre linge propre et repassé à votre porte.',
      titleEn: 'Clean laundry, delivered',
      textEn: 'Track your order and get your clean, ironed laundry delivered to your door.',
    ),
  ];

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isLast = _page == _slides.length - 1;
    final screenSize = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFAEF),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Illustration centrée, à taille inchangée.
          Positioned.fill(
            child: Center(
              child: SizedBox(
                width: screenSize.width * 1.08,
                height: screenSize.height * 0.62,
                child: Image.asset(
                  'assets/images/onboarding_support.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.74),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Text(
                            'HEKI CLEAN',
                            style: text.titleSmall?.copyWith(
                              color: AppColors.navy,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.login),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.navy,
                          backgroundColor: Colors.white.withValues(alpha: 0.74),
                        ),
                        child: Text(appText(context, 'Passer', 'Skip')),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (context, i) {
                      final slide = _slides[i];
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(22, 12, 22, 26),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 20,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: AppColors.gold.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    appText(
                                      context,
                                      slide.title,
                                      slide.titleEn,
                                    ),
                                    textAlign: TextAlign.center,
                                    style: text.headlineMedium?.copyWith(
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    appText(context, slide.text, slide.textEn),
                                    textAlign: TextAlign.center,
                                    style: text.bodyLarge?.copyWith(
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slides.length, (i) {
                    final active = i == _page;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 26 : 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.navy
                            : AppColors.navy.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    );
                  }),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                  child: HekiButton(
                    label: appText(
                      context,
                      isLast ? 'Commencer' : 'Suivant',
                      isLast ? 'Get started' : 'Next',
                    ),
                    onPressed: () {
                      if (isLast) {
                        context.go(AppRoutes.login);
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
