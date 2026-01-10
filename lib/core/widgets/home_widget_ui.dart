import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aeris_aether/features/weather/domain/entities/weather.dart';
import 'package:aeris_aether/features/weather/domain/entities/forecast.dart';

class HomeWidgetUi extends StatelessWidget {
  final Weather weather;
  final Forecast forecast;

  const HomeWidgetUi({
    super.key,
    required this.weather,
    required this.forecast,
  });

  @override
  Widget build(BuildContext context) {
    // Reference style uses a dark, premium background.
    // We can keep dynamic but make it deeper/richer or stick to the reference dark brown/grey if preferred.
    // User mentioned "Design it more better Way", avoiding the "Strech".
    // Reference has a dark background. Let's try a sleek dark theme that looks good.
    final gradientColors = [const Color(0xFF2E232F), const Color(0xFF4A3845)];

    // Formatting

    return Container(
      // Maximize up to 4x4.
      // Approximate dp size for 4x4 on standard density is ~300x300 or larger.
      // Let's go with a substantial square-ish size.
      // width: 320,
      // height: 320,
      decoration: BoxDecoration(
        color: const Color(0xFF3E363F), // Fallback
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Section: City + Condition + Temp
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Column: Location, Condition, Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weather.cityName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          _getIconData(weather.mainCondition),
                          color: const Color(
                            0xFFFFD54F,
                          ), // Amber/Yellowish icon
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          weather.mainCondition,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Feels like ${weather.feelsLike.round()}°",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${weather.tempMax.round()}° · ${weather.tempMin.round()}°",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              // Right Column: Big Temp
              Text(
                "${weather.temperature.round()}°",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 72,
                  fontWeight:
                      FontWeight.w400, // Thin/Light style like reference
                  height: 1.0,
                ),
              ),
            ],
          ),

          const Spacer(),

          // Bottom Section: Hourly Forecast Strip
          // We'll parse the forecast list. Assuming generic list of Weather objects.
          // We'll take the next 5 items.
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // If forecast list is empty, show placeholders or current info repeated
                if (forecast.list.isEmpty)
                  const Text(
                    "No forecast data",
                    style: TextStyle(color: Colors.white70),
                  ),

                // Map first few items
                ...forecast.list.take(5).map((item) {
                  return Column(
                    children: [
                      Text(
                        "${item.temperature.round()}°",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Icon(
                        _getIconData(item.mainCondition),
                        color: const Color(0xFFFFD54F),
                        size: 20,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatTime(
                          item.dateTime,
                        ), // You might need to adjust formatting based on data
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    // Check if it's "Now" (close to current time)?
    // For simplicity, just return Hour AM/PM
    return DateFormat('h a').format(dateTime).toLowerCase();
  }

  IconData _getIconData(String condition) {
    switch (condition.toLowerCase()) {
      case 'thunderstorm':
        return Icons.thunderstorm;
      case 'drizzle':
        return Icons.grain;
      case 'rain':
        return Icons.water_drop;
      case 'snow':
        return Icons.ac_unit;
      case 'clear':
        return Icons.wb_sunny;
      case 'clouds':
        return Icons.cloud;
      default:
        // Attempt to map logic if needed, or fallback
        if (condition.toLowerCase().contains("cloud")) return Icons.cloud;
        if (condition.toLowerCase().contains("rain")) return Icons.water_drop;
        return Icons.wb_sunny;
    }
  }
}
