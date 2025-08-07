import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';
import 'package:monitor/core/provider/provider.dart';
import 'package:monitor/core/storage/secure_storage.dart';
import 'package:monitor/reusable/widget/notification_widget.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_service.g.dart';

// Background message handler
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling background message: ${message.messageId}');
  
  // Handle emergency alerts even when app is closed
  if (message.data['priority'] == 'emergency') {
    await _showEmergencyNotification(message);
  }
}

Future<void> _showEmergencyNotification(RemoteMessage message) async {
  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  
  const androidInitializationSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initializationSettings = InitializationSettings(android: androidInitializationSettings);
  
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  
  const androidNotificationDetails = AndroidNotificationDetails(
    'emergency_alerts',
    'Emergency Alerts',
    channelDescription: 'Critical emergency notifications',
    importance: Importance.max,
    priority: Priority.high,
    ongoing: true,
    autoCancel: false,
    fullScreenIntent: true,
    category: AndroidNotificationCategory.alarm,
  );
  
  const notificationDetails = NotificationDetails(android: androidNotificationDetails);
  
  await flutterLocalNotificationsPlugin.show(
    999, // Emergency notification ID
    message.notification?.title ?? 'Emergency Alert',
    message.notification?.body ?? 'Critical system alert',
    notificationDetails,
  );
}

class NotificationService {
  final FirebaseMessaging _firebaseMessaging;
  final FlutterLocalNotificationsPlugin _localNotifications;
  final SecureStorage _secureStorage;
  
  final StreamController<RemoteMessage> _messageController = StreamController<RemoteMessage>.broadcast();
  final StreamController<String> _tokenController = StreamController<String>.broadcast();
  
  bool _isInitialized = false;
  String? _fcmToken;

  NotificationService(
    this._firebaseMessaging,
    this._localNotifications,
    this._secureStorage,
  );

  Stream<RemoteMessage> get messageStream => _messageController.stream;
  Stream<String> get tokenStream => _tokenController.stream;
  String? get fcmToken => _fcmToken;

