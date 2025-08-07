import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/app/app.dart';
import 'package:monitor/app/app_initializer.dart';
import 'package:monitor/core/firebase/firebase_service.dart';
import 'package:monitor/core/logging/error_logger.dart';
import 'package:monitor/core/storage/local_storage.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize core services
  await FirebaseService.initialize();

  if (kDebugMode) {
    await FirebaseMessaging.instance.setAutoInitEnabled(true);
  }

  await LocalStorage.init();
  AppLogger().init();

  final container = ProviderContainer();
  await AppInitializer.initialize(container);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const GasPlantMonitorApp(),
    ),
  );
}
