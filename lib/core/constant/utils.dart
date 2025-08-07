import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';

Color _getAlertCardColor(AlertPriority priority) {
  switch (priority) {
    case AlertPriority.emergency:
      return Colors.red.shade800;
    case AlertPriority.critical:
      return Colors.red.shade600;
    case AlertPriority.high:
      return Colors.orange;
    default:
      return Colors.blue;
  }
}

IconData _getAlertIcon(AlertPriority priority) {
  switch (priority) {
    case AlertPriority.emergency:
      return Icons.emergency;
    case AlertPriority.critical:
      return Icons.warning;
    case AlertPriority.high:
      return Icons.priority_high;
    default:
      return Icons.info;
  }
}