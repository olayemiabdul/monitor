// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: json['id'] as String,
  username: json['username'] as String,
  email: json['email'] as String,
  fullName: json['fullName'] as String,
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  permissions: (json['permissions'] as List<dynamic>)
      .map((e) => $enumDecode(_$PermissionEnumMap, e))
      .toList(),
  isActive: json['isActive'] as bool,
  lastLoginAt: json['lastLoginAt'] == null
      ? null
      : DateTime.parse(json['lastLoginAt'] as String),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'id': instance.id,
  'username': instance.username,
  'email': instance.email,
  'fullName': instance.fullName,
  'role': _$UserRoleEnumMap[instance.role]!,
  'permissions': instance.permissions
      .map((e) => _$PermissionEnumMap[e]!)
      .toList(),
  'isActive': instance.isActive,
  'lastLoginAt': instance.lastLoginAt?.toIso8601String(),
  'createdAt': instance.createdAt?.toIso8601String(),
};

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.operator: 'operator',
  UserRole.supervisor: 'supervisor',
  UserRole.viewer: 'viewer',
};

const _$PermissionEnumMap = {
  Permission.viewDashboard: 'viewDashboard',
  Permission.viewAlerts: 'viewAlerts',
  Permission.acknowledgeAlerts: 'acknowledgeAlerts',
  Permission.viewSensors: 'viewSensors',
  Permission.configureSensors: 'configureSensors',
  Permission.manageUsers: 'manageUsers',
  Permission.systemSettings: 'systemSettings',
  Permission.emergencyStop: 'emergencyStop',
};
