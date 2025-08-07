import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';
import 'package:monitor/core/security/permission_widget.dart';
import 'package:monitor/features/auth/user.dart';

class SensorCard extends StatelessWidget {
  final SensorReading reading;

  const SensorCard({super.key, required this.reading});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  reading.sensorId.toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                _buildStatusIndicator(),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              reading.location?? 'Unknown Location',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            _buildDataRow('Gas Level', '${reading.gasLevel.toStringAsFixed(1)}%', _getGasLevelColor()),
            _buildDataRow('Temperature', '${reading.temperature}°C', Colors.blue),
            _buildDataRow('Pressure', '${reading.pressure} hPa', Colors.green),
            const SizedBox(height: 8),
            Text(
              'Last Update: ${_formatTime(reading.timestamp)}',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator() {
    Color color;
    switch (reading.status) {
      // ignore: constant_pattern_never_matches_value_type
      case 'critical':
        color = Colors.red;
        break;
      case 'warning':
        color = Colors.orange;
        break;
      default:
        color = Colors.green;
    }

    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildDataRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _getGasLevelColor() {
    if (reading.gasLevel > 75) return Colors.red;
    if (reading.gasLevel > 50) return Colors.orange;
    return Colors.green;
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}';
  }
}
class RealTimeSensorCard extends StatefulWidget {
  final SensorReading reading;
  final VoidCallback onConfigure;

  const RealTimeSensorCard({
    super.key,
    required this.reading,
    required this.onConfigure,
  });

  @override
  State<RealTimeSensorCard> createState() => _RealTimeSensorCardState();
}

class _RealTimeSensorCardState extends State<RealTimeSensorCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Start pulsing for high gas levels
    if (widget.reading.gasLevel > 50) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(RealTimeSensorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Update pulsing based on gas level
    if (widget.reading.gasLevel > 50 && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (widget.reading.gasLevel <= 50 && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gasLevel = widget.reading.gasLevel;
    final isOffline = DateTime.now().difference(widget.reading.timestamp).inSeconds > 30;
    final status = isOffline ? 'Offline' : (gasLevel > 50 ? 'Warning' : 'Online');
    final statusColor = isOffline ? Colors.red : (gasLevel > 50 ? Colors.orange : Colors.green);
    final statusIcon = isOffline ? Icons.error : (gasLevel > 50 ? Icons.warning : Icons.check_circle);

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: gasLevel > 50 ? _pulseAnimation.value : 1.0,
          child: Card(
            elevation: gasLevel > 50 ? 8 : 4,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: gasLevel > 75 
                    ? Border.all(color: Colors.red, width: 2)
                    : gasLevel > 50 
                        ? Border.all(color: Colors.orange, width: 1)
                        : null,
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with sensor ID and status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            widget.reading.sensorId.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, color: statusColor, size: 18),
                            const SizedBox(width: 4),
                            // Live indicator for active sensors
                            if (!isOffline)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.green.withOpacity(0.5),
                                      blurRadius: 4,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Location
                    Text(
                      widget.reading.location ?? 'Unknown Location',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Status
                    Text(
                      'Status: $status',
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Gas level
                    Row(
                      children: [
                        Text(
                          'Level: ',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          '${gasLevel.toStringAsFixed(1)}% LEL',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: gasLevel > 75 ? Colors.red : 
                                   gasLevel > 50 ? Colors.orange : Colors.green,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Progress indicator
                    LinearProgressIndicator(
                      value: gasLevel / 100,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        gasLevel > 75 ? Colors.red : 
                        gasLevel > 50 ? Colors.orange : Colors.green,
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Additional info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (widget.reading.temperature != null)
                          Text(
                            '${widget.reading.temperature!.toStringAsFixed(1)}°C',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[600],
                            ),
                          ),
                        Text(
                          _formatTimestamp(widget.reading.timestamp),
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Configure button
                    PermissionWidget(
                      permission: Permission.configureSensors,
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: widget.onConfigure,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            textStyle: const TextStyle(fontSize: 11),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          child: const Text('Configure'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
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