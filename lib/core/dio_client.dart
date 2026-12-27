import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'auth_interceptor.dart';
import 'env_config.dart';
import 'secure_storage_service.dart';

/// HTTP Client terpusat: satu Dio instance untuk seluruh lapisan aplikasi.
class DioClient {
  late final Dio dio;
  late final AuthInterceptor authInterceptor;

  DioClient({
    required SecureStorageService storage,
    required VoidCallback onSessionExpired,
  }) {
    authInterceptor = AuthInterceptor(
      storageService: storage,
      onSessionExpired: onSessionExpired,
    );
    dio = Dio(
      BaseOptions(
        baseUrl: EnvConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: const {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(authInterceptor);
    if (kDebugMode) {
      // Header sengaja tidak dilog agar token tidak bocor ke logcat.
      dio.interceptors.add(
        LogInterceptor(
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
        ),
      );
    }
  }

  /// Simulasi respon 401 untuk tombol uji pada halaman profil.
  Future<void> simulateExpiredSession() => authInterceptor.simulateUnauthorized();
}
