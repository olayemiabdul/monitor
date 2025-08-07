import 'package:json_annotation/json_annotation.dart';
import 'package:monitor/features/auth/user.dart';


part 'user_model.g.dart';

@JsonSerializable()
class UserModel implements User {
  @override
  final String id;
  @override
  final String username;
  @override
  final String email;
  @override
  final String fullName;
  @override
  final UserRole role;
  @override
  final List<Permission> permissions;
  @override
  final bool isActive;
  @override
  final DateTime? lastLoginAt;
  @override
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    required this.role,
    required this.permissions,
    required this.isActive,
    this.lastLoginAt,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);
  
  User toEntity() => User(
    id: id,
    username: username,
    email: email,
    fullName: fullName,
    role: role,
    permissions: permissions,
    isActive: isActive,
    lastLoginAt: lastLoginAt,
    createdAt: createdAt,
  );
  
  @override
  // TODO: implement copyWith
  $UserCopyWith<User> get copyWith => throw UnimplementedError();
}