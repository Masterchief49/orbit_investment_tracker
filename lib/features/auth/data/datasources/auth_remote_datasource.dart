import 'package:orbit_investment_tracker/core/constants/api_constants.dart';
import 'package:orbit_investment_tracker/core/network/api_client.dart';
import 'package:orbit_investment_tracker/features/auth/data/models/auth_session_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> login({
    required String username,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<AuthSessionModel> login({
    required String username,
    required String password,
  }) async {
    final response = await _apiClient.postJson(
      ApiConstants.login,
      body: {'username': username, 'password': password},
    );
    return AuthSessionModel.fromJson(response);
  }
}
