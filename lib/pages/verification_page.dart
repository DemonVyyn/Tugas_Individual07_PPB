import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../cubits/attendance_cubit.dart';
import '../services/native_feature_service.dart';

/// [INPUT -> PROSES -> OUTPUT] Halaman Verifikasi Lapangan & Aset.
class VerificationPage extends StatefulWidget {
  final String username;
  const VerificationPage({super.key, required this.username});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final _formKey = GlobalKey<FormState>();
  final _assetCtrl = TextEditingController();
  XFile? _photo;
  Uint8List? _photoBytes;
  Position? _position;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _assetCtrl.dispose();
    super.dispose();
  }

  String _clean(Object e) => e.toString().replaceFirst('Exception: ', '');

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _busy = false;
    });
  }

  Future<void> _capturePhoto(bool fromCamera) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final file = await context
          .read<NativeFeatureService>()
          .capturePhoto(fromCamera: fromCamera);
      if (file != null) {
        final bytes = await file.readAsBytes(); // works on Web & mobile
        if (!mounted) return;
        setState(() {
          _photo = file;
          _photoBytes = bytes;
        });
      }
    } catch (e) {
      _fail(_clean(e));
      return;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _recordCoordinates() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final pos = await context
          .read<NativeFeatureService>()
          .getCurrentCoordinates();
      if (mounted) setState(() => _position = pos);
    } catch (e) {
      _fail(_clean(e));
      return;
    }
    if (mounted) setState(() => _busy = false);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_photoBytes == null) {
      _fail('Ambil foto bukti lapangan terlebih dahulu.');
      return;
    }
    if (_position == null) {
      _fail('Rekam koordinat GPS terlebih dahulu.');
      return;
    }
    context.read<AttendanceCubit>().addRecord(
          VerificationRecord(
            assetCode: _assetCtrl.text.trim(),
            photoPath: _photo!.path,
            photoBytes: _photoBytes!,
            latitude: _position!.latitude,
            longitude: _position!.longitude,
            accuracy: _position!.accuracy,
            capturedAt: DateTime.now(),
            username: widget.username,
          ),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Verifikasi aset berhasil disimpan.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Lapangan & Aset'),
        backgroundColor: const Color(0xFF1F3A5F),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'INPUT: Kode Aset + Foto Bukti + Titik Koordinat GPS',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _assetCtrl,
                decoration: const InputDecoration(
                  labelText: 'Kode / Nama Aset',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Kode aset tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 16),
              if (_busy) const LinearProgressIndicator(),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => _capturePhoto(true),
                      icon: const Icon(Icons.photo_camera),
                      label: const Text('Ambil Foto'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => _capturePhoto(false),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galeri'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // [OUTPUT] Preview foto hasil jepretan kamera.
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                clipBehavior: Clip.antiAlias,
                child: _photoBytes == null
                    ? const Center(
                        child: Text('Belum ada foto bukti',
                            style: TextStyle(color: Colors.black54)),
                      )
                    : Image.memory(_photoBytes!,
                        fit: BoxFit.cover, width: double.infinity),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _busy ? null : _recordCoordinates,
                icon: const Icon(Icons.my_location),
                label: const Text('Rekam Koordinat GPS'),
                style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1F3A5F)),
              ),
              const SizedBox(height: 12),
              // [OUTPUT] Latitude, Longitude, dan akurasi meter.
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _position == null
                      ? const Text('Koordinat GPS belum direkam.')
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Latitude  : ${_position!.latitude.toStringAsFixed(6)}'),
                            Text('Longitude : ${_position!.longitude.toStringAsFixed(6)}'),
                            Text('Akurasi   : ${_position!.accuracy.toStringAsFixed(1)} meter'),
                            Text('Waktu     : ${_position!.timestamp}'),
                          ],
                        ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(_error!,
                          style: TextStyle(color: Colors.red.shade900)),
                      TextButton.icon(
                        onPressed: () => context
                            .read<NativeFeatureService>()
                            .openAppSettingsPage(),
                        icon: const Icon(Icons.settings),
                        label: const Text('Buka Pengaturan Aplikasi'),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _busy ? null : _save,
                icon: const Icon(Icons.save),
                label: const Text('Simpan Verifikasi Aset'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFB08D57),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}