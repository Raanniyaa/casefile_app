import 'package:material_ui/material_ui.dart';

class AppColors {
  static const royalBlue = Color(0xFF2347A8);
  static const darkBlue = Color(0xFF14295F);
  static const beige = Color(0xFFF5EBDD);
  static const lightBeige = Color(0xFFFAF6EE);
  static const gold = Color(0xFFC9A24B);
  static const textDark = Color(0xFF1B1F2E);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.lightBeige,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.royalBlue,
      primary: AppColors.royalBlue,
      secondary: AppColors.gold,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.royalBlue,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.royalBlue,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.beige),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.beige, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.royalBlue, width: 2),
      ),
    ),
  );
}