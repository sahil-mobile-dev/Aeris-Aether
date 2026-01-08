import 'package:flutter/material.dart';

class WeatherTheme {
  static List<Color> getGradient(String condition) {
    condition = condition.toLowerCase();
    if (condition.contains('clear')) {
      return [const Color(0xFF2193b0), const Color(0xFF6dd5ed)];
    } else if (condition.contains('cloud')) {
      return [const Color(0xFF304352), const Color(0xFFd7d2cc)];
    } else if (condition.contains('rain')) {
      return [const Color(0xFF000046), const Color(0xFF1CB5E0)];
    } else if (condition.contains('thunderstorm')) {
      return [const Color(0xFF0F2027), const Color(0xFF2C5364)];
    } else if (condition.contains('snow')) {
      return [const Color(0xFF83a4d4), const Color(0xFFb6fbff)];
    } else if (condition.contains('mist') || condition.contains('fog')) {
      return [const Color(0xFF606c88), const Color(0xFF3f4c6b)];
    }
    return [const Color(0xFF1A1C1E), const Color(0xFF2C3E50)];
  }

  static Color getPrimaryColor(String condition) {
    return getGradient(condition).first;
  }
}
