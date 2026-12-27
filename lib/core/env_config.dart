import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Pembaca environment variables (.env).
/// Nilai default tetap mengarah ke FakeStore API bila berkas .env belum ada.
class EnvConfig {
  const EnvConfig._();

  static String get apiBaseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'https://fakestoreapi.com';
  static String get authPath => dotenv.env['AUTH_PATH'] ?? '/auth/login';
  static String get probePath => dotenv.env['PROBE_PATH'] ?? '/users';
}
