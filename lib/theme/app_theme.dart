import 'package:flutter/material.dart';

class AppColors {
  static const Color chatBackground =
      Color(0xFFE8ECEF);
  static const Color appBarBackground = Color(0xFF1F2C33); // Deep Navy/Charcoal

  static const Color bubbleMe = Color(0xFFD9FDD3); // WhatsApp-style premium green
  static const Color bubbleOther = Colors.white;

  static const Color textMe = Color(0xFF111B21);
  static const Color textOther = Color(0xFF111B21);
  static const Color timeMe = Color(0xFF667781);
  static const Color timeOther = Color(0xFF667781);

  static const Color statusIconMe = Color(0xFF53BDEB); // Sky blue read receipts
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.appBarBackground,
        primary: AppColors.appBarBackground,
        onPrimary: Colors.white,
        surfaceTint: Colors.transparent,
      ),
      scaffoldBackgroundColor: AppColors.chatBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.appBarBackground,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}
