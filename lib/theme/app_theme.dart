import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ===========================================================================
// COLOR CONSTANTS
// ===========================================================================
class AppColors {
  // Primary gradient colors (Yellow → Orange)
  static const Color primaryLight = Color(0xFFFFB74D);
  static const Color primaryDark = Color(0xFFE86F2D);

  // Background gradient colors (warm cream tones)
  static const Color bgLight = Color(0xFFF7F8FA);
  static const Color bgDark = Color(0xFFF1F3F5);

  // Card gradient colors
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFFFFFFFF);

  // Text colors
  static const Color textDark = Color(0xFF20252B);
  static const Color textGray = Color(0xFF6D747C);

  // Status colors
  static const Color danger = Color(0xFFD32F2F);
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF9A825);
  static const Color info = Color(0xFF0288D1);
  static const Color purple = Color(0xFF7B1FA2);

  // Border / divider
  static const Color border = Color(0xFFE5E8EB);
}

// ===========================================================================
// GRADIENT HELPERS
// ===========================================================================
class AppGradients {
  static const LinearGradient primary = LinearGradient(
    colors: [AppColors.primaryLight, AppColors.primaryDark],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient primaryHover = LinearGradient(
    colors: [Color(0xFFFFB300), Color(0xFFE65100)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient background = LinearGradient(
    colors: [AppColors.bgLight, AppColors.bgDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient card = LinearGradient(
    colors: [AppColors.cardLight, AppColors.cardDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient success = LinearGradient(
    colors: [Color(0xFF66BB6A), Color(0xFF2E7D32)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient danger = LinearGradient(
    colors: [Color(0xFFEF5350), Color(0xFFC62828)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient warning = LinearGradient(
    colors: [Color(0xFFFFEE58), Color(0xFFF9A825)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

// ===========================================================================
// TEXT STYLES
// ===========================================================================
class AppTextStyles {
  static TextStyle get heading => GoogleFonts.inter(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  static TextStyle get subheading => GoogleFonts.inter(
    fontSize: 19,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static TextStyle get headerSub => GoogleFonts.inter(
    fontSize: 13,
    color: const Color(0xFFFFFDE7),
    fontWeight: FontWeight.w400,
  );

  static TextStyle get body =>
      GoogleFonts.inter(fontSize: 14, color: AppColors.textDark, height: 1.35);

  static TextStyle get bodyGray =>
      GoogleFonts.inter(fontSize: 14, color: AppColors.textGray);

  static TextStyle get label => GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );

  static TextStyle get caption =>
      GoogleFonts.inter(fontSize: 11, color: AppColors.textGray);

  static TextStyle get button => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
}

// ===========================================================================
// BOX DECORATIONS
// ===========================================================================
class AppDecorations {
  static BoxDecoration get background =>
      const BoxDecoration(gradient: AppGradients.background);

  static BoxDecoration get card => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.border),
  );

  static BoxDecoration get cardLarge => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: AppColors.border),
  );

  static BoxDecoration get inputField => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppColors.border, width: 2),
  );

  static BoxDecoration get headerCurve => BoxDecoration(
    gradient: AppGradients.primary,
    borderRadius: const BorderRadius.only(
      bottomLeft: Radius.circular(25),
      bottomRight: Radius.circular(25),
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.primaryDark.withOpacity(0.2),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );
}
