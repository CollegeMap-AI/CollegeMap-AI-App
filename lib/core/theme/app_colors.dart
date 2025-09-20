import 'package:flutter/material.dart';

/// Clean black and white color palette for collegemap.ai
class AppColors {
  // Private constructor to prevent instantiation
  AppColors._();

  // Primary Colors (Black and White scheme)
  static const Color primaryBlack = Color(0xFF000000);
  static const Color primaryGray = Color(0xFF6B7280);
  static const Color primaryLight = Color(0xFF9CA3AF);

  // Neutral Palette
  static const Color white = Color(0xFFFFFFFF);
  static const Color gray50 = Color(0xFFFAFAFA);
  static const Color gray100 = Color(0xFFF5F5F5);
  static const Color gray200 = Color(0xFFE5E5E5);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray400 = Color(0xFF9CA3AF);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray700 = Color(0xFF374151);
  static const Color gray800 = Color(0xFF1F2937);
  static const Color gray900 = Color(0xFF111827);
  static const Color black = Color(0xFF000000);

  // Semantic Colors (more subtle for B&W theme)
  static const Color successGreen = Color(0xFF059669);
  static const Color warningAmber = Color(0xFFD97706);
  static const Color errorRed = Color(0xFFDC2626);
  static const Color infoBlue = Color(0xFF2563EB);

  // Text Colors
  static const Color textPrimary = black;
  static const Color textSecondary = gray700;
  static const Color textTertiary = gray500;

  // Background Colors
  static const Color background = white;
  static const Color backgroundSecondary = gray50;
  static const Color cardBackground = white;

  // Border Colors
  static const Color border = gray200;
  static const Color borderLight = gray100;
  static const Color borderDark = gray300;

  // Component specific colors
  static const Color shimmerBase = gray100;
  static const Color shimmerHighlight = white;
  
  // Focus and interaction states
  static const Color focusOutline = primaryBlack;
  static const Color hoverOverlay = Color(0x0A000000); // 4% black overlay
  static const Color pressedOverlay = Color(0x14000000); // 8% black overlay
  
  // Accent colors for variety while maintaining B&W theme
  static const Color accent = gray800;
  static const Color accentLight = gray600;
}
