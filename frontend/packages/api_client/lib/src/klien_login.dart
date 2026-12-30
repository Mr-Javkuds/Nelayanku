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
    final response = await _kirim(
      'POST',
      '/api/v1/auth/login',
      statusSukses: 200,
      isiJson: {
        'nama_pengguna': namaPengguna,
        'kata_sandi': kataSandi,
        'platform': platform.nilai,
      },
    );
    return _bacaJson(
      response,
      (json) => JawabanLogin.dariJson(json, platform: platform),
    );
  }

  Future<AkunSaya> ambilAkunSaya({String? token}) async {
    final response = await _kirim(
      'GET',
      '/api/v1/auth/saya',
      statusSukses: 200,
      headerTambahan: _headerSesi(token),
    );
    return _bacaJson(response, AkunSaya.dariJson);
  }

  Future<void> logout({String? token}) async {
    await _kirim(
      'POST',
      '/api/v1/auth/logout',
      statusSukses: 204,
      headerTambahan: _headerSesi(token, perluAntiCsrf: true),
    );
  }

  Map<String, String> _headerSesi(String? token, {bool perluAntiCsrf = false}) {
    switch (platform) {
      case PlatformLogin.android:
        if (token == null || token.trim().isEmpty) {
          throw const GalatPermintaan(
            pesan: 'Token wajib diisi untuk sesi Android.',
          );
        }
        return {'Authorization': 'Bearer $token'};
      case PlatformLogin.web:
        return perluAntiCsrf ? const {'X-NelayanKU-Web': '1'} : const {};
    }
  }

  T _bacaJson<T>(
    http.Response response,
    T Function(Map<String, dynamic>) pengurai,
  ) {
    try {
      final json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return pengurai(json);
    } catch (_) {
      throw GalatKomunikasi(
        jenis: JenisGalatKomunikasi.jawabanTidakSah,
        status: response.statusCode,
        pesan: 'Jawaban server tidak dapat dibaca.',
      );
    }
  }

  Future<http.Response> _kirim(
    String metode,
    String jalur, {
    required int statusSukses,
    Map<String, String> headerTambahan = const {},
    Object? isiJson,
  }) async {
    if (metode != 'GET' && metode != 'POST') {
      throw ArgumentError.value(metode, 'metode');
    }
    final alamat = alamatServer.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$alamat$jalur');
    final header = {
      'Accept': 'application/json',
      if (isiJson != null) 'Content-Type': 'application/json; charset=utf-8',
      ...headerTambahan,
    };

    final http.Response response;
    try {
      // Web disajikan dari alamat sama (TEK-2); browser mengelola cookie
      // sendiri tanpa withCredentials atau pustaka browser.
      response =
          await (metode == 'GET'
                  ? _httpClient.get(uri, headers: header)
                  : _httpClient.post(
                      uri,
                      headers: header,
                      body: isiJson == null ? null : jsonEncode(isiJson),
                    ))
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
