import 'package:flutter/material.dart';

class CalmFocusColors {
  // Core Brand & Surfaces
  static const Color offWhiteBg = Color(0xFFF8FAFC);
  static const Color pureWhiteSurface = Color(0xFFFFFFFF);
  static const Color deepSlateBg = Color(0xFF0F172A);
  static const Color elevatedSlateSurface = Color(0xFF1E293B);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderDark = Color(0xFF334155);

  // Brand & Semantic Tokens
  static const Color midnightNavy = Color(0xFF1E3A8A);
  static const Color midnightNavyBright = Color(0xFF3B82F6);
  static const Color sageGreen = Color(0xFF10B981);
  static const Color softCoral = Color(0xFFF43F5E);
  static const Color textMutedLight = Color(0xFF475569);
  static const Color textMutedDark = Color(0xFF94A3B8);
}

class AppTheme {
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: CalmFocusColors.midnightNavy,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFDBEAFE),
      onPrimaryContainer: CalmFocusColors.midnightNavy,
      secondary: CalmFocusColors.sageGreen,
      onSecondary: Colors.white,
      error: CalmFocusColors.softCoral,
      onError: Colors.white,
      surface: CalmFocusColors.pureWhiteSurface,
      onSurface: CalmFocusColors.deepSlateBg,
      surfaceContainerHighest: Color(0xFFF1F5F9),
      outline: CalmFocusColors.borderLight,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CalmFocusColors.offWhiteBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: CalmFocusColors.offWhiteBg,
        foregroundColor: CalmFocusColors.midnightNavy,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: CalmFocusColors.midnightNavy,
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: CalmFocusColors.pureWhiteSurface,
        elevation: 0,
        shadowColor: CalmFocusColors.deepSlateBg.withValues(alpha: 0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: CalmFocusColors.borderLight, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: CalmFocusColors.pureWhiteSurface,
        elevation: 2,
        indicatorColor: CalmFocusColors.midnightNavy.withValues(alpha: 0.12),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: CalmFocusColors.midnightNavy);
          }
          return const IconThemeData(color: CalmFocusColors.textMutedLight);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: CalmFocusColors.midnightNavy,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            );
          }
          return const TextStyle(
            color: CalmFocusColors.textMutedLight,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CalmFocusColors.midnightNavy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: CalmFocusColors.borderLight,
          disabledForegroundColor: CalmFocusColors.textMutedLight,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CalmFocusColors.midnightNavy,
          side: const BorderSide(color: CalmFocusColors.midnightNavy, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CalmFocusColors.pureWhiteSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CalmFocusColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CalmFocusColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: CalmFocusColors.midnightNavy,
            width: 1.8,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: CalmFocusColors.pureWhiteSurface,
        selectedColor: CalmFocusColors.midnightNavy,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        side: const BorderSide(color: CalmFocusColors.borderLight),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return CalmFocusColors.sageGreen;
          }
          return null;
        }),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: CalmFocusColors.midnightNavy,
        foregroundColor: Colors.white,
      ),
      dividerTheme: const DividerThemeData(
        color: CalmFocusColors.borderLight,
        thickness: 1,
      ),
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: CalmFocusColors.midnightNavyBright,
      onPrimary: Colors.white,
      primaryContainer: CalmFocusColors.midnightNavy,
      onPrimaryContainer: Color(0xFFDBEAFE),
      secondary: CalmFocusColors.sageGreen,
      onSecondary: CalmFocusColors.deepSlateBg,
      error: CalmFocusColors.softCoral,
      onError: Colors.white,
      surface: CalmFocusColors.elevatedSlateSurface,
      onSurface: CalmFocusColors.offWhiteBg,
      surfaceContainerHighest: Color(0xFF293548),
      outline: CalmFocusColors.borderDark,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CalmFocusColors.deepSlateBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: CalmFocusColors.deepSlateBg,
        foregroundColor: CalmFocusColors.offWhiteBg,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: CalmFocusColors.offWhiteBg,
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: CalmFocusColors.elevatedSlateSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: CalmFocusColors.borderDark, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: CalmFocusColors.elevatedSlateSurface,
        elevation: 2,
        indicatorColor: CalmFocusColors.midnightNavy,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Colors.white);
          }
          return const IconThemeData(color: CalmFocusColors.textMutedDark);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            );
          }
          return const TextStyle(
            color: CalmFocusColors.textMutedDark,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CalmFocusColors.midnightNavy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: CalmFocusColors.borderDark,
          disabledForegroundColor: CalmFocusColors.textMutedDark,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CalmFocusColors.offWhiteBg,
          side: const BorderSide(color: CalmFocusColors.borderDark, width: 1.3),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CalmFocusColors.elevatedSlateSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CalmFocusColors.borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CalmFocusColors.borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: CalmFocusColors.midnightNavyBright,
            width: 1.8,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: CalmFocusColors.elevatedSlateSurface,
        selectedColor: CalmFocusColors.midnightNavy,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        side: const BorderSide(color: CalmFocusColors.borderDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return CalmFocusColors.sageGreen;
          }
          return null;
        }),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: CalmFocusColors.midnightNavy,
        foregroundColor: Colors.white,
      ),
      dividerTheme: const DividerThemeData(
        color: CalmFocusColors.borderDark,
        thickness: 1,
      ),
    );
  }
}
