import 'package:flutter/material.dart';

/// Application-wide color constants
/// 
/// This file contains all the color definitions used throughout the application
/// following Material 3 design guidelines.

class AppColors {
  // Private constructor to prevent instantiation
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFF6750A4);
  static const Color primaryLight = Color(0xFF9F77ED);
  static const Color primaryDark = Color(0xFF422C6E);
  
  // Secondary Colors
  static const Color secondary = Color(0xFF625B71);
  static const Color secondaryLight = Color(0xFF8D8499);
  static const Color secondaryDark = Color(0xFF463F55);
  
  // Tertiary Colors
  static const Color tertiary = Color(0xFF7D5260);
  static const Color tertiaryLight = Color(0xFFAA7B8B);
  static const Color tertiaryDark = Color(0xFF563642);
  
  // Neutral Colors
  static const Color neutral = Color(0xFF606060);
  static const Color neutralLight = Color(0xFF8A8A8A);
  static const Color neutralDark = Color(0xFF424242);
  
  // Background Colors
  static const Color background = Color(0xFFFFFBFE);
  static const Color backgroundDark = Color(0xFF1C1B1F);
  static const Color surface = Color(0xFFFFFBFE);
  static const Color surfaceDark = Color(0xFF1C1B1F);
  static const Color surfaceVariant = Color(0xFFE7E0EC);
  static const Color surfaceVariantDark = Color(0xFF49454F);
  
  // Text Colors
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color onBackground = Color(0xFF1C1B1F);
  static const Color onBackgroundDark = Color(0xFFE6E1E5);
  static const Color onSurface = Color(0xFF1C1B1F);
  static const Color onSurfaceDark = Color(0xFFE6E1E5);
  static const Color onSurfaceVariant = Color(0xFF49454F);
  static const Color onSurfaceVariantDark = Color(0xFFCAC4D0);
  
  // Error Colors
  static const Color error = Color(0xFFB3261E);
  static const Color errorLight = Color(0xFFE65C5C);
  static const Color errorDark = Color(0xFF8C1D18);
  static const Color onError = Color(0xFFFFFFFF);
  
  // Success Colors
  static const Color success = Color(0xFF386A20);
  static const Color successLight = Color(0xFF5C9138);
  static const Color successDark = Color(0xFF264A13);
  static const Color onSuccess = Color(0xFFFFFFFF);
  
  // Warning Colors
  static const Color warning = Color(0xFF7C5800);
  static const Color warningLight = Color(0xFFB38300);
  static const Color warningDark = Color(0xFF563C00);
  static const Color onWarning = Color(0xFFFFFFFF);
  
  // Info Colors
  static const Color info = Color(0xFF00639B);
  static const Color infoLight = Color(0xFF008DCB);
  static const Color infoDark = Color(0xFF00476E);
  static const Color onInfo = Color(0xFFFFFFFF);
  
  // Chat Specific Colors
  static const Color sentMessageBackground = Color(0xFF6750A4);
  static const Color receivedMessageBackground = Color(0xFFE7E0EC);
  static const Color sentMessageBackgroundDark = Color(0xFF422C6E);
  static const Color receivedMessageBackgroundDark = Color(0xFF49454F);
  static const Color sentMessageText = Color(0xFFFFFFFF);
  static const Color receivedMessageText = Color(0xFF1C1B1F);
  static const Color receivedMessageTextDark = Color(0xFFE6E1E5);
  
  // Status Colors
  static const Color online = Color(0xFF386A20);
  static const Color offline = Color(0xFF606060);
  static const Color away = Color(0xFF7C5800);
  static const Color busy = Color(0xFFB3261E);
  
  // Overlay Colors
  static const Color overlay = Color(0x80000000);
  static const Color overlayLight = Color(0x40000000);
  
  // Divider Colors
  static const Color divider = Color(0x1F000000);
  static const Color dividerDark = Color(0x1FFFFFFF);
  
  // Shadow Colors
  static const Color shadow = Color(0x40000000);
  static const Color shadowLight = Color(0x20000000);
  
  // Gradient Colors
  static const List<Color> primaryGradient = [
    Color(0xFF6750A4),
    Color(0xFF9F77ED),
  ];
  
  static const List<Color> secondaryGradient = [
    Color(0xFF625B71),
    Color(0xFF8D8499),
  ];
  
  static const List<Color> chatGradient = [
    Color(0xFF6750A4),
    Color(0xFF7D5260),
  ];
}
