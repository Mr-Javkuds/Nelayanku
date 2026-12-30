import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'galat_api.dart';
import 'model_login.dart';

class KlienLogin {
  KlienLogin({
    required this.alamatServer,
    required this.platform,
    http.Client? httpClient,
    this.batasWaktu = const Duration(seconds: 15),
  }) : _httpClient = httpClient ?? http.Client();

  final String alamatServer;
  final PlatformLogin platform;
  final http.Client _httpClient;
  final Duration batasWaktu;

  Future<JawabanLogin> login({
    required String namaPengguna,
    required String kataSandi,
  }) async {
    final response = await _kirimPost(
      '/api/v1/auth/login',
      statusSukses: 200,
      isiJson: {
        'nama_pengguna': namaPengguna,
        'kata_sandi': kataSandi,
        'platform': platform.nilai,
      },
    );
    try {
      final json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return JawabanLogin.dariJson(json, platform: platform);
    } catch (_) {
      throw GalatKomunikasi(
        jenis: JenisGalatKomunikasi.jawabanTidakSah,
        status: response.statusCode,
        pesan: 'Jawaban server tidak dapat dibaca.',
      );
    }
  }

  Future<void> logout({String? token}) async {
    final Map<String, String> header;
    switch (platform) {
      case PlatformLogin.android:
        if (token == null || token.trim().isEmpty) {
          throw const GalatPermintaan(
            pesan: 'Token wajib diisi untuk logout Android.',
          );
        }
        header = {'Authorization': 'Bearer $token'};
      case PlatformLogin.web:
        header = const {'X-NelayanKU-Web': '1'};
    }
    await _kirimPost(
      '/api/v1/auth/logout',
      statusSukses: 204,
      headerTambahan: header,
    );
  }

  Future<http.Response> _kirimPost(
    String jalur, {
    required int statusSukses,
    Map<String, String> headerTambahan = const {},
    Object? isiJson,
  }) async {
    final alamat = alamatServer.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$alamat$jalur');

    final http.Response response;
    try {
      // Web disajikan dari alamat sama (TEK-2); browser mengelola cookie
      // sendiri tanpa withCredentials atau pustaka browser.
      response = await _httpClient
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              if (isiJson != null)
                'Content-Type': 'application/json; charset=utf-8',
              ...headerTambahan,
            },
            body: isiJson == null ? null : jsonEncode(isiJson),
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

    if (response.statusCode == statusSukses) {
      return response;
    }

    // GalatServer dilempar di luar blok try agar tidak tertangkap sebagai jawabanTidakSah.
    final GalatServer galatServer;
    try {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        throw const FormatException();
      }
      final json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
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
