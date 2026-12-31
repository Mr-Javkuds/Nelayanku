import 'package:flutter/foundation.dart';

import 'galat.dart';
import 'sesi.dart';

/// Pengganti server selama server belum tersedia.
///
/// Tidak memeriksa sandi sungguhan: `admin.sistem` diterima dengan sandi apa
/// pun yang panjangnya minimal 8. Karena itu login selalu ditolak di build
/// rilis. Hapus berkas ini setelah server tersedia.
class LayananSesiTiruan implements LayananSesi {
  LayananSesiTiruan({
    this.jeda = const Duration(milliseconds: 600),
    this.jam = DateTime.now,
    this.rilis = kReleaseMode,
  });

  static const _admin = 'admin.sistem';
  static const _namaAdmin = 'Admin Sistem';
  static const _bukanAdmin = {
    'budi.pengelola',
    'sutrisno.nakhoda',
    'wati.pengelola',
  };
  static const _batasGagal = 5;
  static const _lamaTerkunci = Duration(minutes: 15);
  static const _terkunci = GalatLayanan(
    kode: 'AKUN_TERKUNCI',
    pesan: 'Akun terkunci sementara. Coba lagi dalam 15 menit.',
  );

  /// Meniru waktu tunggu jaringan.
  final Duration jeda;
  final DateTime Function() jam;
  final bool rilis;

  int _gagal = 0;
  DateTime? _terkunciHingga;

  @override
  Future<String> masuk({
    required String namaPengguna,
    required String kataSandi,
  }) async {
    if (rilis) {
      throw const GalatLayanan(
        kode: 'LOGIN_BELUM_TERSEDIA',
        pesan: 'Login belum tersedia di versi ini.',
      );
    }
    await Future<void>.delayed(jeda);

    final terkunciHingga = _terkunciHingga;
    if (namaPengguna == _admin && terkunciHingga != null) {
      if (jam().isBefore(terkunciHingga)) throw _terkunci;
      _terkunciHingga = null;
      _gagal = 0;
    }

    final sandiCocok = kataSandi.length >= 8;
    if (sandiCocok && _bukanAdmin.contains(namaPengguna)) {
      throw const GalatLayanan(
        kode: 'PLATFORM_TIDAK_SESUAI',
        pesan: 'Gunakan aplikasi yang sesuai untuk peran Anda.',
      );
    }
    if (sandiCocok && namaPengguna == _admin) {
      _gagal = 0;
      return _namaAdmin;
    }

    if (namaPengguna == _admin && ++_gagal >= _batasGagal) {
      _terkunciHingga = jam().add(_lamaTerkunci);
      throw _terkunci;
    }
    throw const GalatLayanan(
      kode: 'KREDENSIAL_SALAH',
      pesan: 'Nama pengguna atau kata sandi salah',
    );
  }

  /// Tidak ada sesi yang disimpan, jadi muat ulang selalu meminta login.
  @override
  Future<String?> pulihkan() async => null;

  @override
  Future<void> keluar() => Future<void>.delayed(jeda);
}
