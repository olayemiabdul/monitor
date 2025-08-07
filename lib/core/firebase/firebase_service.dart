import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

class FirebaseService {
  static Future<void> initialize() async {
    await Firebase.initializeApp();
    
    // Configure Crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    
    // Configure firebase cloud messaging
    await _setupFCM();
  }
  
  static Future<void> _setupFCM() async {
    final messaging = FirebaseMessaging.instance;
    
    // Request permissions
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      criticalAlert: true,
    );
    
    // Get firebase cloud messaging token
    final token = await messaging.getToken();
    print('FCM Token: $token');
  }
}