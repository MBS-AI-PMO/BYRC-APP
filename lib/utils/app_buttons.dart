import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_sizes.dart';

class AppButtons {
  // Elevated Button Style
  static ButtonStyle primaryElevated = ElevatedButton.styleFrom(
    backgroundColor: AppColors.primaryGreen,
    foregroundColor: Colors.white,
    disabledBackgroundColor: AppColors.primaryGreen.withValues(alpha: 0.5),
    disabledForegroundColor: Colors.white70,
    textStyle: const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
    ),
    minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
    ),
    padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
    elevation: 2,
  );

  /// Profile / form save buttons — green fill, white label.
  static ButtonStyle compactGreen = ElevatedButton.styleFrom(
    backgroundColor: AppColors.primaryGreen,
    foregroundColor: Colors.white,
    disabledBackgroundColor: AppColors.primaryGreen.withValues(alpha: 0.5),
    disabledForegroundColor: Colors.white70,
    textStyle: const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 13,
    ),
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );

  // Outlined Button Style
  static ButtonStyle primaryOutlined = OutlinedButton.styleFrom(
    foregroundColor: AppColors.primaryGreen,
    side: const BorderSide(color: AppColors.primaryGreen, width: 2),
    minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
    ),
    padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
  );

  // Yellow Elevated Button (for contrast)
  static ButtonStyle secondaryElevated = ElevatedButton.styleFrom(
    backgroundColor: AppColors.primaryYellow,
    foregroundColor: AppColors.primaryGreen,
    minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
    ),
    padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
    elevation: 2,
  );

  // Text Button Style
  static ButtonStyle primaryText = TextButton.styleFrom(
    foregroundColor: AppColors.primaryGreen,
    padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16, vertical: AppSizes.p8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
    ),
  );
}
