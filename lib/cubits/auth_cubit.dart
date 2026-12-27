import 'package:flutter_bloc/flutter_bloc.dart';

import '../repositories/auth_repository.dart';
import '../services/biometric_service.dart';
import 'auth_state.dart';

/// [OUTPUT] State management siklus hidup sesi.
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repo;
  final BiometricService _biometric;

  AuthCubit(this._repo, this._biometric) : super(AuthInitial());

  /// Dipanggil sekali saat aplikasi dibuka (checkSession -> auto-login).
  Future<void> checkSession() async {
    emit(AuthLoading());
    final user = await _repo.checkActiveSession();
    if (user == null) {
      emit(AuthUnauthenticated());
      return;
    }
    // [BIOMETRIC APP LOCK] Auto-login tidak langsung membuka Dashboard.
    emit(
      AuthLocked(
        user,
        message: 'Sesi tersimpan. Verifikasi biometrik/PIN untuk melanjutkan.',
      ),
    );
  }

  /// Gagal / dibatalkan -> tetap AuthLocked (akses halaman utama ditahan).
  Future<void> unlockWithBiometric() async {
    final current = state;
    if (current is! AuthLocked) return;
    try {
      final ok = await _biometric.authenticate(
        reason: 'Verifikasi untuk membuka Smart Field Attendance',
      );
      if (ok) {
        emit(AuthAuthenticated(current.username));
      } else {
        emit(
          AuthLocked(
            current.username,
            message: 'Verifikasi gagal/dibatalkan. Coba lagi untuk melanjutkan.',
          ),
        );
      }
    } catch (e) {
      emit(
        AuthLocked(
          current.username,
          message: 'Biometrik tidak tersedia pada perangkat ini.',
        ),
      );
    }
  }

  Future<void> login(String username, String password) async {
    emit(AuthLoading());
    try {
      await _repo.login(username, password);
      emit(AuthAuthenticated(username));
    } catch (e) {
      emit(
        AuthUnauthenticated(
          message: 'Login gagal: Periksa kredensial atau koneksi internet.',
        ),
      );
    }
  }

  Future<void> logout({String? reason}) async {
    await _repo.logout();
    emit(AuthUnauthenticated(message: reason));
  }

  /// Callback terpusat dari AuthInterceptor saat HTTP 401.
  void notifySessionExpired() => logout(reason: 'Sesi berakhir');
}
