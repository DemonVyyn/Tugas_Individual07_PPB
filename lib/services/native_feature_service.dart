import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

/// [PROSES] Service Layer terisolasi dari UI: Kamera/Galeri, GPS, dan izin runtime.
/// Mengembalikan XFile (bukan File) agar kompatibel Android/iOS/Web.
class NativeFeatureService {
  final ImagePicker _picker = ImagePicker();

  // 1. Fitur Native Kamera / Galeri
  Future<XFile?> capturePhoto({bool fromCamera = true}) async {
    // permission_handler_web tidak mengimplementasikan request() → dilewati di Web.
    if (fromCamera && !kIsWeb) {
      final status = await Permission.camera.status;
      if (!status.isGranted) {
        final result = await Permission.camera.request();
        if (!result.isGranted) {
          throw Exception(result.isPermanentlyDenied
              ? 'Izin kamera ditolak permanen. Buka Pengaturan Aplikasi untuk mengizinkan.'
              : 'Izin akses kamera ditolak oleh pengguna.');
        }
      }
    }

    return _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1080,
      imageQuality: 80, // Kompresi otomatis agar hemat bandwidth saat upload
    );
  }

  // 2. Fitur Native Geolocation (GPS) dengan Validasi Permission Lengkap
  Future<Position> getCurrentCoordinates() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Layanan GPS pada perangkat nonaktif. Silakan aktifkan GPS.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin akses lokasi ditolak oleh pengguna.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Izin lokasi ditolak permanen. Buka Pengaturan Aplikasi untuk mengizinkan.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  /// Membuka halaman pengaturan aplikasi saat izin ditolak permanen.
  Future<bool> openAppSettingsPage() async {
    if (kIsWeb) return false;
    return openAppSettings();
  }
}