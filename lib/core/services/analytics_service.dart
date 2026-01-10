import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:uuid/uuid.dart';
import '../utils/logger.dart';

class AnalyticsService {
  final Mixpanel? mixpanel;
  final FirebaseCrashlytics? crashlytics;
  final DeviceInfoPlugin deviceInfo;

  AnalyticsService({
    required this.mixpanel,
    this.crashlytics,
    required this.deviceInfo,
  });

  String? _userId;

  Future<void> init() async {
    try {
      _userId = await _getPersistentId();
      if (_userId != null) {
        mixpanel?.identify(_userId!);
        if (!kIsWeb) {
          crashlytics?.setUserIdentifier(_userId!);
        }
        talker.info("Analytics Initialized with ID: $_userId");
      }

      trackEvent(
        'App Launched',
        properties: {
          'platform': kIsWeb ? 'Web' : Platform.operatingSystem,
          'version': '1.0.0',
        },
      );
    } catch (e, stack) {
      talker.error("Failed to initialize Analytics", e, stack);
    }
  }

  Future<String> _getPersistentId() async {
    try {
      if (kIsWeb) {
        final webInfo = await deviceInfo.webBrowserInfo;
        return "${webInfo.browserName.name}_${const Uuid().v4()}";
        // Note: Real web persistence usually requires html.window.localStorage
        // For now using simple UUID for the session.
      } else if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        return androidInfo.id;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? const Uuid().v4();
      }
      return const Uuid().v4();
    } catch (e) {
      return const Uuid().v4();
    }
  }

  void trackEvent(String eventName, {Map<String, dynamic>? properties}) {
    mixpanel?.track(eventName, properties: properties);
    talker.info("Analytics Event: $eventName $properties");
  }

  void trackWeatherFetch({
    required String city,
    required String provider,
    required bool isSuccess,
    String? error,
  }) {
    trackEvent(
      'Weather Request',
      properties: {
        'city': city,
        'provider': provider,
        'status': isSuccess ? 'Success' : 'Failure',
        if (error != null) 'error': error,
      },
    );
  }

  void trackFailover({
    required String from,
    required String to,
    required String error,
  }) {
    trackEvent(
      'Provider Failover',
      properties: {'from': from, 'to': to, 'error': error},
    );
    if (!kIsWeb) {
      crashlytics?.log("Failover: $from -> $to (Error: $error)");
    }
  }

  void trackMapInteraction(double lat, double lon) {
    trackEvent('Map Interaction', properties: {'lat': lat, 'lon': lon});
  }

  void recordError(dynamic error, StackTrace? stack, {String? reason}) {
    if (!kIsWeb) {
      crashlytics?.recordError(error, stack, reason: reason);
    }
  }
}
