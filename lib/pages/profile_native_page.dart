import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/dio_client.dart';
import '../cubits/attendance_cubit.dart';
import '../cubits/auth_cubit.dart';
import '../repositories/auth_repository.dart';
import 'verification_page.dart';

/// [OUTPUT] Dashboard sesi + uji interceptor/401 + riwayat verifikasi aset.
/// Berkas ini merupakan perluasan dari profile_native_page.dart pada modul.
class ProfileNativePage extends StatefulWidget {
  final String username;
  const ProfileNativePage({super.key, required this.username});

  @override
  State<ProfileNativePage> createState() => _ProfileNativePageState();
}

class _ProfileNativePageState extends State<ProfileNativePage> {
  String _probeStatus = 'Belum diuji';

  Future<void> _probe() async {
    setState(() => _probeStatus = 'Memanggil endpoint terproteksi...');
    try {
      final code = await context.read<AuthRepository>().probeProtectedEndpoint();
      if (!mounted) return;
      setState(() => _probeStatus =
          'HTTP $code · Authorization: Bearer <token> disuntikkan otomatis');
    } catch (e) {
      if (!mounted) return;
      setState(() => _probeStatus = 'Request gagal: periksa koneksi internet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Sesi & Aset'),
        backgroundColor: const Color(0xFF1F3A5F),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: const Color(0xFF1F3A5F),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('SESI AKTIF',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text(
                      widget.username,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Icon(Icons.lock, color: Color(0xFFB08D57), size: 16),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'JWT tersimpan terenkripsi · Android Keystore / iOS Keychain',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Session Management',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _probe,
              icon: const Icon(Icons.http),
              label: const Text('Uji Request Terproteksi (Bearer Token)'),
            ),
            const SizedBox(height: 4),
            Text(_probeStatus,
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 12),
            // [SIMULASI 401] -> AuthInterceptor menghapus token & redirect Login.
            FilledButton.icon(
              onPressed: () =>
                  context.read<DioClient>().simulateExpiredSession(),
              icon: const Icon(Icons.error_outline),
              label: const Text('Simulasi Token Expired (401)'),
              style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            ),
            const SizedBox(height: 24),
            const Text('Fitur Native & Aset',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => VerificationPage(username: widget.username),
                ),
              ),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Buka Verifikasi Lapangan / Aset'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1F3A5F),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Riwayat Verifikasi Aset',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                BlocBuilder<AttendanceCubit, AttendanceState>(
                  builder: (context, state) => Text('${state.records.length} data'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            BlocBuilder<AttendanceCubit, AttendanceState>(
              builder: (context, state) {
                if (state.records.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Belum ada verifikasi aset pada sesi ini.'),
                    ),
                  );
                }
                return Column(
                  children: state.records.map((r) {
                    return Card(
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.memory(
                            r.photoBytes,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.broken_image),
                          ),
                        ),
                        title: Text(r.assetCode),
                        subtitle: Text(
                          '${r.latitude.toStringAsFixed(5)}, ${r.longitude.toStringAsFixed(5)} '
                          '· ±${r.accuracy.toStringAsFixed(1)} m\n'
                          '${r.capturedAt.toString().substring(0, 19)} · ${r.username}',
                        ),
                        isThreeLine: true,
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}