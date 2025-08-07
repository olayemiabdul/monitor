// lib/data/repositories/sensor_repository.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart'; // Adjust path as necessary
import '../../core/network/network_model/sensor_model.dart'; // Contains SensorReading, SensorAlert, SensorConfiguration, AlertStatus, AlertPriority

class SensorRepository {
  final RestApiService _apiService;

  SensorRepository(this._apiService);

  /// Fetches a list of sensor readings.
  /// Allows optional filtering by sensor ID, time range, and limit.
  Future<List<SensorReading>> getSensorReadings({
    String? sensorId,
    DateTime? startTime,
    DateTime? endTime,
    int? limit,
  }) async {
    final response = await _apiService.getSensorReadings(
      sensorId: sensorId,
      startTime: startTime,
      endTime: endTime,
      limit: limit,
    );
    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw Exception(response.error ?? 'Failed to fetch sensor readings');
    }
  }

  /// Fetches a list of all sensor configurations.
  Future<List<SensorConfiguration>> getSensorConfigurations() async {
    final response = await _apiService.getSensorConfigurations();
    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw Exception(response.error ?? 'Failed to fetch sensor configurations');
    }
  }

  /// Updates a specific sensor's configuration.
  Future<SensorConfiguration> updateSensorConfiguration(
    String sensorId,
    Map<String, dynamic> config,
  ) async {
    final response = await _apiService.updateSensorConfiguration(sensorId, config);
    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw Exception(response.error ?? 'Failed to update sensor configuration');
    }
  }

  /// Fetches a list of sensor alerts.
  /// Allows optional filtering by status, priority, sensor ID, and limit.
  Future<List<SensorAlert>> getAlerts({
    AlertStatus? status,
    AlertPriority? priority,
    String? sensorId,
    int? limit,
  }) async {
    final response = await _apiService.getAlerts(
      status: status,
      priority: priority,
      sensorId: sensorId,
      limit: limit,
    );
    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw Exception(response.error ?? 'Failed to fetch alerts');
    }
  }

  /// Acknowledges a specific sensor alert.
  Future<SensorAlert> acknowledgeAlert(
    String alertId,
    String userId,
    String? notes,
  ) async {
    final response = await _apiService.acknowledgeAlert(alertId, userId, notes);
    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw Exception(response.error ?? 'Failed to acknowledge alert');
    }
  }

  /// Fetches the overall system status.
  Future<Map<String, dynamic>> getSystemStatus() async {
    final response = await _apiService.getSystemStatus();
    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw Exception(response.error ?? 'Failed to get system status');
    }
  }

  /// Triggers an emergency stop operation.
  Future<Map<String, dynamic>> triggerEmergencyStop(
    String reason,
    String userId,
  ) async {
    final response = await _apiService.triggerEmergencyStop(reason, userId);
    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw Exception(response.error ?? 'Failed to trigger emergency stop');
    }
  }

  /// Synchronizes offline data with the server.
  Future<Map<String, dynamic>> syncOfflineData(
    List<Map<String, dynamic>> offlineData,
  ) async {
    final response = await _apiService.syncOfflineData(offlineData);
    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw Exception(response.error ?? 'Failed to sync offline data');
    }
  }

  /// Exports historical sensor data.
  Future<String> exportHistoricalData({
    DateTime? startTime,
    DateTime? endTime,
    List<String>? sensorIds,
    String format = 'csv',
  }) async {
    final response = await _apiService.exportHistoricalData(
      startTime: startTime,
      endTime: endTime,
      sensorIds: sensorIds,
      format: format,
    );
    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw Exception(response.error ?? 'Failed to export historical data');
    }
  }

  /// Performs a health check on the API/system.
  Future<Map<String, dynamic>> healthCheck() async {
    final response = await _apiService.healthCheck();
    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw Exception(response.error ?? 'Health check failed');
    }
  }
}

// Riverpod provider for the SensorRepository
final sensorRepositoryProvider = Provider<SensorRepository>((ref) {
  final apiService = ref.watch(restApiServiceProvider);
  
  return SensorRepository(apiService);
});