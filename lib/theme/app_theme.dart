import 'package:material_ui/material_ui.dart';

// Naam purane hain, lekin rang ab noir wale hain:
// royalBlue = crimson lal, darkBlue = kala, gold = tape ka peela,
// lightBeige = manila folder ka kaghaz.
class AppColors {
  static const royalBlue = Color(0xFFA61B1F); // khoon jaisa gehra lal
  static const darkBlue = Color(0xFF111114); // noir kala
  static const beige = Color(0xFFD6C9AC); // purane kaghaz ka kinara
  static const lightBeige = Color(0xFFECE4D3); // manila folder kaghaz
  static const gold = Color(0xFFF2B705); // crime scene tape ka peela
  static const textDark = Color(0xFF1C1C1C);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    // Transparent: peeche NoirBackground nazar aata hai
    scaffoldBackgroundColor: Colors.transparent,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.royalBlue,
      primary: AppColors.royalBlue,
      secondary: AppColors.gold,
      surface: const Color(0xFFF7F2E6),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkBlue,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: 2,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.royalBlue,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.beige),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.beige, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.royalBlue, width: 2),
      ),
    ),
  );
}