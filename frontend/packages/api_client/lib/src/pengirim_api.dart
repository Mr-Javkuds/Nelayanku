import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'galat_api.dart';
import 'model_login.dart';

class PengirimApi {
  PengirimApi({
    required this.alamatServer,
    required this.platform,
    http.Client? httpClient,
    this.batasWaktu = const Duration(seconds: 15),
  }) : _httpClient = httpClient ?? http.Client();

  final String alamatServer;
  final PlatformLogin platform;
  final http.Client _httpClient;
  final Duration batasWaktu;

  Map<String, String> headerSesi(String metode, {String? token}) {
    if (metode != 'GET' && metode != 'POST' && metode != 'PATCH') {
      throw ArgumentError.value(metode, 'metode');
    }
    switch (platform) {
      case PlatformLogin.android:
        if (token == null || token.trim().isEmpty) {
          throw const GalatPermintaan(
            pesan: 'Token wajib diisi untuk sesi Android.',
          );
        }
        return {'Authorization': 'Bearer $token'};
      case PlatformLogin.web:
        return metode == 'POST' || metode == 'PATCH'
            ? const {'X-NelayanKU-Web': '1'}
            : const {};
    }
  }

  T bacaJson<T>(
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

  Future<http.Response> kirim(
    String metode,
    String jalur, {
    required int statusSukses,
    Map<String, String> headerTambahan = const {},
    Object? isiJson,
  }) async {
    if (metode != 'GET' && metode != 'POST' && metode != 'PATCH') {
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
      final isi = isiJson == null ? null : jsonEncode(isiJson);
      // Web disajikan dari alamat sama (TEK-2); browser mengelola cookie
      // sendiri tanpa withCredentials atau pustaka browser.
      final permintaan = switch (metode) {
        'GET' => _httpClient.get(uri, headers: header),
        'POST' => _httpClient.post(uri, headers: header, body: isi),
        _ => _httpClient.patch(uri, headers: header, body: isi),
      };
      response = await permintaan.timeout(batasWaktu);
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
