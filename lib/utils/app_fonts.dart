import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppFonts {
  // Dashboard Styles
  static const TextStyle welcomeLabel = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 13.0,
  );
  
  static const TextStyle userName = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 18.0,
    fontWeight: FontWeight.bold,
  );
  
  static const TextStyle dashboardHeading = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 26.0,
    fontWeight: FontWeight.bold,
    height: 1.2,
  );
  
  static const TextStyle sectionHeading = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 16.0,
    fontWeight: FontWeight.bold,
  );
  
  static const TextStyle metricLabel = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 12.0,
  );
  
  static const TextStyle metricValue = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 18.0,
    fontWeight: FontWeight.bold,
  );
  
  static const TextStyle badgeText = TextStyle(
    color: Colors.teal,
    fontWeight: FontWeight.bold,
    fontSize: 11.0,
  );

  // Booking Styles
  static const TextStyle counsellorName = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 17.0,
    fontWeight: FontWeight.bold,
  );
  
  static const TextStyle expertiseTag = TextStyle(
    color: Color(0xFF6B7280),
    fontSize: 10.0,
    fontWeight: FontWeight.bold,
  );
  
  static const TextStyle feedbackQuote = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 13.0,
    height: 1.5,
    fontStyle: FontStyle.italic,
  );
  
  static const TextStyle feedbackAuthor = TextStyle(
    color: Colors.grey,
    fontSize: 11.0,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle quickActionLabel = TextStyle(
    fontSize: 10.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  static const TextStyle appBarTitle = TextStyle(
    color: AppColors.textPrimary,
    fontWeight: FontWeight.bold,
    fontSize: 18.0,
  );

  static const TextStyle detailLabel = TextStyle(
    color: Colors.grey,
    fontSize: 11.0,
  );

  static const TextStyle detailValue = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 15.0,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle infoNotice = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 12.0,
    height: 1.5,
  );

  static const TextStyle calendarDay = TextStyle(
    color: AppColors.textPrimary,
    fontWeight: FontWeight.w500,
    fontSize: 14.0,
  );

  static const TextStyle calendarMonthLabel = TextStyle(
    color: AppColors.textPrimary,
    fontWeight: FontWeight.bold,
    fontSize: 16.0,
  );

  static const TextStyle calendarWeekday = TextStyle(
    color: Colors.grey,
    fontSize: 10.0,
    fontWeight: FontWeight.bold,
  );

  // Home & Global Styles
  static const TextStyle homeAppBarTitle = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.w900,
    letterSpacing: 1.5,
    fontSize: 20.0,
  );

  static const TextStyle sectionHeadingLarge = TextStyle(
    fontSize: 18.0,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle viewAllAction = TextStyle(
    color: Colors.grey,
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle footerText = TextStyle(
    color: Colors.white70,
    fontSize: 12.0,
  );

  // Auth Styles
  static const TextStyle authTitle = TextStyle(
    fontSize: 28.0,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle authSubtitle = TextStyle(
    fontSize: 14.0,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  static const TextStyle authButtonLabel = TextStyle(
    color: Colors.white,
    fontSize: 16.0,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle heroTitle = TextStyle(
    color: Colors.white,
    fontSize: 24.0,
    fontWeight: FontWeight.w900,
    height: 1.1,
  );

  static const TextStyle heroSubtitle = TextStyle(
    color: Colors.white,
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
  );
}
