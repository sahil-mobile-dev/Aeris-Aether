import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/weather.dart';
import 'glass_container.dart';

class HourlyForecastItem extends StatelessWidget {
  final Weather weather;

  const HourlyForecastItem({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              DateFormat('ha').format(weather.dateTime).toLowerCase(),
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            _getWeatherIcon(weather.iconCode, size: 32),
            const SizedBox(height: 12),
            Text(
              '${weather.temperature.round()}°',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getWeatherIcon(String iconCode, {double size = 24}) {
    // OpenWeatherMap icons: https://openweathermap.org/weather-conditions
    return Image.network(
      'https://openweathermap.org/img/wn/$iconCode@2x.png',
      width: size,
      height: size,
      errorBuilder: (context, error, stackTrace) =>
          Icon(Icons.wb_cloudy_outlined, color: Colors.white, size: size),
    );
  }
}
