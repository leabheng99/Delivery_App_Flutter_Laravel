import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/theme/theme.dart';
import 'core/services/language_service.dart';
import 'features/authentication/splash_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/theme_provider.dart';

void main() {
  runApp(const ProviderScope(child: FoodDeliveryApp()));
}

class FoodDeliveryApp extends ConsumerWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return ValueListenableBuilder<String>(
      valueListenable: LanguageService.notifier,
      builder: (context, lang, child) {
        final isKhmer = lang == 'km';
        return ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Food Delivery',
              // Switch theme font: Battambang (KM) or Poppins (EN)
              theme: isKhmer
                  ? AppTheme.lightThemeKhmer
                  : AppTheme.lightTheme,
              darkTheme: isKhmer
                  ? AppTheme.darkThemeKhmer
                  : AppTheme.darkTheme,
              themeMode: themeMode,
              home: child,
            );
          },
          child: const SplashScreen(),
        );
      },
    );
  }
}