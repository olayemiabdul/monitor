import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monitor/config/mqtt/mqtt_client_service.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';
import 'package:monitor/core/provider/provider.dart';

import 'package:monitor/core/security/permission_widget.dart';
import 'package:monitor/features/auth/firebase_auth_provider.dart';
import 'package:monitor/features/auth/user.dart';

class AlertsPage extends ConsumerStatefulWidget {
  const AlertsPage({super.key});

  @override
  ConsumerState<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends ConsumerState<AlertsPage> {
  final List<SensorAlert> _allAlerts = [];
  StreamSubscription<SensorAlert>? _alertStreamSubscription;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAlertStream();
    });
  }

  void _initializeAlertStream() async {
    if (_isInitialized) {
      _alertStreamSubscription?.cancel();
    }
    
    try {
      print('🚨 Initializing alerts page...');
      final gasMonitorService = ref.read(gasMonitorServiceProvider);
      
      // Wait a moment for the service to be fully ready
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Clear and reload all alerts
      if (mounted) {
        setState(() {
          _allAlerts.clear();
          // Get all existing active alerts from the service
          _allAlerts.addAll(gasMonitorService.activeAlerts);
          print('🚨 Loaded ${_allAlerts.length} existing alerts');
        });
      }
      
      // Listen to new alerts from the stream
      _alertStreamSubscription = gasMonitorService.alertStream.listen(
        (newAlert) {
          print('🚨 New alert received in AlertsPage: ${newAlert.message}');
          if (mounted) {
            setState(() {
              // Check if alert already exists (avoid duplicates)
              final existingIndex = _allAlerts.indexWhere((alert) => alert.id == newAlert.id);
              if (existingIndex == -1) {
                // Add new alert to the beginning of the list (most recent first)
                _allAlerts.insert(0, newAlert);
                print('🚨 Alert added to list. Total alerts: ${_allAlerts.length}');
              } else {
                // Update existing alert
                _allAlerts[existingIndex] = newAlert;
                print('🚨 Alert updated in list');
              }
              
              // Limit the list to prevent memory issues
              if (_allAlerts.length > 100) {
                _allAlerts.removeRange(100, _allAlerts.length);
              }
            });
            
            // Show a brief indication that a new alert arrived
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(
                      _getIconForPriority(newAlert.priority),
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('New ${newAlert.priority.name} alert: ${newAlert.sensorName}'),
                    ),
                  ],
                ),
                backgroundColor: _getPriorityColor(newAlert.priority),
                duration: const Duration(seconds: 3),
                action: SnackBarAction(
                  label: 'VIEW',
                  textColor: Colors.white,
                  onPressed: () {
                    // Scroll to the top where the new alert is
                  },
                ),
              ),
            );
          }
        },
        onError: (error) {
          print('❌ Error listening to alert stream: $error');
        },
      );
      
      _isInitialized = true;
      print('✅ Alerts page initialized with ${_allAlerts.length} alerts');
      
    } catch (e) {
      print('❌ Error initializing alert stream: $e');
    }
  }

  // Add method to manually refresh alerts
  Future<void> _refreshAlerts() async {
    print('🔄 Manually refreshing alerts...');
    final gasMonitorService = ref.read(gasMonitorServiceProvider);
    
    if (mounted) {
      setState(() {
        _allAlerts.clear();
        _allAlerts.addAll(gasMonitorService.activeAlerts);
      });
    }
    
    print('🔄 Refreshed. Now showing ${_allAlerts.length} alerts');
  }
  @override
  void dispose() {
    _alertStreamSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(firebaseAuthNotifierProvider);
    final gasMonitorService = ref.watch(gasMonitorServiceProvider);
    final mqttConnectionState = ref.watch(mqttClientServiceProvider).connectionState;

    return Scaffold(
       appBar: AppBar(
        title: Text('Gas Leak Alerts (${_allAlerts.length})'), // Show count in title
        leading: BackButton(
          onPressed: () => context.go('/dashboard'),
        ),
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        actions: [
          // Debug info button
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Debug Info'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Alerts in page: ${_allAlerts.length}'),
                      Text('Alerts in service: ${gasMonitorService.activeAlerts.length}'),
                      Text('MQTT connected: ${mqttConnectionState == MqttConnectionState.connected}'),
                      Text('Monitoring: ${gasMonitorService.isMonitoring}'),
                      Text('Stream initialized: $_isInitialized'),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
          // Connection status indicator
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: Icon(
              mqttConnectionState == MqttConnectionState.connected
                  ? Icons.wifi
                  : Icons.wifi_off,
              color: mqttConnectionState == MqttConnectionState.connected
                  ? Colors.white
                  : Colors.white70,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await _refreshAlerts();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Alerts refreshed - ${_allAlerts.length} alerts loaded'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.science),
            onPressed: () {
              // Trigger test alert for demonstration
              gasMonitorService.publishTestData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Test data sent - new alerts may appear'),
                  duration: Duration(seconds: 3),
                ),
              );
            },
          ),
        ],
      ),
      body: 
    Column(
        children: [
          // Status bar showing connection and monitoring status
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: mqttConnectionState == MqttConnectionState.connected
                ? (gasMonitorService.isMonitoring ? Colors.green : Colors.orange)
                : Colors.red,
            child: Row(
              children: [
                Icon(
                  mqttConnectionState == MqttConnectionState.connected
                      ? (gasMonitorService.isMonitoring ? Icons.check_circle : Icons.hourglass_empty)
                      : Icons.error,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  mqttConnectionState == MqttConnectionState.connected
                      ? (gasMonitorService.isMonitoring ? 'Live Monitoring Active' : 'Connected - Starting Monitor')
                      : 'Disconnected - ${mqttConnectionState.name}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_allAlerts.length} alerts (${gasMonitorService.activeAlerts.length} in service)',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          
          // Alert count summary
          if (_allAlerts.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              color: Colors.grey[200],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildAlertCountChip('Emergency', _allAlerts.where((a) => a.priority == AlertPriority.emergency).length, Colors.red[800]!),
                  _buildAlertCountChip('Critical', _allAlerts.where((a) => a.priority == AlertPriority.critical).length, Colors.red),
                  _buildAlertCountChip('High', _allAlerts.where((a) => a.priority == AlertPriority.high).length, Colors.orange),
                  _buildAlertCountChip('Other', _allAlerts.where((a) => a.priority.index < AlertPriority.high.index).length, Colors.blue),
                ],
              ),
            ),
          
          // Alert list
          Expanded(
            child: authState.when(
              data: (user) => RefreshIndicator(
                onRefresh: _refreshAlerts,
                child: _allAlerts.isEmpty
                    ? _buildEmptyState()
                    : AlertListWidget(
                        alerts: _allAlerts,
                        onAcknowledge: (alertId) {
                          final success = gasMonitorService.acknowledgeAlert(
                            alertId,
                            authState.value?.email ?? 'unknown_user',
                          );
                          if (success) {
                            // Update the local list
                            setState(() {
                              final index = _allAlerts.indexWhere((a) => a.id == alertId);
                              if (index != -1) {
                                _allAlerts[index] = SensorAlert(
                                  id: _allAlerts[index].id,
                                  sensorId: _allAlerts[index].sensorId,
                                  sensorName: _allAlerts[index].sensorName,
                                  type: _allAlerts[index].type,
                                  priority: _allAlerts[index].priority,
                                  message: _allAlerts[index].message,
                                  triggerValue: _allAlerts[index].triggerValue,
                                  thresholdValue: _allAlerts[index].thresholdValue,
                                  unit: _allAlerts[index].unit,
                                  timestamp: _allAlerts[index].timestamp,
                                  status: AlertStatus.acknowledged,
                                );
                              }
                            });
                          }
                        },
                      ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.refresh(firebaseAuthNotifierProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Force refresh FAB
          FloatingActionButton(
            heroTag: "refresh",
            mini: true,
            onPressed: () async {
              await _refreshAlerts();
              _initializeAlertStream(); // Re-initialize stream
            },
            backgroundColor: Colors.blue,
            child: const Icon(Icons.refresh, color: Colors.white),
          ),
          const SizedBox(height: 8),
          // Clear acknowledged alerts FAB
          FloatingActionButton(
            heroTag: "clear",
            onPressed: () {
              setState(() {
                _allAlerts.removeWhere((alert) => alert.status == AlertStatus.acknowledged);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Acknowledged alerts cleared. ${_allAlerts.length} alerts remaining.'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            backgroundColor: Colors.red.shade700,
            child: const Icon(Icons.clear_all, color: Colors.white),
          ),
        ],
      ),
    );
  }

  IconData _getIconForPriority(AlertPriority priority) {
    switch (priority) {
      case AlertPriority.emergency:
        return Icons.local_fire_department;
      case AlertPriority.critical:
        return Icons.warning;
      case AlertPriority.high:
        return Icons.error_outline;
      default:
        return Icons.info_outline;
    }
  }

  Color _getPriorityColor(AlertPriority priority) {
    switch (priority) {
      case AlertPriority.emergency:
        return Colors.red[800]!;
      case AlertPriority.critical:
        return Colors.red;
      case AlertPriority.high:
        return Colors.orange;
      case AlertPriority.medium:
        return Colors.yellow[700]!;
      case AlertPriority.low:
        return Colors.blue;
    }
  }
  
 Widget _buildAlertCountChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '$label: $count',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 64,
            color: Colors.green,
          ),
          const SizedBox(height: 16),
          const Text(
            'No active alerts',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'All systems operating normally',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              await _refreshAlerts();
              _initializeAlertStream();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh Alerts'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () {
              final gasMonitorService = ref.read(gasMonitorServiceProvider);
              gasMonitorService.publishTestData();
            },
            icon: const Icon(Icons.science),
            label: const Text('Generate Test Alert'),
          ),
        ],
      ),
    );
  }
}

