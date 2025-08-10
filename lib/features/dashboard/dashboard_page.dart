import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monitor/config/mqtt/mqtt_client_service.dart';
import 'package:monitor/core/error/failure.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';
import 'package:monitor/core/provider/provider.dart';
import 'package:monitor/core/security/permission_widget.dart';
import 'package:monitor/features/auth/unified_auth_provider.dart';
import 'package:monitor/features/auth/user.dart';
import 'package:monitor/features/dashboard/sensor_dashboard.dart';
import 'package:monitor/features/monitoring/gas_monitor_service.dart';
import 'package:monitor/features/notification/notification_service.dart';
import 'package:monitor/reusable/widget/app_drawer.dart';
import 'package:monitor/reusable/widget/connection_card.dart';



class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  bool _isInitializing = false;



@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    await _initializeServices();
  });
}
Future<void> _initializeServices() async {
  if (_isInitializing) return;
  
  setState(() {
    _isInitializing = true;
  });

  try {
    if (kDebugMode) {
      print('🚀 Initializing dashboard services...');
    }
    
    // STEP 1: Initialize notification service FIRST
    print('📱 Initializing notification service...');
    final notificationService = ref.read(notificationServiceProvider);
    await notificationService.initialize();
    print('✅ Notification service initialized');
    
    // STEP 2: Initialize MQTT service
    print('🔌 Initializing MQTT service...');
    final mqttService = ref.read(mqttClientServiceProvider);
    
    // Debug before connection
    print('🔍 Before connection:');
    mqttService.debugConnectionState();
    
    // Connect to the MQTT broker
    final connected = await mqttService.connect(
      brokerHost: 'dd1672f1.ala.eu-central-1.emqxsl.com',
      brokerPort: 8883,
      username: 'olayemiabdul',
      password: '1148717Abdul@',
      useSSL: true,
      useWebSocket: false,
    );

    // Debug after connection attempt
    print('🔍 After connection attempt:');
    mqttService.debugConnectionState();

    if (connected) {
      print('✅ MQTT connection successful');
      
      // Wait longer for connection to fully stabilize
      await Future.delayed(const Duration(milliseconds: 2000));
      
      // Test publish
      await mqttService.testPublish();
      
      // STEP 3: Initialize the gas monitor service (this depends on both notification and MQTT)
      print('⛽ Initializing gas monitor service...');
      await ref.read(gasMonitorServiceProvider).initialize();
      print('✅ Gas monitor service initialized');
      
      // STEP 4: Test notification to ensure everything works
      print('🧪 Testing notification...');
      await notificationService.showNotification(
        title: 'System Ready',
        body: 'Gas monitoring system is now active and ready to monitor sensor data.',
        data: {'test': 'initialization_complete'},
      );
      print('✅ Test notification sent');
      
    } else {
      print('❌ MQTT connection failed');
      
      // Try one more time after a delay
      print('🔄 Retrying connection in 3 seconds...');
      await Future.delayed(const Duration(seconds: 3));
      
      final retryConnected = await mqttService.connect(
        brokerHost: 'dd1672f1.ala.eu-central-1.emqxsl.com',
        brokerPort: 8883,
        username: 'olayemiabdul',
        password: '1148717Abdul@',
        useSSL: true,
        useWebSocket: false,
      );
      
      if (retryConnected) {
        print('✅ MQTT connection successful on retry');
        await Future.delayed(const Duration(milliseconds: 2000));
        await mqttService.testPublish();
        await ref.read(gasMonitorServiceProvider).initialize();
        
        // Test notification after retry success
        await notificationService.showNotification(
          title: 'System Ready (Retry)',
          body: 'Gas monitoring system connected after retry.',
        );
      } else {
        print('❌ MQTT connection failed on retry');
        // Show error notification
        await notificationService.showNotification(
          title: 'Connection Failed',
          body: 'Unable to connect to monitoring system. Please check your connection.',
        );
      }
    }
  } catch (e) {
    print('❌ Error initializing services: $e');
    
    // Show error notification
    try {
      final notificationService = ref.read(notificationServiceProvider);
      await notificationService.showNotification(
        title: 'Initialization Error',
        body: 'Failed to initialize monitoring system: ${e.toString()}',
      );
    } catch (notifError) {
      print('❌ Could not show error notification: $notifError');
    }
  } finally {
    if (mounted) {
      setState(() {
        _isInitializing = false;
      });
    }
  }
}
  Future<void> _refreshConnection() async {
    print('🔄 Refreshing connection...');
    
    try {
      // Re-connect to the MQTT service
      final mqttService = ref.read(mqttClientServiceProvider);
      final connected = await mqttService.connect(
        brokerHost: 'dd1672f1.ala.eu-central-1.emqxsl.com',
        brokerPort: 8883,
        username: 'olayemiabdul',
        password: '1148717Abdul@',
        useSSL: true,
        useWebSocket: false,
      );
      
      if (connected) {
        // Wait for connection to stabilize
        await Future.delayed(const Duration(milliseconds: 1000));
        
        // Re-initialize the monitor service
        final gasMonitorService = ref.read(gasMonitorServiceProvider);
        await gasMonitorService.initialize();
        
        print('✅ Connection refresh successful');
      } else {
        print('❌ Connection refresh failed');
      }
    } catch (e) {
      print('❌ Error refreshing connection: $e');
    }
  }

  @override
  void dispose() {
    // Clean up any resources or subscriptions here
    // The services will be disposed automatically by Riverpod
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use ref directly inside the build method of ConsumerState
    // Watch the firebaseauth state and msal auth state
    final authState = ref.watch(unifiedAuthNotifierProvider);
    final sensorData = ref.watch(sensorDataProvider);
    final activeAlerts = ref.watch(activeAlertsProvider);
    final gasMonitorService = ref.watch(gasMonitorServiceProvider);
    final mqttConnectionState = ref
        .watch(mqttClientServiceProvider)
        .connectionState;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gas Plant Monitor'),
        actions: [
          // Add this button to your AppBar actions for testing
          IconButton(
            icon: const Icon(Icons.science),
            onPressed: () {
              // Manually trigger test data
              ref.read(gasMonitorServiceProvider).publishTestData();
            },
            tooltip: 'Send Test Data',
          ),

          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(unifiedAuthNotifierProvider.notifier).logout(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isInitializing ? null : _refreshConnection,
            tooltip: 'Refresh Connection',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/settings'),
          ),
          // Connection status indicator
          Icon(
            mqttConnectionState == MqttConnectionState.connected
                ? Icons.check_circle
                : _isInitializing
                    ? Icons.hourglass_empty
                    : Icons.error,
            color: mqttConnectionState == MqttConnectionState.connected
                ? Colors.green
                : _isInitializing
                    ? Colors.orange
                    : Colors.red,
          ),
          const SizedBox(width: 8), // Add some spacing
          ConnectionStatusWidget(connectionState: mqttConnectionState),
          IconButton(
            icon: const Icon(Icons.emergency),
            onPressed: () =>
                _showEmergencyStopDialog(context, gasMonitorService),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Show initialization status
            if (_isInitializing)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                color: Colors.blue,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Add this button to your dashboard for testing
ElevatedButton(
  onPressed: () async {
    final notificationService = ref.read(notificationServiceProvider);
    await notificationService.testNotification();
  },
  child: const Text('Test Notification'),
),
                    const Text(
                      'Initializing services...',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            // Show connection status when not connected
            if (!_isInitializing && mqttConnectionState != MqttConnectionState.connected)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                color: Colors.orange,
                child: Text(
                  'Connection Status: ${mqttConnectionState.name.toUpperCase()}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            // Show monitoring status
            if (!_isInitializing && mqttConnectionState == MqttConnectionState.connected)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                color: gasMonitorService.isMonitoring ? Colors.green : Colors.orange,
                child: Text(
                  gasMonitorService.isMonitoring 
                      ? 'MONITORING ACTIVE - Connected & Publishing Data'
                      : 'CONNECTED - Starting Monitoring...',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            authState.when(
              data: (user) =>
                  _buildDashboard(context, user, sensorData, activeAlerts),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Error: $error')),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildWelcomeHeader(BuildContext context, User user) {
    return Card(
      margin: const EdgeInsets.only(
        bottom: 16.0,
      ), // Add margin to separate from next section
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Theme.of(context).primaryColor,
              child: Text(
                user.fullName.substring(0, 1).toUpperCase(),
                style: const TextStyle(fontSize: 24, color: Colors.white),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ${user.fullName}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    'Role: ${user.role.name.toUpperCase()}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                  ),
                  Text(
                    'Last login: ${DateTime.now().toString().substring(0, 16)}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSystemStatus(
    BuildContext context,
    AsyncValue<List<SensorReading>> sensorData,
    AsyncValue<List<SensorAlert>> activeAlerts,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0), // Add margin
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'System Status',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceAround, // Distribute space
              children: [
                Expanded(
                  // Ensure each indicator takes equal space
                  child: _buildStatusIndicator(
                    context,
                    'Sensors Online',
                    sensorData.when(
                      data: (readings) => readings
                          .where((r) => r.status != SensorStatus.offline)
                          .length
                          .toString(),
                      loading: () => '--',
                      error: (_, __) => 'ERR',
                    ),
                    sensorData.when(
                      data: (readings) =>
                          readings.isNotEmpty &&
                              readings.every(
                                (r) =>
                                    r.status != SensorStatus.offline &&
                                    r.status != SensorStatus.error,
                              )
                          ? Colors.green
                          : Colors.red, // More robust status check
                      loading: () => Colors.grey,
                      error: (_, __) => Colors.red,
                    ),
                  ),
                ),
                Expanded(
                  child: _buildStatusIndicator(
                    context,
                    'Active Alerts',
                    activeAlerts.when(
                      data: (alerts) => alerts.length.toString(),
                      loading: () => '--',
                      error: (_, __) => 'ERR',
                    ),
                    activeAlerts.when(
                      data: (alerts) =>
                          alerts.any(
                            (a) => a.priority == AlertPriority.critical,
                          )
                          ? Colors.red
                          : alerts.any((a) => a.priority == AlertPriority.high)
                          ? Colors.orange
                          : alerts.isNotEmpty
                          ? Colors.yellow[700]!
                          : Colors.green,
                      loading: () => Colors.grey,
                      error: (_, __) => Colors.red,
                    ),
                  ),
                ),
                Expanded(
                  child: _buildStatusIndicator(
                    context,
                    'System Health',
                    sensorData.when(
                      data: (readings) {
                        final healthyCount = readings
                            .where((r) => r.status == SensorStatus.online)
                            .length;
                        final totalCount = readings.length;
                        return totalCount > 0
                            ? '${((healthyCount / totalCount) * 100).round()}%'
                            : '0%';
                      },
                      loading: () => '--',
                      error: (_, __) => 'ERR',
                    ),
                    Colors.blue, // Can be dynamic based on health
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, User user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Monitoring Center',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics:
              const NeverScrollableScrollPhysics(), // Important for nested scrollables
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.2,
          children: [
            _buildActionCard(
              context,
              'Live Monitoring',
              Icons.sensors,
              Colors.blue,
              () => context.go('/monitoring'),
            ),
            PermissionWidget(
              permission: Permission.viewAlerts,
              child: _buildActionCard(
                context,
                'Alert Center',
                Icons.warning,
                Colors.orange,
                () => context.go('/alerts'),
              ),
            ),
            PermissionWidget(
              permission: Permission.configureSensors,
              child: _buildActionCard(
                context,
                'Configuration',
                Icons.settings,
                Colors.green,
                () => context.go('/configuration'),
              ),
            ),
            PermissionWidget(
              permission: Permission.emergencyStop,
              child: _buildActionCard(
                context,
                'Emergency Stop',
                Icons.emergency,
                Colors.red,
                () => _showEmergencyDialog(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24), // Add spacing after quick actions
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRealtimeCharts(
    BuildContext context,
    AsyncValue<List<SensorReading>> sensorData,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0), // Add margin
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Real-time Sensor Data',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.fullscreen),
                  onPressed: () => context.go('/monitoring/charts'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            SizedBox(
              height: 250,
              child: sensorData.when(
                data: (readings) => _buildLineChart(readings),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) {
                  String errorMessage;
                  // Use your Failure types here
                  if (error is NetworkFailure) {
                    errorMessage =
                        'Network Error: ${error.message}. Please check your internet connection.';
                  } else if (error is ServerFailure) {
                    errorMessage =
                        'Server Error: ${error.message}. Please try again later.';
                  } else if (error is AuthenticationFailure) {
                    errorMessage =
                        'Authentication Error: ${error.message}. Please log in again.';
                  } else if (error is ValidationFailure) {
                    errorMessage =
                        'Validation Error: ${error.message}. Invalid data received.';
                  } else if (error is Exception) {
                    // Catch generic Exceptions
                    errorMessage =
                        'An unexpected error occurred: ${error.toString()}';
                  } else {
                    // Fallback for any other type of error
                    errorMessage =
                        'An unknown error occurred. Please contact support.';
                  }

                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, size: 48, color: Colors.red),
                        const SizedBox(height: 8),
                        Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(color: Colors.red),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLineChart(List<SensorReading> readings) {
    if (readings.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    // Sort readings by timestamp to ensure correct plotting order
    readings.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Group readings by sensor type for multiple lines
    final groupedReadings = <String, List<SensorReading>>{};
    // Limit to first 50 readings for performance
    for (final reading in readings.take(50)) {
      groupedReadings.putIfAbsent(reading.sensorType, () => []).add(reading);
    }

    final lineBarsData = <LineChartBarData>[];
    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ]; // More colors
    int colorIndex = 0;

    double minX = double.infinity;
    double maxX = double.negativeInfinity;
    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    for (final entry in groupedReadings.entries) {
      // Sort individual sensor's readings by timestamp for correct line drawing
      entry.value.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      final spots = <FlSpot>[];
      for (int i = 0; i < entry.value.length; i++) {
        final reading = entry.value[i];
        final xValue = i.toDouble(); // X-axis represents the order of readings

        spots.add(FlSpot(xValue, reading.gasLevel!));

        // Update min/max for chart boundaries
        if (xValue < minX) minX = xValue;
        if (xValue > maxX) maxX = xValue;
        if (reading.gasLevel! < minY) minY = reading.gasLevel!;
        if (reading.gasLevel! > maxY) maxY = reading.gasLevel!;
      }

      if (spots.isNotEmpty) {
        lineBarsData.add(
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: colors[colorIndex % colors.length],
            barWidth: 2,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: colors[colorIndex % colors.length].withOpacity(0.1),
            ),
          ),
        );
        colorIndex++;
      }
    }

    // Adjust min/max if no data, or to provide some padding
    if (minX == double.infinity) minX = 0;
    if (maxX == double.negativeInfinity) maxX = 1;
    if (minY == double.infinity) minY = 0;
    if (maxY == double.negativeInfinity) maxY = 1;

    // Add some padding to Y-axis, ensure min/max are not equal for division
    final yRange = maxY - minY;
    if (yRange == 0) {
      // Handle case where all values are the same
      minY -= 1;
      maxY += 1;
    } else {
      minY = minY - yRange * 0.1;
      maxY = maxY + yRange * 0.1;
    }

    final xRange = maxX - minX;
    final horizontalInterval = yRange > 0
        ? yRange / 4
        : 1; // Prevent division by zero
    final verticalInterval = xRange > 0
        ? xRange / 4
        : 1; // Prevent division by zero

    return LineChart(
      LineChartData(
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        lineBarsData: lineBarsData,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: (maxX / 5).clamp(1, 10).toDouble(),
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}',
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: yRange > 0 ? yRange / 4 : 1,
          verticalInterval: xRange > 0 ? xRange / 4 : 1,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: Colors.grey.withOpacity(0.3), strokeWidth: 1);
          },
          getDrawingVerticalLine: (value) {
            return FlLine(color: Colors.grey.withOpacity(0.3), strokeWidth: 1);
          },
        ),
        borderData: FlBorderData(show: false),
      ),
    );
  }

  Widget _buildRecentAlerts(
    BuildContext context,
    AsyncValue<List<SensorAlert>> activeAlerts,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0), // Add margin
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Alerts',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () => context.go('/alerts'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            activeAlerts.when(
              data: (alerts) {
                if (alerts.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 48,
                            color: Colors.green,
                          ),
                          SizedBox(height: 8),
                          Text('No active alerts'),
                        ],
                      ),
                    ),
                  );
                }

                // Use a SizedBox with a fixed height or an Expanded
                // if this is inside a Column that needs to constrain its children.
                // Since this Card is placed in a SingleChildScrollView, ListView.separated
                // can define its own height with shrinkWrap: true.
                return ListView.separated(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(), // Important for nested scrollables
                  itemCount: alerts.take(3).length, // Show only top 3 alerts
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final alert = alerts[index];
                    return _buildAlertTile(context, alert);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  Center(child: Text('Error loading alerts: $error')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertTile(BuildContext context, SensorAlert alert) {
    Color alertColor;
    IconData alertIcon;

    switch (alert.priority) {
      case AlertPriority.critical:
        alertColor = Colors.red;
        alertIcon = Icons.dangerous;
        break;
      case AlertPriority.high:
        alertColor = Colors.orange;
        alertIcon = Icons.warning;
        break;
      case AlertPriority.medium:
        alertColor = Colors.yellow[700]!;
        alertIcon = Icons.info;
        break;
      case AlertPriority.low:
        alertColor = Colors.blue;
        alertIcon = Icons.notifications;
        break;
      case AlertPriority.emergency:
        alertColor = Colors.deepPurple;
        alertIcon = Icons.emergency;
        break;
    }

    return ListTile(
      leading: Icon(alertIcon, color: alertColor, size: 28),
      title: Text(
        alert.message,
        style: Theme.of(context).textTheme.titleSmall,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        'Sensor: ${alert.sensorName} • ${_formatTimestamp(alert.timestamp)}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: alertColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: alertColor.withOpacity(0.3)),
        ),
        child: Text(
          alert.priority.name.toUpperCase(),
          style: TextStyle(
            color: alertColor,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      onTap: () => context.go('/alerts/${alert.id}'),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      // For days, you might want to switch to a date format after a few days
      if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return '${timestamp.day}/${timestamp.month}/${timestamp.year % 100}'; // DD/MM/YY
      }
    }
  }

  void _showEmergencyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency Stop'),
        content: const Text(
          'Are you sure you want to trigger emergency stop? This action is irreversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Implement emergency stop logic here
              // e.g., ref.read(sensorRepositoryProvider).triggerEmergencyStop('User initiated', user.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('EMERGENCY STOP'),
          ),
        ],
      ),
    );
  }

  void _showEmergencyStopDialog(
    BuildContext context,
    GasMonitorService service,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Emergency Stop'),
          ],
        ),
        content: const Text(
          'Are you sure you want to trigger an emergency stop? This will shut down all systems immediately.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
       
        ],
      ),
    );
  }

  // --- Main Dashboard Layout ---

  Widget _buildDashboard(
    BuildContext context,
    User? user,
    AsyncValue<List<SensorReading>> sensorData,
    AsyncValue<List<SensorAlert>> activeAlerts,
  ) {
    if (user == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      // <--- KEY CHANGE: Wrap with SingleChildScrollView
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeHeader(context, user),
          SizedBox(child: const LiveSensorDashboard()),
        
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.orange),
                    const SizedBox(width: 8),
                    Text(
                      'Active Alerts',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                activeAlerts.when(
                  data: (alerts) {
                    if (alerts.isEmpty) {
                      return const ListTile(
                        leading: Icon(Icons.check_circle, color: Colors.green),
                        title: Text('No active alerts'),
                        subtitle: Text('All systems operating normally'),
                      );
                    }
                    
                    return Column(
                      children: alerts.take(3).map((alert) => Card(
                        color: _getAlertCardColor(alert.priority),
                        child: ListTile(
                          leading: Icon(
                            _getAlertIcon(alert.priority),
                            color: Colors.white,
                          ),
                          title: Text(
                            alert.sensorName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            alert.message,
                            style: const TextStyle(color: Colors.white70),
                          ),
                          trailing: Text(
                            _formatTimestamp(alert.timestamp),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          onTap: () => context.go('/alerts/${alert.id}'),
                        ),
                      )).toList(),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Text('Error loading alerts: $error'),
                ),
              ],
            ),
          ),
        ),
        
         // Quick stats
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Total Sensors',
                '3', // You can make this dynamic
                Icons.sensors,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                'Active Alerts',
                activeAlerts.when(
                  data: (alerts) => alerts.length.toString(),
                  loading: () => '...',
                  error: (_, __) => 'Error',
                ),
                Icons.warning,
                Colors.orange,
              ),
            ),
          ],
        ),
        
         const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Test data button
                          ref.read(gasMonitorServiceProvider).publishTestData();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Test data published'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                        icon: const Icon(Icons.science),
                        label: const Text('Send Test Data'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.go('/reports'),
                        icon: const Icon(Icons.analytics),
                        label: const Text('View Reports'),
                      ),
                    ),
                  ],
                ),
        const SizedBox(height: 16),
      
        const SizedBox(height: 16),

          _buildSystemStatus(context, sensorData, activeAlerts),

          _buildQuickActions(context, user),

          _buildRealtimeCharts(context, sensorData),

          _buildRecentAlerts(
            context,
            activeAlerts,
          ), // <--- ADDED: Display recent alerts
        ],
      ),
    );
  }
Widget _buildStatCard(
  BuildContext context,
  String title,
  String value,
  IconData icon,
  Color color,
) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}
}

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
