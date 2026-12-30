import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'galat_api.dart';
import 'model_login.dart';

class KlienLogin {
  KlienLogin({
    required this.alamatServer,
    http.Client? httpClient,
    this.batasWaktu = const Duration(seconds: 15),
  }) : _httpClient = httpClient ?? http.Client();

  final String alamatServer;
  final http.Client _httpClient;
  final Duration batasWaktu;

  Future<JawabanLogin> login({
    required String namaPengguna,
    required String kataSandi,
  }) async {
    final alamat = alamatServer.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$alamat/api/v1/auth/login');

    final http.Response response;
    try {
      response = await _httpClient
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'nama_pengguna': namaPengguna,
              'kata_sandi': kataSandi,
              'platform': 'ANDROID',
            }),
          )
          .timeout(batasWaktu);
    } on TimeoutException {
      throw const GalatKomunikasi(
        jenis: JenisGalatKomunikasi.batasWaktuHabis,
        pesan: 'Waktu tunggu habis. Coba lagi.',
      );
    } catch (_) {
      throw const GalatKomunikasi(
        jenis: JenisGalatKomunikasi.tidakTerjangkau,
        pesan: 'Server tidak dapat dijangkau. Periksa koneksi jaringan.',
      );
    }

    // GalatServer dilempar di luar blok try agar tidak tertangkap sebagai jawabanTidakSah.
    final GalatServer galatServer;
    try {
      final json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (response.statusCode == 200) {
        return JawabanLogin.dariJson(json);
      }
      galatServer = GalatServer.dariJson(response.statusCode, json);
    } catch (_) {
      throw GalatKomunikasi(
        jenis: JenisGalatKomunikasi.jawabanTidakSah,
        status: response.statusCode,
        pesan: 'Jawaban server tidak dapat dibaca.',
      );
    }
    throw galatServer;
  }
}
