import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
part 'alert_storage.g.dart';

abstract class AlertStorage {
  Future<void> saveAlert(SensorAlert alert);
  Future<void> updateAlert(SensorAlert alert);
  Future<List<SensorAlert>> getAlerts({
    DateTime? startDate,
    DateTime? endDate,
    AlertStatus? status,
    AlertPriority? priority,
    String? sensorId,
  });
}

class SharedPrefsAlertStorage implements AlertStorage {
  static const _alertsKey = 'sensor_alerts';

  Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  Future<List<SensorAlert>> _loadAllAlerts() async {
    final prefs = await _prefs;
    final alertStrings = prefs.getStringList(_alertsKey) ?? [];
    return alertStrings
        .map((s) => SensorAlert.fromJson(jsonDecode(s)))
        .toList();
  }

  Future<void> _saveAllAlerts(List<SensorAlert> alerts) async {
    final prefs = await _prefs;
    final jsonList = alerts.map((a) => jsonEncode(a.toJson())).toList();
    await prefs.setStringList(_alertsKey, jsonList);
  }

  @override
  Future<void> saveAlert(SensorAlert alert) async {
    final alerts = await _loadAllAlerts();
    alerts.add(alert);
    await _saveAllAlerts(alerts);
  }

  @override
  Future<void> updateAlert(SensorAlert updatedAlert) async {
    final alerts = await _loadAllAlerts();
    final index = alerts.indexWhere((a) => a.id == updatedAlert.id);
    if (index != -1) {
      alerts[index] = updatedAlert;
      await _saveAllAlerts(alerts);
    }
  }

  @override
  Future<List<SensorAlert>> getAlerts({
    DateTime? startDate,
    DateTime? endDate,
    AlertStatus? status,
    AlertPriority? priority,
    String? sensorId,
  }) async {
    final alerts = await _loadAllAlerts();
    return alerts.where((a) {
      final withinStart = startDate == null || a.timestamp.isAfter(startDate);
      final withinEnd = endDate == null || a.timestamp.isBefore(endDate);
      final matchesStatus = status == null || a.status == status;
      final matchesPriority = priority == null || a.priority == priority;
      final matchesSensor = sensorId == null || a.sensorId == sensorId;
      return withinStart &&
          withinEnd &&
          matchesStatus &&
          matchesPriority &&
          matchesSensor;
    }).toList();
  }
}

@riverpod
AlertStorage alertStorageProvider(Ref ref) {
  return SharedPrefsAlertStorage();
}
