import 'package:dio/dio.dart';

import '../core/auth_interceptor.dart';
import '../core/env_config.dart';
import '../core/secure_storage_service.dart';

/// [PROSES] Login, pengecekan sesi (auto-login), dan logout.
class AuthRepository {
  final Dio _dio;
  final SecureStorageService _storage;
  final AuthInterceptor _interceptor;

  AuthRepository(this._dio, this._storage, this._interceptor);

  Future<void> login(String username, String password) async {
    final response = await _dio.post(
      EnvConfig.authPath,
      data: {'username': username, 'password': password},
    );
    final token = response.data['token']?.toString();
    if (token == null || token.isEmpty) {
      throw Exception('Token otentikasi tidak ditemukan pada respon server.');
    }
    // [OUTPUT] Token JWT tersimpan terenkripsi di Keystore/Keychain.
    await _storage.saveSession(token: token, username: username);
    _interceptor.resetSessionGuard();
  }

  Future<String?> checkActiveSession() async {
    final token = await _storage.getToken();
    if (token != null && token.isNotEmpty) {
      return await _storage.getUsername() ?? 'Pengguna Terotentikasi';
    }
    return null;
  }

  Future<void> logout() async => _storage.clearSession();

  /// Request ke endpoint terproteksi untuk membuktikan injeksi Bearer
  /// oleh AuthInterceptor (dapat dipantau lewat log debug / proxy).
  Future<int?> probeProtectedEndpoint() async {
    final response = await _dio.get(EnvConfig.probePath);
    return response.statusCode;
  }
}