  Future<void> initialize() async {
  if (_isInitialized) return;
  
  print('🚀 Initializing NotificationService...');

  try {
    await _initializeLocalNotifications();
    print('✅ Local notifications setup completed');
  } catch (e) {
    print('❌ Local notifications setup failed: $e');
  }

  try {
    await _initializeFirebaseMessaging();
    print('✅ Firebase messaging setup completed');
  } catch (e) {
    print('❌ Firebase messaging setup failed: $e');
  }

  try {
    await _setupNotificationChannels();
    print('✅ Notification channels setup completed');
  } catch (e) {
    print('❌ Notification channels setup failed: $e');
  }
  
  _isInitialized = true;
  print('✅ NotificationService initialization completed');
}
Future<void> _initializeLocalNotifications() async {
print('📱 Initializing local notifications (simple mode)...');
  
  try {
    const androidInitializationSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInitializationSettings = DarwinInitializationSettings(
      requestAlertPermission: false, // Don't request permissions during init
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    
    const initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    final initialized = await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    if (initialized == true) {
      print('✅ Local notifications initialized successfully (simple mode)');
    } else {
      print('⚠️ Local notifications initialization returned false/null');
    }
    
    // Handle permissions separately and safely
    await _handleAndroidPermissions();
    
  } catch (e) {
    print('❌ Error initializing local notifications: $e');
    // Don't rethrow - continue with initialization
  }
}
Future<void> _handleAndroidPermissions() async {
  if (!Platform.isAndroid) return;
  
  try {
    print('📱 Checking notification permissions...');
    
    // Check current permission status
    final status = await Permission.notification.status;
    print('📱 Current notification permission status: $status');
    
    if (status.isDenied) {
      print('📱 Requesting notification permission...');
      final result = await Permission.notification.request();
      print('📱 Permission request result: $result');
      
      if (result.isGranted) {
        print('✅ Notification permission granted');
      } else if (result.isDenied) {
        print('❌ Notification permission denied');
      } else if (result.isPermanentlyDenied) {
        print('❌ Notification permission permanently denied');
        // Optionally show dialog to open settings
      }
    } else if (status.isGranted) {
      print('✅ Notification permission already granted');
    } else if (status.isPermanentlyDenied) {
      print('❌ Notification permission permanently denied');
    }
    
  } catch (e) {
    print('⚠️ Error handling notification permissions: $e');
    // Continue without failing
  }
}


Future<void> _initializeFirebaseMessaging() async {
  print('🔥 Initializing Firebase Messaging...');
  
  try {
    // Request permission with proper error handling
    NotificationSettings? settings;
    try {
      settings = await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: true,
        provisional: false,
        sound: true,
      );
      print('📱 Firebase permission status: ${settings.authorizationStatus}');
    } catch (e) {
      print('⚠️ Error requesting Firebase permissions: $e');
      // Continue with initialization even if permission request fails
    }

    // Get FCM token with error handling
    try {
      _fcmToken = await _firebaseMessaging.getToken();
      if (_fcmToken != null) {
        await _secureStorage.storeAuthToken(_fcmToken!);
        _tokenController.add(_fcmToken!);
        print('🔑 FCM Token obtained: ${_fcmToken!.substring(0, 20)}...');
      } else {
        print('⚠️ FCM token is null');
      }
    } catch (e) {
      print('⚠️ Error getting FCM token: $e');
    }

    // Set up message listeners with error handling
    try {
      // Listen for token refresh
      _firebaseMessaging.onTokenRefresh.listen((token) {
        _fcmToken = token;
        _secureStorage.storeAuthToken(token);
        print('🔄 FCM Token refreshed');
        _tokenController.add(token);
      });

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('📨 Received foreground message: ${message.messageId}');
        _handleForegroundMessage(message);
        _messageController.add(message);
      });

      // Handle messages when app is opened from notification
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('📱 App opened from notification: ${message.messageId}');
        _handleNotificationTap(message);
        _messageController.add(message);
      });

      // Check for initial message
      final initialMessage = await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        print('🚀 App opened from terminated state: ${initialMessage.messageId}');
        _handleNotificationTap(initialMessage);
      }

      // Set background message handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      
    } catch (e) {
      print('⚠️ Error setting up Firebase message listeners: $e');
    }
    
    print('✅ Firebase Messaging initialization completed');
  } catch (e) {
    print('❌ Firebase Messaging initialization failed: $e');
    // Don't rethrow - allow app to continue
  }
}
Future<void> requestPermissions() async {
  print('📱 Requesting permissions after initialization...');
  
  try {
    // Firebase permissions
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: true,
      provisional: false,
      sound: true,
    );
    print('📱 Firebase permission status: ${settings.authorizationStatus}');
    
  } catch (e) {
    print('⚠️ Error requesting Firebase permissions later: $e');
  }
}

  Future<void> _setupNotificationChannels() async {
    if (Platform.isAndroid) {
      // Emergency alerts channel
      const emergencyChannel = AndroidNotificationChannel(
        'emergency_alerts',
        'Emergency Alerts',
        description: 'Critical emergency notifications that require immediate attention',
        importance: Importance.max,
        enableVibration: true,
        enableLights: true,
        ledColor: Colors.red,
        showBadge: true,
        playSound: true,
      );

      // Critical alerts channel
      const criticalChannel = AndroidNotificationChannel(
        'critical_alerts',
        'Critical Alerts',
        description: 'High-priority alerts that require prompt attention',
        importance: Importance.high,
        enableVibration: true,
        enableLights: true,
        ledColor: Colors.orange,
        showBadge: true,
        playSound: true,
      );

      // General alerts channel
      const generalChannel = AndroidNotificationChannel(
        'general_alerts',
        'General Alerts',
        description: 'Standard system alerts and notifications',
        importance: Importance.defaultImportance,
        enableVibration: true,
        enableLights: true,
        ledColor: Colors.blue,
        showBadge: true,
        playSound: true,
      );

      // System notifications channel
      const systemChannel = AndroidNotificationChannel(
        'system_notifications',
        'System Notifications',
        description: 'System status and informational messages',
        importance: Importance.low,
        enableVibration: false,
        enableLights: false,
        showBadge: false,
        playSound: false,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(emergencyChannel);
      
      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(criticalChannel);
      
      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(generalChannel);
      
      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(systemChannel);
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final priority = _getAlertPriority(message.data['priority']);
    
    // Show local notification for foreground messages
    await _showLocalNotification(
      title: message.notification?.title ?? 'Alert',
      body: message.notification?.body ?? '',
      priority: priority,
      data: message.data['data'] != null
          ? Map<String, String>.from(message.data['data'])
          : {}  ,
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    // Handle notification tap - navigate to appropriate screen
    final alertId = message.data['alert_id'];
    final sensorId = message.data['sensor_id'];
    
    if (alertId != null) {
      // Navigate to alert details
      print('Navigate to alert: $alertId');
    } else if (sensorId != null) {
      // Navigate to sensor details
      print('Navigate to sensor: $sensorId');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    print('Local notification tapped: ${response.payload}');
    
    if (response.payload != null) {
      try {
        final data = jsonDecode(response.payload!);
        final alertId = data['alert_id'];
        final sensorId = data['sensor_id'];
        
        if (alertId != null) {
          print('Navigate to alert: $alertId');
        } else if (sensorId != null) {
          print('Navigate to sensor: $sensorId');
        }
      } catch (e) {
        print('Error parsing notification payload: $e');
      }
    }
  }

  Future<void> showAlert({
  required String title,
  required String body,
  required AlertPriority priority,
  Map<String, String>? data,
}) async {
  print('🚨 Showing alert: $title - $body (Priority: ${priority.name})');
  
  try {
    await _showLocalNotification(
      title: title,
      body: body,
      priority: priority,
      data: data ?? {},
    );
    print('✅ Alert notification shown successfully');
  } catch (e) {
    print('❌ Error showing alert notification: $e');
    
    // Fallback: try to show a basic notification
    try {
      await _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'fallback_channel',
            'Fallback Notifications',
            channelDescription: 'Fallback notification channel',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
      print('✅ Fallback notification shown');
    } catch (fallbackError) {
      print('❌ Fallback notification also failed: $fallbackError');
    }
  }
}

// Test method to verify notifications work
Future<void> testNotification() async {
  print('🧪 Testing notification system...');
  
  try {
    await showAlert(
      title: 'Test Alert',
      body: 'This is a test notification to verify the system is working.',
      priority: AlertPriority.high,
      data: {'test': 'true'},
    );
    print('✅ Test notification sent');
  } catch (e) {
    print('❌ Test notification failed: $e');
  }
}

  Future<void> showNotification({
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    await _showLocalNotification(
      title: title,
      body: body,
      priority: AlertPriority.medium,
      data: data ?? {},
    );
  }

  Future<void> _showLocalNotification({
    required String title,
    required String body,
    required AlertPriority priority,
    required Map<String, String> data,
  }) async {
    final notificationDetails = _getNotificationDetails(priority);
    final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    await _localNotifications.show(
      id,
      title,
      body,
      notificationDetails,
      payload: jsonEncode(data),
    );
  }

  NotificationDetails _getNotificationDetails(AlertPriority priority) {
    String channelId;
    AndroidNotificationDetails androidDetails;

    switch (priority) {
      case AlertPriority.emergency:
        channelId = 'emergency_alerts';
        androidDetails = AndroidNotificationDetails(
          channelId,
          'Emergency Alerts',
          channelDescription: 'Critical emergency notifications',
          importance: Importance.max,
          priority: Priority.high,
          ongoing: true,
          autoCancel: false,
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
          color: Colors.red,
          ledColor: Colors.red,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 1000, 500, 1000, 500, 1000]),
        );
        break;

      case AlertPriority.critical:
        channelId = 'critical_alerts';
        androidDetails = AndroidNotificationDetails(
          channelId,
          'Critical Alerts',
          channelDescription: 'High-priority alerts',
          importance: Importance.high,
          priority: Priority.high,
          color: Colors.orange,
          ledColor: Colors.orange,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 500, 250, 500]),
        );
        break;

      case AlertPriority.high:
        channelId = 'general_alerts';
        androidDetails = AndroidNotificationDetails(
          channelId,
          'General Alerts',
          channelDescription: 'Standard alerts',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          color: Colors.blue,
          ledColor: Colors.blue,
          enableVibration: true,
        );
        break;

      case AlertPriority.medium:
      case AlertPriority.low:
        channelId = 'system_notifications';
        androidDetails = AndroidNotificationDetails(
          channelId,
          'System Notifications',
          channelDescription: 'System notifications',
          importance: Importance.low,
          priority: Priority.low,
          enableVibration: false,
        );
        break;
    }

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.critical,
    );

    return NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
  }

  AlertPriority _getAlertPriority(String? priorityString) {
    if (priorityString == null) return AlertPriority.medium;
    
    return AlertPriority.values.firstWhere(
      (p) => p.name == priorityString,
      orElse: () => AlertPriority.medium,
    );
  }

