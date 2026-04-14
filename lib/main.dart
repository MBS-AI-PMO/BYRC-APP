import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/splash_provider.dart';
import 'views/splash_screen.dart';
import 'views/onboarding_screen.dart';
import 'utils/app_colors.dart';
import 'utils/app_buttons.dart';
import 'utils/app_sizes.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SplashProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BYRC Mobile App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryGreen,
          primary: AppColors.primaryGreen,
          secondary: AppColors.primaryYellow,
        ),
        useMaterial3: true,
        
        // Global Elevated Button Theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: AppButtons.primaryElevated,
        ),
        
        // Global Outlined Button Theme
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: AppButtons.primaryOutlined,
        ),
        
        // Global Text Button Theme
        textButtonTheme: TextButtonThemeData(
          style: AppButtons.primaryText,
        ),
      ),
      home: const SplashScreenHandler(),
    );
  }
}

class SplashScreenHandler extends StatelessWidget {
  const SplashScreenHandler({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen for splash finished state
    return Consumer<SplashProvider>(
      builder: (context, splashProvider, child) {
        if (splashProvider.isSplashFinished) {
          return const OnboardingScreen();
        } else {
          return const SplashScreen();
        }
      },
    );
  }
}

