sealed class AuthState {}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

/// Sesi tersimpan, namun akses ditahan sampai biometrik/PIN berhasil.
final class AuthLocked extends AuthState {
  final String username;
  final String? message;
  AuthLocked(this.username, {this.message});
}

final class AuthAuthenticated extends AuthState {
  final String username;
  AuthAuthenticated(this.username);
}

final class AuthUnauthenticated extends AuthState {
  final String? message;
  AuthUnauthenticated({this.message});
}
