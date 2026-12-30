import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'galat_api.dart';
import 'model_login.dart';

/// Klien HTTP untuk endpoint login (`POST /api/v1/auth/login`, API-1).
class KlienLogin {
  KlienLogin({
    required String alamatServer,
    http.Client? httpClient,
    this.batasWaktu = const Duration(seconds: 15),
  }) : _alamatDasar = _rapikanAlamat(alamatServer),
       _httpClient = httpClient ?? http.Client(),
       _kelolaClientSendiri = httpClient == null;

  static const String _jalurLogin = '/api/v1/auth/login';

  final String _alamatDasar;
  final http.Client _httpClient;
  final bool _kelolaClientSendiri;

  /// Batas waktu tunggu satu permintaan HTTP.
  final Duration batasWaktu;

  /// Mengirim permintaan login Android ke server dan mengembalikan [JawabanLogin].
  ///
  /// Melempar [GalatServer] bila server menjawab status galat sesuai kontrak
  /// (seperti 400, 401, 403, 423, 429, 500), atau [GalatKomunikasi] bila server
  /// tidak terjangkau, batas waktu habis, atau jawaban tidak sesuai kontrak.
  Future<JawabanLogin> login({
    required String namaPengguna,
    required String kataSandi,
  }) async {
    final uri = Uri.parse('$_alamatDasar$_jalurLogin');
    final permintaan = PermintaanLogin(
      namaPengguna: namaPengguna,
      kataSandi: kataSandi,
      platform: PermintaanLogin.platformAndroid,
    );

    final http.Response response;
    try {
      response = await _httpClient
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(permintaan.keJson()),
          )
          .timeout(batasWaktu);
    } on TimeoutException {
      throw const GalatKomunikasi(
        jenis: JenisGalatKomunikasi.batasWaktuHabis,
        pesan: 'Waktu tunggu habis. Periksa koneksi lalu coba lagi.',
      );
    } on http.ClientException {
      throw const GalatKomunikasi(
        jenis: JenisGalatKomunikasi.tidakTerjangkau,
        pesan: 'Server tidak dapat dijangkau. Periksa koneksi jaringan.',
      );
    } on Exception {
      // Menangkap galat jaringan lain dari platform (misalnya SocketException).
      throw const GalatKomunikasi(
        jenis: JenisGalatKomunikasi.tidakTerjangkau,
        pesan: 'Server tidak dapat dijangkau. Periksa koneksi jaringan.',
      );
    }

    final json = _bacaObjekJson(response);

    if (response.statusCode == 200) {
      try {
        final jawaban = JawabanLogin.dariJson(json);
        if (jawaban.token == null || jawaban.token!.isEmpty) {
          throw const FormatException('Token wajib ada untuk login Android.');
        }
        return jawaban;
      } on FormatException {
        throw GalatKomunikasi(
          jenis: JenisGalatKomunikasi.jawabanTidakSah,
          status: response.statusCode,
          pesan: 'Jawaban login dari server tidak sesuai kontrak.',
        );
      }
    }

    final GalatServer galatServer;
    try {
      galatServer = GalatServer.dariJson(response.statusCode, json);
    } on FormatException {
      throw GalatKomunikasi(
        jenis: JenisGalatKomunikasi.jawabanTidakSah,
        status: response.statusCode,
        pesan: 'Jawaban galat dari server tidak sesuai kontrak.',
      );
    }
    throw galatServer;
  }

  /// Menutup [http.Client] bila dibuat sendiri oleh klien ini.
  void tutup() {
    if (_kelolaClientSendiri) {
      _httpClient.close();
    }
  }

  @override
  String toString() => 'KlienLogin(alamatServer: $_alamatDasar)';

  static Map<String, Object?> _bacaObjekJson(http.Response response) {
    final Object? dataMentah;
    try {
      final teks = utf8.decode(response.bodyBytes);
      dataMentah = jsonDecode(teks);
    } on FormatException {
      throw GalatKomunikasi(
        jenis: JenisGalatKomunikasi.jawabanTidakSah,
        status: response.statusCode,
        pesan: 'Jawaban server bukan JSON yang sah.',
      );
    }

    if (dataMentah is! Map<Object?, Object?>) {
      throw GalatKomunikasi(
        jenis: JenisGalatKomunikasi.jawabanTidakSah,
        status: response.statusCode,
        pesan: 'Jawaban server harus berupa objek JSON.',
      );
    }

    final hasil = <String, Object?>{};
    for (final entry in dataMentah.entries) {
      final kunci = entry.key;
      if (kunci is! String) {
        throw GalatKomunikasi(
          jenis: JenisGalatKomunikasi.jawabanTidakSah,
          status: response.statusCode,
          pesan: 'Kunci objek JSON harus berupa teks.',
        );
      }
      hasil[kunci] = entry.value;
    }
    return hasil;
  }

  static String _rapikanAlamat(String alamatServer) {
    var dasar = alamatServer.trim();
    while (dasar.endsWith('/')) {
      dasar = dasar.substring(0, dasar.length - 1);
    }
    final uri = Uri.tryParse(dasar);
    final skemaSah =
        uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
    if (dasar.isEmpty || !skemaSah || uri.host.isEmpty) {
      throw ArgumentError.value(
        alamatServer,
        'alamatServer',
        'Alamat server harus berupa URL http atau https yang sah.',
      );
    }
    return dasar;
  }
}
