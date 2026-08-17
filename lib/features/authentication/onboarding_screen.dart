import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../widgets/buttons/custom_button.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> onboardingData = [
    {
      'text': 'Choose your favorite food',
      'desc': 'Find the best food from thousands of restaurants.',
      'icon': Icons.restaurant_menu_rounded,
      'color': Color(0xFFFFF3E8),
    },
    {
      'text': 'Fast Delivery',
      'desc': 'Fast delivery to your home, office wherever you are.',
      'icon': Icons.delivery_dining_rounded,
      'color': Color(0xFFE8F5E9),
    },
    {
      'text': 'Live Tracking',
      'desc': 'Real time tracking of your food on the app once placed.',
      'icon': Icons.map_rounded,
      'color': Color(0xFFE3F2FD),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => _goToLogin(),
                child: Text(
                  'Skip',
                  style: TextStyle(
                    color: AppColors.textSecondaryLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (value) => setState(() => _currentPage = value),
                itemCount: onboardingData.length,
                itemBuilder: (context, index) {
                  final data = onboardingData[index];
                  return Padding(
                    padding: const EdgeInsets.all(AppConstants.spacingXxl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            color: data['color'] as Color,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity( 0.1),
                                blurRadius: 30,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Icon(
                            data['icon'] as IconData,
                            size: 80,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingXxl),
                        Text(
                          data['text'] as String,
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppConstants.spacingM),
                        Text(
                          data['desc'] as String,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondaryLight,
                                height: 1.5,
                              ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingXl),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      onboardingData.length,
                      (index) => AnimatedContainer(
                        duration: AppConstants.animationDurationNormal,
                        margin: const EdgeInsets.only(right: 6),
                        height: 8,
                        width: _currentPage == index ? 28 : 8,
                        decoration: BoxDecoration(
                          gradient: _currentPage == index ? AppColors.primaryGradient : null,
                          color: _currentPage == index ? null : AppColors.textSecondaryLight.withOpacity( 0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingXxl),
                  CustomButton(
                    text: _currentPage == onboardingData.length - 1 ? 'Get Started' : 'Next',
                    icon: _currentPage == onboardingData.length - 1 ? Icons.arrow_forward_rounded : Icons.arrow_forward_ios_rounded,
                    onPressed: () {
                      if (_currentPage == onboardingData.length - 1) {
                        _goToLogin();
                      } else {
                        _pageController.nextPage(
                          duration: AppConstants.animationDurationNormal,
                          curve: Curves.easeOutCubic,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: AppConstants.spacingXl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(animation),
            child: child,
          );
        },
      ),
    );
  }
}
