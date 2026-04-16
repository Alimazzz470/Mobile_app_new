import 'package:dio/dio.dart';
import '../../core/exceptions/exceptions.dart';
import '../api_config.dart';
import '../clients/api_client.dart';
import '../clients/cancel_token.dart';
import '../models/token_model.dart';
import '../models/user_model.dart';

class UserWithToken {
  final UserModel user;
  final TokenModel token;
  const UserWithToken({required this.user, required this.token});
}

class AuthenticationDataSource {
  final ApiClient _apiClient;
  const AuthenticationDataSource(this._apiClient);

  Future<UserWithToken> signIn(
    String email,
    String password,
    String fcmToken,
    CancellationToken? cancelToken,
  ) async {
    try {
      var res = await _apiClient.post(
        ApiConfig.login,
        body: {
          'email': email,
          'password': password,
          'fcmToken': fcmToken,
        },
        cancelToken: cancelToken,
      );
      if (res != null) {
        final data = res.data;
        final user = data is Map ? data['user'] : null;
        final token = data is Map ? data['token'] : null;
        if (user is Map && token is Map) {
          return UserWithToken(
            user: UserModel.fromJson(Map<String, dynamic>.from(user)),
            token: TokenModel.fromJson(Map<String, dynamic>.from(token)),
          );
        }
      }
      throw const NullDataException();
    } on DioException catch (e) {
      var error = ExceptionModel.fromJson(e.response?.data);
      throw UnknownException(error.message);
    }
  }

  Future<UserModel> me(CancellationToken? cancelToken) async {
    var res = await _apiClient.get(
      ApiConfig.me,
      cancelToken: cancelToken,
    );
    if (res != null) {
      final data = res.data;
      if (data is Map) {
        return UserModel.fromJson(Map<String, dynamic>.from(data));
      }
    }
    throw const NullDataException();
  }

  Future<void> signOut(CancellationToken? cancelToken) async {
    try {
      await _apiClient.post(
        ApiConfig.logout,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      var error = ExceptionModel.fromJson(e.response?.data);
      throw UnknownException(error.message);
    }
  }

  Future<void> updateFcmToken(
    String fcmToken,
    CancellationToken? cancelToken,
  ) async {
    try {
      await _apiClient.post(
        ApiConfig.updateFcmToken,
        body: {
          'fcmToken': fcmToken,
        },
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      var error = ExceptionModel.fromJson(e.response?.data);
      throw UnknownException(error.message);
    }
  }
}
