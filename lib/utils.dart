import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:loyaltycustomer/services/api_service.dart'; // [ADDED]
import 'package:uuid/uuid.dart';

import 'package:firebase_app_installations/firebase_app_installations.dart';

// utility functions
// get or generate device id

Future<String> maybeGenerateDeviceID({FlutterSecureStorage? storage}) async {
  final localStorage = storage ?? const FlutterSecureStorage();
  String? deviceId = await localStorage.read(key: "deviceId");
  if (deviceId == null) {
    deviceId = Uuid().v4();
    // debugPrint("Generated new deviceId: $deviceId");
    await localStorage.write(key: "deviceId", value: deviceId);
  }
  return deviceId;
}

Future<String> maybeGetUserName({FlutterSecureStorage? storage}) async {
  final localStorage = storage ?? const FlutterSecureStorage();
  String? userName = await localStorage.read(key: "userName");

  return userName ?? '';
}

// [MODIFIED] Refactored to use ApiService for idiomatic JSON handling and error management
Future<void> maybeUpdateDeviceToken(
  String deviceId,
  String token, {
  ApiService? apiService,
}) async {
  debugPrint("Updating device token for: $deviceId");

  final service = apiService ?? ApiService();
  try {
    await service.post('/api/v1/device-token', {
      "device_id": deviceId,
      "device_token": token,
    });
  } catch (e) {
    debugPrint("Failed to update device token: $e");
  }
}

Future<void> getAndMonitorDeviceToken() async {
  final localStorage = FlutterSecureStorage();
  // Request notification permissions
  print("Requesting notification permissions...");
  NotificationSettings settings = await FirebaseMessaging.instance
      .requestPermission(alert: true, badge: true, sound: true);

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    try {
      // On iOS, ensure the APNS token is available before getting the FCM token
      String? apnsToken = await FirebaseMessaging.instance.getAPNSToken();
      if (apnsToken == null) {
        print('APNS token is not available yet.');
        return;
      }

      // Check if token has expired (older than 30 days)
      String? lastRefreshStr = await localStorage.read(key: "token_last_refresh_date");
      bool isExpired = true;
      if (lastRefreshStr != null) {
        DateTime lastRefresh = DateTime.parse(lastRefreshStr);
        if (DateTime.now().difference(lastRefresh).inDays < 30) {
          isExpired = false;
        }
      }

      if (isExpired) {
        debugPrint('FCM Token is considered expired or missing. Deleting old token...');
        await FirebaseMessaging.instance.deleteToken();
        debugPrint('Deleting Firebase Installation ID to completely reset token mapping...');
        await FirebaseInstallations.instance.delete();
        debugPrint('FCM Token and Installation ID deleted. Waiting 1 second before fetching a new one...');
        await Future.delayed(const Duration(seconds: 1));
      }

      // Get the initial device token
      String? token = await FirebaseMessaging.instance.getToken();
      debugPrint('FCM Token fetched: $token');
      
      if (isExpired && token != null) {
         await localStorage.write(key: "token_last_refresh_date", value: DateTime.now().toIso8601String());
      }
      var deviceId = await localStorage.read(key: "deviceId");

      if ((token != null) && (deviceId != null)) {
        maybeUpdateDeviceToken(deviceId, token); // [FIXED] Ensuring non-null
        // You can send this token to your backend or save it locally
      } else {
        debugPrint('Failed to get initial FCM Token.');
      }

      // Listen for token refreshes
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        debugPrint('FCM Token refreshed: $newToken');
        if (deviceId != null) {
          maybeUpdateDeviceToken(deviceId, newToken);
        }
      });
    } catch (e) {
      print('An error occurred while getting the FCM token: $e');
    }
  } else {
    print('User denied notification permissions.');
  }
}
