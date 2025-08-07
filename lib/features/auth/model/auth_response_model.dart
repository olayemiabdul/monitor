import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:monitor/features/auth/auth_result.dart';
import 'package:monitor/features/auth/model/user_model.dart';
part 'auth_response_model.g.dart';
@JsonSerializable()
class AuthResponseModel {
  final UserModel user;
  final String accessToken;
  final String refreshToken;
  final int expiresIn;

  const AuthResponseModel({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) => 
      _$AuthResponseModelFromJson(json);
      
  AuthResult toEntity() => AuthResult(
    user: user.toEntity(),
    accessToken: accessToken,
    refreshToken: refreshToken,
    expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
  );
}