import 'package:flutter/material.dart';
import 'package:monitor/config/mqtt/mqtt_client_service.dart';


class ConnectionStatusWidget extends StatelessWidget {
  final MqttConnectionState connectionState;

  const ConnectionStatusWidget({super.key, required this.connectionState});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getConnectionIcon(),
            color: _getConnectionColor(),
            size: 20,
          ),
          const SizedBox(width: 4),
          Text(
            _getConnectionText(),
            style: TextStyle(
              color: _getConnectionColor(),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getConnectionIcon() {
    switch (connectionState) {
      case MqttConnectionState.connected:
        return Icons.wifi;
      case MqttConnectionState.connecting:
        return Icons.wifi_protected_setup;
      default:
        return Icons.wifi_off;
    }
  }

  Color _getConnectionColor() {
    switch (connectionState) {
      case MqttConnectionState.connected:
        return Colors.green;
      case MqttConnectionState.connecting:
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  String _getConnectionText() {
    switch (connectionState) {
      case MqttConnectionState.connected:
        return 'ONLINE';
      case MqttConnectionState.connecting:
        return 'CONNECTING';
      default:
        return 'OFFLINE';
    }
  }
}