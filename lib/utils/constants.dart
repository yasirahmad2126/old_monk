import 'package:flutter/material.dart';

class AppColors {
  // Main Colors
  static const Color primary = Color(0xFF6C5CE7);
  static const Color secondary = Color(0xFFFF9F43);
  static const Color accent = Color(0xFF00D2D3);
  static const Color background = Color(0xFFF9FAFC);
  static const Color darkBackground = Color(0xFF1E1F29);

  // Text Colors
  static const Color textDark = Color(0xFF2D3436);
  static const Color textLight = Color(0xFFF9FAFC);
  static const Color textGrey = Color(0xFF636E72);

  // Game Colors
  static const Color win = Color(0xFF00B894);
  static const Color lose = Color(0xFFFF7675);
  static const Color draw = Color(0xFFFFD76F);

  // UI Colors
  static const Color card = Color(0xFFFFFFFF);
  static const Color darkCard = Color(0xFF2D3748);
  static const Color shadow = Color(0x1A000000);
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFE2E8F0);

  // Status Colors
  static const Color error = Color(0xFFFF7675);
  static const Color success = Color(0xFF00B894);
  static const Color info = Color(0xFF0984E3);
  static const Color warning = Color(0xFFFF9F43);
}

class AppDimensions {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;

  static const double cornerRadius = 12.0;
  static const double cardElevation = 3.0;
  static const double buttonRadius = 8.0;
  static const double inputRadius = 8.0;
}

class AppTextStyles {
  static const TextStyle headline1 = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.bold,
    letterSpacing: -1.5,
  );

  static const TextStyle headline2 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
  );

  static const TextStyle headline3 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const TextStyle headline4 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.25,
  );

  static const TextStyle headline5 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const TextStyle headline6 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
  );

  static const TextStyle subtitle1 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.15,
  );

  static const TextStyle subtitle2 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
  );

  static const TextStyle bodyText1 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.5,
  );

  static const TextStyle bodyText2 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.25,
  );

  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.25,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.4,
  );

  static const TextStyle overline = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.normal,
    letterSpacing: 1.5,
  );
}

class ApiConstants {
  static const String baseUrl = 'https://api.example.com';
  static const String razorpayKeyId = 'rzp_test_123456789';
}
