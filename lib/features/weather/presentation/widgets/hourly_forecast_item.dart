import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:weather_icons/weather_icons.dart';
import '../../domain/entities/weather.dart';
import 'weather_card.dart';

class HourlyForecastItem extends StatelessWidget {
  final Weather weather;

  const HourlyForecastItem({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: WeatherCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderRadius: 20,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              DateFormat('ha').format(weather.dateTime).toLowerCase(),
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            _getWeatherIcon(weather.iconCode, context, size: 24),
            const SizedBox(height: 8),
            Text(
              '${weather.temperature.round()}°',
              style: const TextStyle(
                color: Color(0xFF1A1C1E),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getWeatherIcon(
    String iconCode,
    BuildContext context, {
    double size = 24,
  }) {
    IconData iconData;

    // Simple mapping for demonstration, can be expanded
    if (iconCode.startsWith('01')) {
      iconData = WeatherIcons.day_sunny;
    } else if (iconCode.startsWith('02')) {
      iconData = WeatherIcons.day_cloudy;
    } else if (iconCode.startsWith('03') || iconCode.startsWith('04')) {
      iconData = WeatherIcons.cloudy;
    } else if (iconCode.startsWith('09') || iconCode.startsWith('10')) {
      iconData = WeatherIcons.rain;
    } else if (iconCode.startsWith('11')) {
      iconData = WeatherIcons.thunderstorm;
    } else if (iconCode.startsWith('13')) {
      iconData = WeatherIcons.snow;
    } else {
      iconData = WeatherIcons.day_fog;
    }

    return BoxedIcon(
      iconData,
      color: Theme.of(context).colorScheme.primary,
      size: size,
    );
  }
}
