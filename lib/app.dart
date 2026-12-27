import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/dio_client.dart';
import 'core/secure_storage_service.dart';
import 'cubits/attendance_cubit.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/auth_state.dart';
import 'pages/biometric_lock_page.dart';
import 'pages/login_page.dart';
import 'pages/profile_native_page.dart';
import 'repositories/auth_repository.dart';
import 'services/biometric_service.dart';
import 'services/native_feature_service.dart';

// ============================================================
// Palet tampilan (selaras dengan ikon launcher & laporan)
// ============================================================
const _navy = Color(0xFF1F3A5F);
const _navyDeep = Color(0xFF14283F);
const _gold = Color(0xFFB08D57);
const _teal = Color(0xFF137A82);
const _ink = Color(0xFF243447);
const _muted = Color(0xFF5A6B7F);
const _line = Color(0xFFD8DFE8);

/// Root aplikasi: komposisi dependency (core -> repository -> cubit -> UI).
class SmartFieldApp extends StatefulWidget {
  const SmartFieldApp({super.key});

  @override
  State<SmartFieldApp> createState() => _SmartFieldAppState();
}

class _SmartFieldAppState extends State<SmartFieldApp> {
  late final SecureStorageService _storage;
  late final DioClient _dioClient;
  late final AuthRepository _authRepository;
  late final AuthCubit _authCubit;
  late final BiometricService _biometricService;
  late final NativeFeatureService _nativeFeatureService;

  @override
  void initState() {
    super.initState();
    _storage = SecureStorageService();
    // Callback terpusat 401 -> AuthCubit.redirect ke LoginPage.
    _dioClient = DioClient(
      storage: _storage,
      onSessionExpired: () => _authCubit.notifySessionExpired(),
    );
    _authRepository = AuthRepository(
      _dioClient.dio,
      _storage,
      _dioClient.authInterceptor,
    );
    _biometricService = BiometricService();
    _nativeFeatureService = NativeFeatureService();
    _authCubit = AuthCubit(_authRepository, _biometricService);
    _authCubit.checkSession(); // Auto-login saat aplikasi dibuka
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<DioClient>.value(value: _dioClient),
        RepositoryProvider<AuthRepository>.value(value: _authRepository),
        RepositoryProvider<NativeFeatureService>.value(
            value: _nativeFeatureService),
        RepositoryProvider<BiometricService>.value(value: _biometricService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: _authCubit),
          BlocProvider<AttendanceCubit>(create: (_) => AttendanceCubit()),
        ],
        child: MaterialApp(
          title: 'Smart Field Attendance',
          debugShowCheckedModeBanner: false, // Finalisasi: bebas banner DEBUG
          themeMode: ThemeMode.light,
          theme: _AppTheme.light(),
          // Latar gradien lembut untuk seluruh halaman (Scaffold transparan).
          builder: (context, child) => _AppBackdrop(child: child),
          home: const AuthGate(),
        ),
      ),
    );
  }
}

// ============================================================
// Tema global
// ============================================================
abstract final class _AppTheme {
  static ThemeData light() {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
    final scheme = ColorScheme.fromSeed(
      seedColor: _navy,
      brightness: Brightness.light,
      primary: _navy,
      onPrimary: Colors.white,
      secondary: _gold,
      onSecondary: Colors.white,
      tertiary: _teal,
      surface: Colors.white,
      error: const Color(0xFFB3261E),
    );

    final radius = BorderRadius.circular(14);

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      cardColor: Colors.white,
      splashFactory:
          kIsWeb ? InkRipple.splashFactory : InkSparkle.splashFactory,
      textTheme: _textTheme(base.textTheme),
      iconTheme: const IconThemeData(color: _navy),
      appBarTheme: AppBarTheme(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
        ),
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.3,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius),
          elevation: 3,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.3),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius),
          side: BorderSide(color: _navy.withOpacity(0.35)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle:
              const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: const TextStyle(color: _muted, fontSize: 13),
        hintStyle: TextStyle(color: _muted.withOpacity(0.8)),
        prefixIconColor: _navy,
        suffixIconColor: _muted,
        border: OutlineInputBorder(
            borderRadius: radius, borderSide: const BorderSide(color: _line)),
        enabledBorder: OutlineInputBorder(
            borderRadius: radius, borderSide: const BorderSide(color: _line)),
        focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: const BorderSide(color: _navy, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: scheme.error)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: scheme.error, width: 2)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _navyDeep,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: radius),
        contentTextStyle:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: _navy,
        textColor: _ink,
        minVerticalPadding: 10,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: _gold),
      dividerTheme:
          const DividerThemeData(color: _line, thickness: 1, space: 1),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: OpenUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
          TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextTheme _textTheme(TextTheme t) => t.copyWith(
        headlineSmall: t.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800, color: _navy, letterSpacing: -0.3),
        titleLarge:
            t.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: _navy),
        titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        bodyMedium: t.bodyMedium?.copyWith(height: 1.45, color: _ink),
        bodySmall: t.bodySmall?.copyWith(height: 1.4, color: _muted),
        labelLarge: t.labelLarge
            ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.4),
      );
}

/// Latar belakang gradien biru → krem lembut di belakang seluruh Scaffold.
class _AppBackdrop extends StatelessWidget {
  final Widget? child;
  const _AppBackdrop({this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFF4F8FC),
            Color(0xFFEAF1F8),
            Color(0xFFFBF6ED),
          ],
        ),
      ),
      child: child,
    );
  }
}

// ============================================================
// [OUTPUT] Gerbang navigasi berdasarkan state siklus hidup sesi.
// ============================================================
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Widget _pageFor(AuthState state) {
    if (state is AuthInitial || state is AuthLoading) return const _SplashGate();
    if (state is AuthLocked) {
      return BiometricLockPage(
          username: state.username, message: state.message);
    }
    if (state is AuthAuthenticated) {
      return ProfileNativePage(username: state.username);
    }
    return const LoginPage();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        // Pesan 'Sesi berakhir' saat simulasi HTTP 401 / auto-logout.
        if (state is AuthUnauthenticated && state.message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.lock_clock_outlined,
                        color: _gold, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text(state.message!)),
                  ],
                ),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                backgroundColor: _navyDeep,
                margin: const EdgeInsets.all(16),
              ),
            );
        }
      },
      builder: (context, state) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOut,
        child: KeyedSubtree(
          key: ValueKey<Type>(state.runtimeType),
          child: _pageFor(state),
        ),
      ),
    );
  }
}

/// Layar muat saat pengecekan sesi (auto-login) berjalan.
class _SplashGate extends StatelessWidget {
  const _SplashGate();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SplashLogo(),
            SizedBox(height: 22),
            Text(
              'Smart Field Attendance',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                  letterSpacing: 0.2),
            ),
            SizedBox(height: 6),
            Text('Menyiapkan sesi aman…',
                style: TextStyle(fontSize: 12.5, color: _muted)),
            SizedBox(height: 22),
            SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashLogo extends StatelessWidget {
  const _SplashLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[_navy, _teal],
        ),
        boxShadow: [
          BoxShadow(
            color: _navy.withOpacity(0.28),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: const Icon(Icons.verified_user_rounded,
          color: Colors.white, size: 48),
    );
  }
}