import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monitor/core/provider/provider.dart';


class LiveSensorDashboard extends ConsumerWidget {
  const LiveSensorDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gasMonitorService = ref.watch(gasMonitorServiceProvider);
    final recentReadings = gasMonitorService.recentReadings;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(Icons.sensors, size: 24),
              const SizedBox(width: 8),
              Text(
                'Live Sensor Data',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: gasMonitorService.isMonitoring ? Colors.green : Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  gasMonitorService.isMonitoring ? 'LIVE' : 'OFFLINE',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (recentReadings.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('No sensor data available'),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recentReadings.length.clamp(0, 5), // Show last 5 readings
            itemBuilder: (context, index) {
              final reading = recentReadings[recentReadings.length - 1 - index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getColorForGasLevel(reading.gasLevel),
                    child: Text(
                      reading.sensorId.split('_').last,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(reading.location ?? reading.sensorId),
                  subtitle: Text(
                    'Updated ${_formatTimestamp(reading.timestamp)}',
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${reading.gasLevel.toStringAsFixed(1)}% LEL',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _getColorForGasLevel(reading.gasLevel),
                        ),
                      ),
                      if (reading.temperature != null)
                        Text(
                          '${reading.temperature!.toStringAsFixed(1)}°C',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                  onTap: () {
                    // Navigate to sensor details
                    context.go('/sensors/${reading.sensorId}');
                  },
                ),
              );
            },
          ),
        
       
      ],
    );
   }

  Color _getColorForGasLevel(double gasLevel) {
    if (gasLevel > 75) return Colors.red;
    if (gasLevel > 50) return Colors.orange;
    if (gasLevel > 25) return Colors.yellow;
    return Colors.green;
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inSeconds < 60) {
      return '${difference.inSeconds}s ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else {
      return '${difference.inHours}h ago';
    }
  }
}