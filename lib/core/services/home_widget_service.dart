import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:aeris_aether/features/weather/domain/entities/weather.dart';
import 'package:aeris_aether/features/weather/domain/entities/forecast.dart';
import 'package:aeris_aether/core/utils/logger.dart';
import 'package:aeris_aether/core/widgets/home_widget_ui.dart';

class HomeWidgetService {
  static const String androidWidgetProvider = 'WeatherWidgetProvider';
  static const String appGroupId = 'group.aeris_aether';

  Future<void> updateWidget({
    required Weather weather,
    required Forecast forecast,
  }) async {
    if (kIsWeb) {
      talker.info('Home Widget updates are skipped on Web.');
      return;
    }
    try {
      // Set App Group ID for iOS
      await HomeWidget.setAppGroupId(appGroupId);

      // Render the Flutter widget to an image file
      final path = await HomeWidget.renderFlutterWidget(
        HomeWidgetUi(weather: weather, forecast: forecast),
        key: 'weather_widget_image',
        logicalSize: const Size(320, 320), // Matching the widget size
      );

      // Save the path to the image in SharedPreferences for the native widget
      await HomeWidget.saveWidgetData<String>('widget_image_path', path);

      // Update the widget
      await HomeWidget.updateWidget(
        androidName: androidWidgetProvider,
        iOSName: 'WeatherWidget',
        qualifiedAndroidName: 'com.example.aeris_aether.WeatherWidgetProvider',
      );

      talker.info('Home Widget Updated with rendered image at: $path');
    } catch (e) {
      talker.error('Failed to update Home Widget: $e');
    }
  }
}
