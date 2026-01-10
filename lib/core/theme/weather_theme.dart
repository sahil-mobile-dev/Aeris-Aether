import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WeatherTheme {
  static Color getPrimaryColor(String condition) {
    condition = condition.toLowerCase();
    if (condition.contains('clear')) {
      return const Color(0xFFFFE082); // Sunny Yellow
    } else if (condition.contains('cloud')) {
      return const Color(0xFFB0BEC5); // Cloudy Grey
    } else if (condition.contains('rain')) {
      return const Color(0xFF90CAF9); // Rain Blue
    } else if (condition.contains('thunderstorm')) {
      return const Color(0xFFB39DDB); // Stormy Purple
    } else if (condition.contains('snow')) {
      return const Color(0xFFE1F5FE); // Snow White/Blue
    } else if (condition.contains('mist') || condition.contains('fog')) {
      return const Color(0xFFCFD8DC); // Misty Grey
    }
    return const Color(0xFFA084E8); // Default Lavender (from Figma)
  }

  static List<Color> getGradient(String condition) {
    condition = condition.toLowerCase();
    if (condition.contains('clear')) {
      return [const Color(0xFFFFF9C4), const Color(0xFFFFE082)];
    } else if (condition.contains('cloud')) {
      return [const Color(0xFFECEFF1), const Color(0xFFB0BEC5)];
    } else if (condition.contains('rain')) {
      return [const Color(0xFFE3F2FD), const Color(0xFF90CAF9)];
    } else if (condition.contains('thunderstorm')) {
      return [const Color(0xFFEDE7F6), const Color(0xFFB39DDB)];
    } else if (condition.contains('snow')) {
      return [const Color(0xFFF1F8E9), const Color(0xFFE1F5FE)];
    }
    return [
      const Color(0xFFF3F0F9),
      const Color(0xFFA084E8),
    ]; // Default Lavender Gradient
  }

  static ThemeData getThemeData(String condition) {
    final primaryColor = getPrimaryColor(condition);

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
        surface: const Color(0xFFF3F0F9),
      ),
      textTheme: GoogleFonts.outfitTextTheme(),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        color: Colors.white,
      ),
    );
  }
}
