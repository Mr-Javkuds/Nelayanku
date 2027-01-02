import 'package:http/http.dart' as http;

import 'model_login.dart';
import 'model_notifikasi.dart';
import 'pengirim_api.dart';

/// Klien notifikasi keterlambatan (API-9, `GET /api/v1/notifikasi`).
/// Khusus peran PENGELOLA.
class KlienNotifikasi {
  KlienNotifikasi({
    required this.alamatServer,
    required this.platform,
    http.Client? httpClient,
    this.batasWaktu = const Duration(seconds: 15),
  }) : _pengirim = PengirimApi(
         alamatServer: alamatServer,
         platform: platform,
         httpClient: httpClient,
         batasWaktu: batasWaktu,
       );

  final String alamatServer;
  final PlatformLogin platform;
  final Duration batasWaktu;
  final PengirimApi _pengirim;

  Future<List<Notifikasi>> daftar({String? token}) async {
    final response = await _pengirim.kirim(
      'GET',
      '/api/v1/notifikasi',
      statusSukses: 200,
      headerTambahan: _pengirim.headerSesi('GET', token: token),
    );
    return _pengirim.bacaJson(
      response,
      (json) => [
        for (final item in json['data'] as List)
          Notifikasi.dariJson(item as Map<String, dynamic>),
      ],
    );
  }
}
