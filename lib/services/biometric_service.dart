import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:local_auth/local_auth.dart';

/// [PROSES] Verifikasi sidik jari / FaceID / PIN perangkat saat auto-login.
/// local_auth tidak memiliki implementasi Web → dibypass hanya pada kIsWeb.
class BiometricService {
  late final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isDeviceSupported() async {
    if (kIsWeb) return false;
    return _auth.isDeviceSupported();
  }

  Future<List<BiometricType>> availableBiometrics() async {
    if (kIsWeb) return <BiometricType>[];
    return _auth.getAvailableBiometrics();
  }

  /// biometricOnly: false -> kredensial perangkat (PIN/pola/password) tetap
  /// diterima bila sensor biometrik tidak tersedia.
  Future<bool> authenticate({required String reason}) async {
    if (kIsWeb) return true; // bypass Web saja; Android release tetap verifikasi
    final supported = await _auth.isDeviceSupported();
    if (!supported) return false;
    return _auth.authenticate(
      localizedReason: reason,
      options: const AuthenticationOptions(
        biometricOnly: false,
        stickyAuth: true,
        useErrorDialogs: true,
      ),
    );
  }
}