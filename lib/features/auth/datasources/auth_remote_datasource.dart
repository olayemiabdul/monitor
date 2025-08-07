import 'package:dio/dio.dart';
import 'package:monitor/features/auth/model/auth_response_model.dart';
import 'package:monitor/features/auth/model/user_model.dart';
import 'package:retrofit/retrofit.dart';


part 'auth_remote_datasource.g.dart';

@RestApi()
abstract class AuthRemoteDataSource {
  factory AuthRemoteDataSource(Dio dio) = _AuthRemoteDataSource;

  @POST('/auth/login')
  Future<AuthResponseModel> login(@Body() Map<String, dynamic> credentials);

  @POST('/auth/refresh')
  Future<AuthResponseModel> refreshToken(@Body() Map<String, String> token);

  @POST('/auth/logout')
  Future<void> logout();

  @GET('/auth/me')
  Future<UserModel> getCurrentUser();
}