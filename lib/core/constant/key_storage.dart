class StorageKeys {
  // Secure Storage Keys
  static const String authToken = 'auth_token';
  static const String refreshToken = 'refresh_token';
  static const String username = 'username';
  static const String password = 'password';

  // Shared Preferences Keys
  static const String isFirstRun = 'is_first_run';
  static const String themeMode = 'theme_mode';
  static const String lastSyncTime = 'last_sync_time';
  static const String cachedUser = 'cached_user';
  static const String tokenExpiresAt = 'token_expires_at';

  // Cache Keys
  static const String cachedSensors = 'cached_sensors';
  static const String cachedAlerts = 'cached_alerts';
  static const String cachedDashboard = 'cached_dashboard';
  // MQTT Keys
  static const String mqttConfig = 'mqtt_config';
  static const String mqttLastConnection = 'mqtt_last_connection';
  static const String mqttLastMessage = 'mqtt_last_message';
  static const String mqttLastError = 'mqtt_last_error';
  static const String mqttLastReconnectAttempt = 'mqtt_last_reconnect_attempt';
  static const String mqttLastWillMessage = 'mqtt_last_will_message';
  static const String mqttLastWillTopic = 'mqtt_last_will_topic';
  // FCM Keys
  static const String fcmTokenKey = 'fcm_token';
  static const String userIdKey = 'user_id';
  static const String mqttConfigKey = 'mqtt_config';

   //  offline data management
  static const String offlineConfigurations = 'offline_configurations';
  static const String pendingSyncData = 'pending_sync_data';
  static const String lastSyncTimestamp = 'last_sync_timestamp';
  static const String offlineDataCounter = 'offline_data_counter';
}
