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
    this.namaPengguna,
    this.idKapal,
    this.namaKapal,
    required this.kedaluwarsa,
  });

  factory Sesi.dariJson(Map<String, dynamic> json) => Sesi(
    token: json['token'] as String,
    peran: Peran.values.byName(json['peran'] as String),
    idPengguna: json['id_pengguna'] as String,
    namaLengkap: json['nama_lengkap'] as String,
    namaPengguna: json['nama_pengguna'] as String?,
    idKapal: json['id_kapal'] as String?,
    namaKapal: json['nama_kapal'] as String?,
    kedaluwarsa: DateTime.parse(json['kedaluwarsa'] as String).toUtc(),
  );

  final String token;
  final Peran peran;
  final String idPengguna;
  final String namaLengkap;
  final String? namaPengguna;
  final String? idKapal;
  final String? namaKapal;

  /// Waktu sesi berakhir, dalam UTC.
  final DateTime kedaluwarsa;

  Map<String, Object?> keJson() => {
    'token': token,
    'peran': peran.name,
    'id_pengguna': idPengguna,
    'nama_lengkap': namaLengkap,
    'nama_pengguna': namaPengguna,
    'id_kapal': idKapal,
    'nama_kapal': namaKapal,
    'kedaluwarsa': kedaluwarsa.toUtc().toIso8601String(),
  };

  /// Token sengaja tidak ditampilkan agar tidak bocor ke log (SEC-7).
  @override
  String toString() =>
      'Sesi(peran: ${peran.name}, idPengguna: $idPengguna, '
      'idKapal: $idKapal, kedaluwarsa: $kedaluwarsa)';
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
    final String? isi;
    try {
      // Jangan hapus sesi saat gagal baca: Nelayan offline tidak bisa login ulang.
      isi = await _penyimpanan.read(
        key: kunciSesi,
        aOptions: const AndroidOptions(resetOnError: false),
      );
    } catch (_) {
      return null;
    }
    if (isi == null) return null;
    try {
      return Sesi.dariJson(jsonDecode(isi) as Map<String, dynamic>);
    } catch (_) {
      try {
        await hapus();
      } catch (_) {}
      return null;
    }
  }

  Future<void> hapus() => _penyimpanan.delete(key: kunciSesi);
}
