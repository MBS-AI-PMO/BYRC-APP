import 'package:flutter/material.dart';
import '../../../utils/app_images.dart';
import '../../../utils/app_sizes.dart';
import '../../../utils/app_fonts.dart';

class AuthLayout extends StatelessWidget {
  final Widget child;
  final String title;
  final Widget? subTitle;

  const AuthLayout({
    super.key,
    required this.child,
    required this.title,
    this.subTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              AppImages.authBackground,
              fit: BoxFit.cover,
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSizes.p40),
                  
                  // Logo
                  Center(
                    child: Image.asset(
                      AppImages.logo,
                      width: MediaQuery.of(context).size.width * 0.4,
                    ),
                  ),
                  
                  const SizedBox(height: AppSizes.p48),
                  
                  // Title
                  Text(
                    title,
                    style: AppFonts.authTitle.copyWith(fontWeight: FontWeight.w900),
                  ),
                  
                  if (subTitle != null) ...[
                    const SizedBox(height: AppSizes.p8),
                    subTitle!,
                  ],
                  
                  const SizedBox(height: AppSizes.p32),
                  
                  // Form/Content
                  child,
                  
                  const SizedBox(height: AppSizes.p40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
