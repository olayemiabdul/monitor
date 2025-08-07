import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    required String username,
    required String email,
    required String fullName,
    required UserRole role,
    required List<Permission> permissions,
    required bool isActive,
    DateTime? lastLoginAt,
    DateTime? createdAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

enum UserRole {
  admin,
  operator,
  supervisor,
  viewer,
}

enum Permission {
  viewDashboard,
  viewAlerts,
  acknowledgeAlerts,
  viewSensors,
  configureSensors,
  manageUsers,
  systemSettings,
  emergencyStop,
}