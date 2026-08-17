import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingXl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.fastfood, size: 80, color: AppColors.primary),
              const SizedBox(height: AppConstants.spacingM),
              Text('Food Delivery App', style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: AppConstants.spacingS),
              Text('Version 1.0.0', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppConstants.spacingXxl),
              const Text(
                'A modern, beautiful food delivery application built with Flutter and Laravel. Enjoy your meal!',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.spacingXxl * 2),
              TextButton(onPressed: (){}, child: const Text('Terms of Service')),
              TextButton(onPressed: (){}, child: const Text('Privacy Policy')),
            ],
          ),
        ),
      ),
    );
  }
}
