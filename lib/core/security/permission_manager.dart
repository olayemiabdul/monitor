import 'package:monitor/features/auth/user.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';


part 'permission_manager.g.dart';

class PermissionManager {
  static const Map<UserRole, List<Permission>> _rolePermissions = {
    UserRole.admin: [
      Permission.viewDashboard,
      Permission.viewAlerts,
      Permission.acknowledgeAlerts,
      Permission.viewSensors,
      Permission.configureSensors,
      Permission.manageUsers,
      Permission.systemSettings,
      Permission.emergencyStop,
    ],
    UserRole.supervisor: [
      Permission.viewDashboard,
      Permission.viewAlerts,
      Permission.acknowledgeAlerts,
      Permission.viewSensors,
      Permission.configureSensors,
      Permission.emergencyStop,
    ],
    UserRole.operator: [
      Permission.viewDashboard,
      Permission.viewAlerts,
      Permission.acknowledgeAlerts,
      Permission.viewSensors,
      Permission.emergencyStop,
    ],
    UserRole.viewer: [
      Permission.viewDashboard,
      Permission.viewAlerts,
      Permission.viewSensors,
    ],
  };

  bool hasPermission(User user, Permission permission) {
    // Check explicit user permissions first
    if (user.permissions.contains(permission)) return true;
    
    // Check role-based permissions
    final rolePermissions = _rolePermissions[user.role] ?? [];
    return rolePermissions.contains(permission);
  }

  bool hasAnyPermission(User user, List<Permission> permissions) {
    return permissions.any((permission) => hasPermission(user, permission));
  }

  bool hasAllPermissions(User user, List<Permission> permissions) {
    return permissions.every((permission) => hasPermission(user, permission));
  }

  List<Permission> getUserPermissions(User user) {
    final rolePermissions = _rolePermissions[user.role] ?? [];
    final allPermissions = <Permission>{...rolePermissions, ...user.permissions};
    return allPermissions.toList();
  }
}

@riverpod
PermissionManager permissionManager(PermissionManagerRef ref) {
  return PermissionManager();
}