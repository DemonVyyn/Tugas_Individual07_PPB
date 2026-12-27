# Smart Field Attendance & Asset App

Tugas Individual 07 (Mandiri) — **Pemrograman Perangkat Bergerak (Flutter)**,
Fase 3: Implementasi & Finalisasi, Pertemuan 11.

Aplikasi presensi/verifikasi lapangan terotentikasi yang menggabungkan:
JWT Auth + FlutterSecureStorage (auto-login), Dio AuthInterceptor + simulasi
HTTP 401, Kamera & GPS dengan runtime permission, Biometric App Lock,
serta finalisasi build release.

---

## 1. Prasyarat

| Komponen | Versi minimum |
|---|---|
| Flutter SDK | >= 3.19 |
| Dart SDK | >= 3.3 |
| Perangkat uji | Fisik (USB Debugging) dengan Google Play Services, GPS, dan PIN/sidik jari aktif |

Emulator: aktifkan **Virtual Scene Camera** dan **Extended Controls → Location**.

## 2. Instalasi & Menjalankan

```bash
# Jika folder platform belum lengkap, jalankan sekali:
flutter create --platforms=android,ios --org id.ac.kampus --project-name smart_field_attendance_app .

cp .env.example .env
flutter pub get
dart run flutter_launcher_icons            # generates ikon launcher kustom
flutter run                               # debug
flutter analyze                           # static check
```

> `flutter create ... .` hanya bila folder platform belum ada. Jika dijalankan
> ulang, pastikan kembali `applicationId`/`namespace` =
> `id.ac.kampus.smart_field_attendance` dan `MainActivity.kt` tetap
> `FlutterFragmentActivity` (konfigurasi di repo ini sudah benar).

Kredensial uji FakeStore API:

```
POST https://fakestoreapi.com/auth/login
username : mor_2314
password : 83r5^_
```

Tombol **"Gunakan kredensial uji FakeStore"** pada LoginPage mengisi otomatis.

## 3. Struktur Direktori (sesuai Langkah 1 modul)

```
lib/
├── core/
│   ├── secure_storage_service.dart   # Enkripsi token (Keystore/Keychain)
│   ├── auth_interceptor.dart         # Injeksi Bearer Token & penanganan 401
│   ├── dio_client.dart               # HTTP Client terpusat
│   └── env_config.dart               # Pembaca .env
├── services/
│   ├── native_feature_service.dart   # Abstraksi Kamera (ImagePicker) & GPS (Geolocator)
│   └── biometric_service.dart        # local_auth (sidik jari/FaceID/PIN)
├── repositories/
│   └── auth_repository.dart          # Proses Login, Cek Sesi, Logout
├── cubits/
│   ├── auth_state.dart / auth_cubit.dart      # State siklus hidup sesi
│   └── attendance_cubit.dart                 # Riwayat verifikasi aset
├── pages/
│   ├── login_page.dart
│   ├── biometric_lock_page.dart
│   ├── profile_native_page.dart      # Dashboard sesi + uji 401 + riwayat aset
│   └── verification_page.dart        # Foto bukti + koordinat GPS
├── app.dart                          # DI, AuthGate, tema, debugShowCheckedModeBanner: false
└── main.dart
```

## 4. Alur Utama & Cara Uji (A. Spesifikasi Teknis Wajib)

| # | Skenario uji | Hasil yang diharapkan |
|---|---|---|
| 1 | Login dengan form kosong, lalu kredensial benar | Validasi menolak input kosong; token JWT tersimpan terenkripsi; masuk Dashboard |
| 1 | **Kill app** lalu buka kembali | `checkSession()` menemukan token → auto-login (tidak ada form login) |
| 2 | Tekan **"Uji Request Terproteksi (Bearer Token)"** | `AuthInterceptor.onRequest` menyisipkan `Authorization: Bearer <token>`; HTTP 200 |
| 2 | Tekan **"Simulasi Token Expired (401)"** | Token di Secure Storage terhapus, UI kembali ke Login dengan pesan **"Sesi berakhir"** |
| 3 | Buka **Verifikasi Lapangan / Aset**, ambil foto, rekam GPS | Preview foto (XFile→File), Latitude/Longitude/akurasi meter tampil; izin ditolak → pesan ramah, tidak force close |
| 4 | Setelah auto-login, pada layar **Sesi Terkunci** batalkan biometrik | Tetap di layar kunci; ulangi hingga verifikasi berhasil → Dashboard |
| 5 | Build release, install APK | Nama "Smart Field Attendance", ikon kustom, tanpa banner **DEBUG** |

Catatan simulasi 401: `DioClient.simulateExpiredSession()` memanggil jalur
`AuthInterceptor.handleExpiredSession()` yang **sama** dengan `onError` saat
respon 401 asli, sehingga pengujian dapat dilakukan tanpa server yang
sengaja mengembalikan 401.

## 5. Konfigurasi Native & Finalisasi

- `android/app/src/main/AndroidManifest.xml`: `INTERNET`, `CAMERA`,
  `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `USE_BIOMETRIC`.
- `ios/Runner/Info.plist`: `NSCameraUsageDescription`,
  `NSLocationWhenInUseUsageDescription`, `NSPhotoLibraryUsageDescription`,
  `NSFaceIDUsageDescription`.
- `MainActivity.kt` → `FlutterFragmentActivity` (syarat `local_auth`).
- `applicationId = id.ac.kampus.smart_field_attendance`, `minSdk = 23`.
- `.env` dikelola lewat `flutter_dotenv` (`EnvConfig`); `.env` dan keystore
  masuk `.gitignore`.
- Ikon: `assets/icon/app_icon.png` + `flutter_launcher_icons.yaml`.
- `debugShowCheckedModeBanner: false`, `debugPrint` hanya dalam `kDebugMode`,
  `LogInterceptor` tidak mencetak header (token tidak bocor ke log).

### Build rilis

```bash
flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols
# Output: build/app/outputs/flutter-apk/app-release.apk
```

Sebelum distribusi produksi, ganti `signingConfig = signingConfigs.getByName("debug")`
pada `android/app/build.gradle.kts` dengan upload-keystore resmi
(`android/key.properties`, tidak di-commit).

## 6. Format Pengumpulan B (checklist)

1. ✅ Dokumentasi langkah-langkah pengerjaan → lihat **Laporan_Tugas_Individual_07.pdf**.
2. ⬜ Tautan repositori GitHub **publik** → isi pada laporan, contoh:
   `https://github.com/<username>/smart-field-attendance-app`
   ```bash
   git init && git add . && git commit -m "Tugas Individual 07 - Smart Field Attendance"
   git remote add origin <URL-repo-publik> && git push -u origin main
   ```
3. ⬜ Tautan berkas `app-release.apk` hasil `flutter build apk --release`
   (unggah ke GitHub Release / Google Drive publik).
4. ⬜ Tautan video demonstrasi **YouTube**, maksimal 5 menit (naskah demo ada di laporan).
5. ⬜ Unggah laporan + tautan melalui **e-learning** pada tempat yang disediakan.

## 7. Dependensi

`dio ^5.7.0`, `flutter_bloc ^8.1.6`, `flutter_secure_storage ^9.2.2`,
`image_picker ^1.1.2`, `geolocator ^13.0.1`, `permission_handler ^11.3.1`,
`local_auth ^2.3.0`, `flutter_dotenv ^5.2.1`, `flutter_launcher_icons ^0.13.1`.
