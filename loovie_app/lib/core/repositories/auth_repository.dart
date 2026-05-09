import 'package:loovie_app/core/models/user.dart';
import 'package:loovie_app/core/network/api_client.dart';

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  Future<User> login({required String email, required String password}) async {
    final response = await _apiClient.login(email: email, password: password);
    final token = response['token'] as String?;
    if (token != null) {
      await _apiClient.saveToken(token);
    }
    return User.fromJson(response['user'] ?? {});
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _apiClient.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    final token = response['token'] as String?;
    if (token != null) {
      await _apiClient.saveToken(token);
    }
    return User.fromJson(response['user'] ?? {});
  }

  Future<User> getCurrentUser() async {
    final response = await _apiClient.getCurrentUser();
    return User.fromJson(response['data'] ?? response);
  }

  Future<void> logout() async {
    await _apiClient.logout();
  }
}

