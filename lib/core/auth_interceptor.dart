import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'secure_storage_service.dart';

/// [INPUT -> PROSES] Menyuntikkan Bearer Token pada setiap request,
/// serta menangani HTTP 401 (session expired) secara terpusat.
class AuthInterceptor extends Interceptor {
  final SecureStorageService _storageService;
  uuinal VoidCallback onSessionExpired;
  bool _expiredHandled = false;

  AuthInterceptor({
    required SecureStorageService storageService,
    required this.onSessionExpired,
  }) : _storageService = storageService;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storageService.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    if (kDebugMode) {
      debugPrint('[AUTH HTTP ${options.method}] ${options.uri} | '
          'Token Attached: ${token != null}');
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      await handleExpiredSession();
    }
    handler.next(err);
  }

  /// Jalur pembersihan sesi yang sama untuk 401 asli maupun simulasi.
  Future<void> handleExpiredSession() async {
    if (_expiredHandled) return;
    _expiredHandled = true;
    if (kDebugMode) {
      debugPrint('[SESSION EXPIRED] HTTP 401 terdeteksi. Membersihkan sesi lokal...');
    }
    await _storageService.clearSession();
    onSessionExpired(); // Memicu AuthCubit -> redirect LoginPage
  }

  /// Dipakai tombol 'Simulasi Token Expired (401)' agar dapat diuji offline.
  Future<void> simulateUnauthorized() => handleExpiredSession();

  /// Dipanggil setelah login berhasil agar guard aktif kembali.
  void resetSessionGuard() => _expiredHandled = false;
}
