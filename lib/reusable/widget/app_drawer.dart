import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:monitor/core/security/permission_widget.dart';
import 'package:monitor/features/auth/firebase_auth_provider.dart';

import 'package:monitor/features/auth/user.dart';



class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(firebaseAuthNotifierProvider);

    return Drawer(
      child: authState.when(
        data: (user) => _buildDrawer(context, ref, user),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, WidgetRef ref, User? user) {
    if (user == null) return const SizedBox.shrink();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        DrawerHeader(
          decoration: const BoxDecoration(
            color: Colors.blue,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 30,
                child: Icon(Icons.person, size: 40),
              ),
              const SizedBox(height: 8),
              Text(
                user.fullName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                user.role.name.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        ListTile(
          leading: const Icon(Icons.dashboard),
          title: const Text('Dashboard'),
          onTap: () {
            Navigator.pop(context);
            context.go('/dashboard');
          },
        ),
        PermissionWidget(
          permission: Permission.viewSensors,
          child: ListTile(
            leading: const Icon(Icons.sensors),
            title: const Text('Sensor Monitoring'),
            onTap: () {
              Navigator.pop(context);
              context.go('/monitoring');
            },
          ),
        ),
        PermissionWidget(
          permission: Permission.viewAlerts,
          child: ListTile(
            leading: const Icon(Icons.warning),
            title: const Text('Alerts'),
            onTap: () {
              Navigator.pop(context);
              context.go('/alerts');
            },
          ),
        ),
        PermissionWidget(
          permission: Permission.configureSensors,
          child: ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configuration'),
            onTap: () {
              Navigator.pop(context);
              context.go('/configuration');
            },
          ),
        ),
        PermissionWidget(
          permission: Permission.manageUsers,
          child: ListTile(
            leading: const Icon(Icons.people),
            title: const Text('User Management'),
            onTap: () {
              Navigator.pop(context);
             context.go('/user-management');
            },
          ),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Logout'),
          onTap: () {
            Navigator.pop(context);
            ref.read(firebaseAuthNotifierProvider.notifier).logout();
          },
        ),
      ],
    );
  }
}

