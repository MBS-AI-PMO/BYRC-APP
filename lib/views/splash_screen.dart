import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_images.dart';
import '../utils/app_fonts.dart';
import '../providers/splash_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Start splash screen countdown
    Future.microtask(() {
      context.read<SplashProvider>().startSplash(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      body: Stack(
        children: [
          // Background Overlay (Yellow Diamonds)
          Positioned.fill(
            child: Opacity(
              opacity: 0.8,
              child: Image.asset(
                AppImages.splashOverlay,
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // Center Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // BYRC Logo
                Image.asset(
                  AppImages.logo,
                  width: MediaQuery.of(context).size.width * 0.7,
                ),
                
                const SizedBox(height: 40),
                
                // Text: BALOCHISTAN YOUTH RESOURCE CENTER
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: AppFonts.homeAppBarTitle.copyWith(
                      fontSize: 24,
                    ),
                    children: [
                      TextSpan(
                        text: 'BALOCHISTAN ',
                        style: TextStyle(color: AppColors.white),
                      ),
                      TextSpan(
                        text: 'YOUTH',
                        style: TextStyle(color: AppColors.primaryYellow),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'RESOURCE CENTER',
                  style: AppFonts.homeAppBarTitle.copyWith(
                    color: AppColors.white,
                    fontSize: 24,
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
