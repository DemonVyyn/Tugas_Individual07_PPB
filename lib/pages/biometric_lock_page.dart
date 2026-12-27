import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';

/// [BIOMETRIC APP LOCK] Akses Dashboard ditahan sampai verifikasi berhasil.
class BiometricLockPage extends StatelessWidget {
  final String username;
  final String? message;

  const BiometricLockPage({super.key, required this.username, this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.fingerprint, size: 88, color: Color(0xFF1F3A5F)),
              const SizedBox(height: 20),
              const Text(
                'Sesi Terkunci',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Halo, $username. Verifikasi sidik jari / FaceID / PIN '
                'untuk melanjutkan auto-login.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              if (message != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Text(message!, textAlign: TextAlign.center),
                ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: () => context.read<AuthCubit>().unlockWithBiometric(),
                icon: const Icon(Icons.lock_open),
                label: const Text('Buka Kunci dengan Biometrik / PIN'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1F3A5F),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => context.read<AuthCubit>().logout(),
                icon: const Icon(Icons.logout),
                label: const Text('Keluar & Hapus Sesi'),
              ),
              const SizedBox(height: 24),
              BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  if (state is AuthLocked) {
                    return const Text(
                      'Akses ke halaman utama ditahan hingga otentikasi berhasil.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
