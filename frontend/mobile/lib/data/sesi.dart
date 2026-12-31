import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../app/peran.dart';

/// Data pengguna yang sedang masuk (SRS-F01).
class Sesi {
  const Sesi({
    required this.token,
    required this.peran,
    required this.idPengguna,
    required this.namaLengkap,
    this.idKapal,
    required this.kedaluwarsa,
  });

  factory Sesi.dariJson(Map<String, dynamic> json) => Sesi(
    token: _teksWajib(json, 'token'),
    peran: Peran.values.byName(json['peran'] as String),
    idPengguna: _teksWajib(json, 'id_pengguna'),
    namaLengkap: _teksWajib(json, 'nama_lengkap'),
    idKapal: json['id_kapal'] as String?,
    kedaluwarsa: DateTime.parse(json['kedaluwarsa'] as String).toUtc(),
  );

  final String token;
  final Peran peran;
  final String idPengguna;
  final String namaLengkap;
  final String? idKapal;

  /// Waktu sesi berakhir, dalam UTC.
  final DateTime kedaluwarsa;

  Map<String, Object?> keJson() => {
    'token': token,
    'peran': peran.name,
    'id_pengguna': idPengguna,
    'nama_lengkap': namaLengkap,
    'id_kapal': idKapal,
    'kedaluwarsa': kedaluwarsa.toUtc().toIso8601String(),
  };

  /// Token sengaja tidak ditampilkan agar tidak bocor ke log (SEC-7).
  @override
  String toString() =>
      'Sesi(peran: ${peran.name}, idPengguna: $idPengguna, '
      'idKapal: $idKapal, kedaluwarsa: $kedaluwarsa)';

  static String _teksWajib(Map<String, dynamic> json, String kunci) {
    final nilai = json[kunci];
    if (nilai is String && nilai.trim().isNotEmpty) return nilai;
    throw FormatException('Data sesi tidak valid: $kunci');
  }
}

/// Menyimpan sesi di penyimpanan terenkripsi perangkat (SEC-7).
class PenyimpananSesi {
  const PenyimpananSesi([this._penyimpanan = const FlutterSecureStorage()]);

  static const String kunciSesi = 'sesi_pengguna';
  final FlutterSecureStorage _penyimpanan;

  Future<void> simpan(Sesi sesi) =>
      _penyimpanan.write(key: kunciSesi, value: jsonEncode(sesi.keJson()));

  /// Mengembalikan `null` bila sesi tidak ada atau tidak bisa dibaca.
  Future<Sesi?> baca() async {
    try {
      final isi = await _penyimpanan.read(key: kunciSesi);
      if (isi == null) return null;
      return Sesi.dariJson(jsonDecode(isi) as Map<String, dynamic>);
    } catch (_) {
      // Tanpa tipe agar Exception dan Error sama-sama tertangkap.
      try {
        await hapus();
      } catch (_) {
        // Gagal menghapus tidak boleh menghalangi pengguna masuk ulang.
      }
      return null;
    }
  }

  Future<void> hapus() => _penyimpanan.delete(key: kunciSesi);
}
