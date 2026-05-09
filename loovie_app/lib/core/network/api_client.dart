import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  static const String _baseUrl =
      'http://127.0.0.1:8000/api'; // Update ke domain produksi
  static const String _tokenKey = 'sanctum_token';

  late Dio _dio;
  final _secureStorage = const FlutterSecureStorage();

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        contentType: 'application/json',
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    // Tambah interceptor untuk token Sanctum
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            // Token expired, handle refresh atau redirect ke login
          }
          return handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  /// Simpan token Sanctum
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  /// Ambil token dari storage
  Future<String?> _getToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  /// Hapus token (logout)
  Future<void> clearToken() async {
    await _secureStorage.delete(key: _tokenKey);
  }

  /// Login request
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );
    return response.data;
  }

  /// Register request
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _dio.post(
      '/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
    return response.data;
  }

  /// Logout request
  Future<void> logout() async {
    await _dio.post('/auth/logout');
    await clearToken();
  }

  /// Get current user
  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _dio.get('/auth/me');
    return response.data;
  }
}
