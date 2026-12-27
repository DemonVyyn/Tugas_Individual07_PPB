import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// [PROSES] Enkripsi kredensial sesi ke Android Keystore / iOS Keychain.
/// Tidak menggunakan SharedPreferences (plain-text XML/plist).
class SecureStorageService {
  static const _tokenKey = 'jwt_access_token';
  static const _refreshKey = 'jwt_refresh_token';
  static const _userKey = 'authenticated_username';

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<void> saveSession({
    required String token,
    required String username,
    String? refreshToken,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _userKey, value: username);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _storage.write(key: _refreshKey, value: refreshToken);
    }
  }

  Future<String?> getToken() async => _storage.read(key: _tokenKey);
  Future<String?> getRefreshToken() async => _storage.read(key: _refreshKey);
  Future<String?> getUsername() async => _storage.read(key: _userKey);

  Future<bool> hasSession() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearSession() async => _storage.deleteAll();
}
