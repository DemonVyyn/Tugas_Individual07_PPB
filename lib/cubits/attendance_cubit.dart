import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

/// Satu baris bukti verifikasi aset lapangan.
final class VerificationRecord {
  final String assetCode;
  final String photoPath;
  final Uint8List photoBytes;
  final double latitude;
  final double longitude;
  final double accuracy;
  final DateTime capturedAt;
  final String username;

  const VerificationRecord({
    required this.assetCode,
    required this.photoPath,
    required this.photoBytes,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.capturedAt,
    required this.username,
  });
}

final class AttendanceState {
  final List<VerificationRecord> records;
  const AttendanceState({this.records = const []});
}

/// [OUTPUT] Menyimpan riwayat verifikasi aset selama sesi berjalan.
class AttendanceCubit extends Cubit<AttendanceState> {
  AttendanceCubit() : super(const AttendanceState());

  void addRecord(VerificationRecord record) {
    emit(AttendanceState(records: [record, ...state.records]));
  }

  void clear() => emit(const AttendanceState());
}