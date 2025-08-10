import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:monitor/features/auth/firebase_auth_provider.dart';
import 'package:monitor/features/auth/unified_auth_provider.dart';
import 'package:monitor/features/auth/user.dart';

import 'permission_manager.dart';

class PermissionWidget extends ConsumerWidget {
  final Permission permission;
  final Widget child;
  final Widget? fallback;

  const PermissionWidget({
    super.key,
    required this.permission,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(unifiedAuthNotifierProvider);
    final permissionManager = ref.watch(permissionManagerProvider);

    return authState.when(
      data: (user) {
        if (user != null && permissionManager.hasPermission(user, permission)) {
          return child;
        }
        return fallback ?? const SizedBox.shrink();
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => fallback ?? const SizedBox.shrink(),
    );
  }
}