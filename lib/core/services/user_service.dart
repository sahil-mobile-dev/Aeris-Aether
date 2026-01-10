import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import '../utils/logger.dart';

class UserService {
  final FirebaseFirestore firestore;
  final DeviceInfoPlugin deviceInfo;

  UserService({required this.firestore, required this.deviceInfo});

  /// Saves the user's interaction when they confirm a location.
  /// This creates/updates the user profile and adds a log entry to history.
  Future<void> saveUserInteraction({
    required LatLng location,
    required String city,
  }) async {
    try {
      final deviceId = await _getDeviceId();
      final userRef = firestore.collection('users').doc(deviceId);

      // 1. Prepare Device Data
      final deviceData = await _getDeviceData();

      // 2. Update User Profile
      // We use set with merge: true to avoid overwriting existing fields like 'firstSeenAt' if we managed it strictly,
      // but here we just want to ensure the latest device info and last active time are recorded.
      await userRef.set({
        'deviceId': deviceId,
        'lastActiveAt': FieldValue.serverTimestamp(),
        'platform': kIsWeb ? 'web' : Platform.operatingSystem,
        'deviceInfo': deviceData,
        // We can safely set firstSeenAt using a conditional update or just ignore if it exists,
        // but for simplicity in this flow, we'll let Firestore handle the document creation.
        // Ideally, firstSeenAt should only be set on creation.
      }, SetOptions(merge: true));

      // Ensure firstSeenAt exists (if it's a new doc, this might be a second call, but strictly speaking
      // merge won't respect "create only". For a true "firstSeen", we can check existence or use a separate create flow.
      // For now, "firstSeenAt" logic is implied by the creation of the doc or handled by specific onboarding logic
      // if strictly needed. Providing 'createdAt' in the sub-collection is duplicate but useful.

      // 3. Log Specific Location Interaction (History)
      // specific collection for granular tracking of "how many locations"
      await userRef.collection('location_history').add({
        'latitude': location.latitude,
        'longitude': location.longitude,
        'city': city,
        'timestamp': FieldValue.serverTimestamp(),
        'action': 'location_confirmed',
        'timezone': DateTime.now().timeZoneName,
      });

      talker.info("User interaction saved for device: $deviceId at $city");
    } catch (e, stack) {
      talker.error("Failed to save user interaction", e, stack);
    }
  }

  Future<String> _getDeviceId() async {
    try {
      if (kIsWeb) {
        final webInfo = await deviceInfo.webBrowserInfo;
        return "${webInfo.browserName.name}_${webInfo.userAgent ?? 'unknown'}";
      } else if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        return androidInfo.id; // Unique ID on Android
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? const Uuid().v4();
      }
      return const Uuid().v4();
    } catch (e) {
      return const Uuid().v4(); // Fallback
    }
  }

  Future<Map<String, dynamic>> _getDeviceData() async {
    try {
      if (kIsWeb) {
        final webInfo = await deviceInfo.webBrowserInfo;
        return {
          'browser': webInfo.browserName.name,
          'platform': webInfo.platform,
          'userAgent': webInfo.userAgent,
        };
      } else if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        return {
          'brand': androidInfo.brand,
          'model': androidInfo.model,
          'osVersion': androidInfo.version.release,
          'sdkInt': androidInfo.version.sdkInt,
          'isPhysicalDevice': androidInfo.isPhysicalDevice,
        };
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return {
          'name': iosInfo.name,
          'model': iosInfo.model,
          'systemName': iosInfo.systemName,
          'systemVersion': iosInfo.systemVersion,
          'isPhysicalDevice': iosInfo.isPhysicalDevice,
        };
      }
      return {};
    } catch (e) {
      return {'error': e.toString()};
    }
  }
}
