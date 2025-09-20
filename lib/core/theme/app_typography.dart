import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Typography system following Claude-inspired design principles
class AppTypography {
  // Private constructor to prevent instantiation
  AppTypography._();

  // Font family
  static const String fontFamily = 'SF Pro Display'; // iOS system font, falls back to Roboto on Android

  // Headings
  static const TextStyle h1 = TextStyle(
    fontSize: 32,
    height: 1.25, // 40px line height
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    fontFamily: fontFamily,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 24,
    height: 1.33, // 32px line height
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontFamily: fontFamily,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: 20,
    height: 1.4, // 28px line height
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontFamily: fontFamily,
  );

  static const TextStyle h4 = TextStyle(
    fontSize: 18,
    height: 1.33, // 24px line height
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    fontFamily: fontFamily,
  );

  // Body Text
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    height: 1.5, // 24px line height
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    fontFamily: fontFamily,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    height: 1.43, // 20px line height
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    fontFamily: fontFamily,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    height: 1.33, // 16px line height
    fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
    fontFamily: fontFamily,
  );

  // Interactive Elements
  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    height: 1.25, // 20px line height
    fontWeight: FontWeight.w500,
    fontFamily: fontFamily,
  );

  static const TextStyle linkText = TextStyle(
    fontSize: 14,
    height: 1.43, // 20px line height
    fontWeight: FontWeight.w500,
    color: AppColors.primaryBlack,
    fontFamily: fontFamily,
  );

  // Special purpose
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    height: 1.33, // 16px line height
    fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
    fontFamily: fontFamily,
  );

  static const TextStyle overline = TextStyle(
    fontSize: 10,
    height: 1.6, // 16px line height
    fontWeight: FontWeight.w600,
    color: AppColors.textTertiary,
    letterSpacing: 0.5,
    fontFamily: fontFamily,
  );

  // Helper methods for color variations
  static TextStyle h1White = h1.copyWith(color: AppColors.white);
  static TextStyle h2White = h2.copyWith(color: AppColors.white);
  static TextStyle h3White = h3.copyWith(color: AppColors.white);
  static TextStyle h4White = h4.copyWith(color: AppColors.white);
  
  static TextStyle bodyLargeWhite = bodyLarge.copyWith(color: AppColors.white);
  static TextStyle bodyMediumWhite = bodyMedium.copyWith(color: AppColors.white);
  static TextStyle bodySmallWhite = bodySmall.copyWith(color: AppColors.white);
  
  static TextStyle buttonTextWhite = buttonText.copyWith(color: AppColors.white);
  static TextStyle captionWhite = caption.copyWith(color: AppColors.white);
}