// Enhanced AlertListWidget with better real-time handling
class AlertListWidget extends StatelessWidget {
  final List<SensorAlert> alerts;
  final Function(String) onAcknowledge;

  const AlertListWidget({
    super.key,
    required this.alerts,
    required this.onAcknowledge,
  });

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 64,
              color: Colors.green,
            ),
            SizedBox(height: 16),
            Text(
              'No active alerts',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'All systems operating normally',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        final alert = alerts[index];
        final isAcknowledged = alert.status == AlertStatus.acknowledged;
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          elevation: isAcknowledged ? 1 : 4,
          child: PermissionWidget(
            permission: Permission.acknowledgeAlerts,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              child: ListTile(
                leading: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildPriorityIcon(alert.priority),
                    if (index == 0 && !isAcknowledged) // Show "NEW" for the first unacknowledged alert
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'NEW',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                title: Text(
                  alert.message,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isAcknowledged ? Colors.grey : null,
                    decoration: isAcknowledged ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${alert.sensorName} • ${alert.sensorId}',
                      style: TextStyle(
                        color: isAcknowledged ? Colors.grey : null,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          _formatTime(alert.timestamp),
                          style: TextStyle(
                            color: isAcknowledged ? Colors.grey : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getPriorityColor(alert.priority).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${alert.triggerValue.toStringAsFixed(1)}% LEL',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _getPriorityColor(alert.priority),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (isAcknowledged)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, size: 12, color: Colors.green),
                            const SizedBox(width: 4),
                            Text(
                              'Acknowledged',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green[700],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                trailing: isAcknowledged
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : IconButton(
                        icon: const Icon(Icons.check),
                        onPressed: () => onAcknowledge(alert.id),
                        tooltip: 'Acknowledge Alert',
                      ),
                tileColor: isAcknowledged 
                    ? Colors.grey[100] 
                    : _getPriorityColor(alert.priority).withOpacity(0.1),
                onTap: () {
                  // Show alert details dialog
                  _showAlertDetails(context, alert);
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAlertDetails(BuildContext context, SensorAlert alert) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            _buildPriorityIcon(alert.priority),
            const SizedBox(width: 8),
            Expanded(child: Text(alert.sensorName)),
          ],
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Alert ID: ${alert.id}'),
            const SizedBox(height: 8),
            Text('Message: ${alert.message}'),
            const SizedBox(height: 8),
            Text('Sensor: ${alert.sensorId}'),
            const SizedBox(height: 8),
            Text('Priority: ${alert.priority.name.toUpperCase()}'),
            const SizedBox(height: 8),
            Text('Trigger Value: ${alert.triggerValue.toStringAsFixed(2)} ${alert.unit}'),
            const SizedBox(height: 8),
            Text('Threshold: ${alert.thresholdValue.toStringAsFixed(2)} ${alert.unit}'),
            const SizedBox(height: 8),
            Text('Time: ${_formatDateTime(alert.timestamp)}'),
            const SizedBox(height: 8),
            Text('Status: ${alert.status.name.toUpperCase()}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          if (alert.status != AlertStatus.acknowledged)
            ElevatedButton(
              onPressed: () {
                onAcknowledge(alert.id);
                Navigator.of(context).pop();
              },
              child: const Text('Acknowledge'),
            ),
        ],
      ),
    );
  }

  Widget _buildPriorityIcon(AlertPriority priority) {
    IconData icon;
    Color color = _getPriorityColor(priority);

    switch (priority) {
      case AlertPriority.emergency:
        icon = Icons.local_fire_department;
        break;
      case AlertPriority.critical:
        icon = Icons.warning;
        break;
      case AlertPriority.high:
        icon = Icons.error_outline;
        break;
      default:
        icon = Icons.info_outline;
    }

    return Icon(icon, color: color, size: 24);
  }

  Color _getPriorityColor(AlertPriority priority) {
    switch (priority) {
      case AlertPriority.emergency:
        return Colors.red[800]!;
      case AlertPriority.critical:
        return Colors.red;
      case AlertPriority.high:
        return Colors.orange;
      case AlertPriority.medium:
        return Colors.yellow[700]!;
      case AlertPriority.low:
        return Colors.blue;
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _formatDateTime(DateTime time) {
    return '${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}/${time.year} ${_formatTime(time)}';
  }
}



// class AlertsPage extends ConsumerWidget {
//   const AlertsPage({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final authState = ref.watch(firebaseAuthNotifierProvider);
//      final gasMonitorService = ref.watch(gasMonitorServiceProvider);
//   final mqttConnectionState = ref
//       .watch(mqttClientServiceProvider)
//       .connectionState;

//     return Scaffold(
//       appBar: AppBar(
//         title: Center(child: const Text('Gas Leak Alerts')),
//          leading: BackButton(
//           onPressed: () => context.go('/dashboard'),
//           ),
//         backgroundColor: Colors.red.shade700,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: () {
//               // TODO: Refresh alerts
//             },
//           ),
//         ],
//       ),
//       body: authState.when(
//         data: (user) => AlertListWidget(alerts:gasMonitorService.activeAlerts, onAcknowledge: (alertId)=>gasMonitorService.acknowledgeAlert(alertId, authState.value!.email),),
//         loading: () => const Center(child: CircularProgressIndicator()),
//         error: (error, _) => Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Icon(Icons.error, size: 64, color: Colors.red),
//               const SizedBox(height: 16),
//               Text('Error: $error'),
//               const SizedBox(height: 16),
//               ElevatedButton(
//                 onPressed: () => ref.refresh(firebaseAuthNotifierProvider),
//                 child: const Text('Retry'),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildAlertsView(BuildContext context, User? user) {
//     if (user == null) {
//       return const Center(child: Text('Please log in to view alerts'));
//     }

//     return Column(
//       children: [
//         // Alert Summary Cards
//         Container(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             children: [
//               Expanded(
//                 child: _buildAlertSummaryCard(
//                   'Critical',
//                   3,
//                   Colors.red,
//                   Icons.warning,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _buildAlertSummaryCard(
//                   'Warning',
//                   7,
//                   Colors.orange,
//                   Icons.info,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _buildAlertSummaryCard(
//                   'Info',
//                   12,
//                   Colors.blue,
//                   Icons.notifications,
//                 ),
//               ),
//             ],
//           ),
//         ),
        
//         // Alerts List
//         Expanded(
//           child: ListView.builder(
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             itemCount: 10, // Placeholder count
//             itemBuilder: (context, index) => _buildAlertItem(context, index, user),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildAlertSummaryCard(String title, int count, Color color, IconData icon) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Icon(icon, color: color, size: 32),
//             const SizedBox(height: 8),
//             Text(
//               count.toString(),
//               style: TextStyle(
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//                 color: color,
//               ),
//             ),
//             Text(title, style: const TextStyle(fontSize: 12)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildAlertItem(BuildContext context, int index, User user) {
//     final alertTypes = ['Gas Leak', 'Sensor Offline', 'High Pressure', 'Temperature'];
//     final severities = ['Critical', 'Warning', 'Info'];
//     final colors = [Colors.red, Colors.orange, Colors.blue];
    
//     final alertType = alertTypes[index % alertTypes.length];
//     final severity = severities[index % severities.length];
//     final color = colors[index % colors.length];

//     return Card(
//       margin: const EdgeInsets.only(bottom: 8),
//       child: ListTile(
//         leading: CircleAvatar(
//           backgroundColor: color,
//           child: const Icon(Icons.warning, color: Colors.white),
//         ),
//         title: Text(alertType),
//         subtitle: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Sensor: GAS-${index + 1}'),
//             Text('Time: ${DateTime.now().subtract(Duration(minutes: index * 5))}'),
//           ],
//         ),
//         trailing: PermissionWidget(
//           permission: Permission.acknowledgeAlerts,
//           child: ElevatedButton(
//             onPressed: () => _acknowledgeAlert(context, index),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.green,
//               foregroundColor: Colors.white,
//             ),
//             child: const Text('ACK'),
//           ),
//         ),
//         isThreeLine: true,
//       ),
//     );
//   }

//   void _acknowledgeAlert(BuildContext context, int alertId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Acknowledge Alert'),
//         content: const Text('Are you sure you want to acknowledge this alert?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('Alert acknowledged'),
//                   backgroundColor: Colors.green,
//                 ),
//               );
//             },
//             child: const Text('Acknowledge'),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class AlertListWidget extends StatelessWidget {
//   final List<SensorAlert> alerts;
//   final Function(String) onAcknowledge;

//   const AlertListWidget({
//     super.key,
//     required this.alerts,
//     required this.onAcknowledge,
//   });

//   @override
//   Widget build(BuildContext context) {
//     // if (alerts.isEmpty) {
//     //   return const Center(
//     //     child: Text(
//     //       'No active alerts',
//     //       style: TextStyle(color: Colors.grey),
//     //     ),
//     //   );
//     // }

//     return ListView.builder(
//       itemCount: alerts.length,
//       itemBuilder: (context, index) {
//         final alert = alerts[index];
//         return Card(
//           margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//           child: PermissionWidget(
//             permission:  Permission.acknowledgeAlerts,
//             child: ListTile(
//               leading: _buildPriorityIcon(alert.priority),
//               title: Text(
//                 alert.message,
//                 style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//               ),
//               subtitle: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text('${alert.resolvedBy} • ${alert.sensorId}'),
//                   Text(_formatTime(alert.timestamp)),
//                 ],
//               ),
//               trailing: alert.acknowledgedBy != null
//                   ? const Icon(Icons.check_circle, color: Colors.green)
//                   : IconButton(
//                       icon: const Icon(Icons.check),
//                       onPressed: () => onAcknowledge(alert.id),
//                     ),
//               tileColor: alert.resolvedBy ==null ? Colors.grey[100] : _getPriorityColor(alert.priority).withOpacity(0.1),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildPriorityIcon(AlertPriority priority) {
//     IconData icon;
//     Color color = _getPriorityColor(priority);

//     switch (priority) {
//       case AlertPriority.emergency:
//         icon = Icons.local_fire_department;
//         break;
//       case AlertPriority.critical:
//         icon = Icons.warning;
//         break;
//       case AlertPriority.high:
//         icon = Icons.error_outline;
//         break;
//       default:
//         icon = Icons.info_outline;
//     }

//     return Icon(icon, color: color);
//   }

//   Color _getPriorityColor(AlertPriority priority) {
//     switch (priority) {
//       case AlertPriority.emergency:
//         return Colors.red[800]!;
//       case AlertPriority.critical:
//         return Colors.red;
//       case AlertPriority.high:
//         return Colors.orange;
//       case AlertPriority.medium:
//         return Colors.yellow[700]!;
//       case AlertPriority.low:
//         return Colors.blue;
//     }
//   }

//   String _formatTime(DateTime time) {
//     return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
//   }
// }