Future<void> showInAppNotification({
  required BuildContext context,
  required String title,
  required String message,
  required AlertPriority priority,
  VoidCallback? onTap,
}) async {
  final overlay = Overlay.of(context);
  final overlayEntry = OverlayEntry(
    builder: (context) => InAppNotificationWidget(
      title: title,
      message: message,
      priority: priority,
      onTap: onTap,
      onDismiss: () => {}, // Will be set below
    ),
  );

  // Set the dismiss callback
  overlayEntry.addListener(() {
    overlayEntry.remove();
  });

  overlay.insert(overlayEntry);

  // Auto-dismiss after some time
  Timer(
    Duration(seconds: priority == AlertPriority.emergency ? 10 : 5),
    () {
      if (overlayEntry.mounted) {
        overlayEntry.remove();
      }
    },
  );
}

  Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
    print('Subscribed to topic: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
    print('Unsubscribed from topic: $topic');
  }

  Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  Future<void> cancelNotification(int id) async {
    await _localNotifications.cancel(id);
  }

  void dispose() {
    _messageController.close();
    _tokenController.close();
  }
}

@riverpod
NotificationService notificationService(Ref ref) {
  final firebaseMessaging = FirebaseMessaging.instance;
  final localNotifications = FlutterLocalNotificationsPlugin();
  final secureStorage = ref.watch(secureStorageProvider);
  
  final service = NotificationService(
    firebaseMessaging,
    localNotifications,
    secureStorage,
  );
  
  ref.onDispose(() {
    service.dispose();
  });
  
  return service;
}