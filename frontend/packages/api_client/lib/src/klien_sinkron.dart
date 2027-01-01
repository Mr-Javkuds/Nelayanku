import 'package:http/http.dart' as http;

import 'galat_api.dart';
import 'model_login.dart';
import 'model_sinkron.dart';
import 'pengirim_api.dart';

class KlienSinkron {
  KlienSinkron({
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

  /// Benar hanya bila server menjawab 200 dengan `status: ok` (API-19), supaya
  /// halaman login WiFi tidak dianggap server. Selain itu server dianggap tidak
  /// terjangkau, bukan galat. Alamatnya tanpa `/api/v1` dan tanpa token.
  Future<bool> cekServer() async {
    try {
      final response = await _pengirim.kirim(
        'GET',
        '/health',
        statusSukses: 200,
      );
      return _pengirim.bacaJson<bool>(
        response,
        (json) => json['status'] == 'ok',
      );
    } on GalatApi {
      return false;
    }
  }

  /// Mengirim perubahan dari HP Nelayan (API-7), maksimal 100 operasi.
  ///
  /// Operasi yang ditolak aturan bisnis bukan galat; lihat [HasilOperasi.hasil].
  /// Hasil harus sama jumlah dan urutannya dengan [operasi]; bila tidak,
  /// `bacaJson` mengubah [FormatException] menjadi [GalatKomunikasi].
  Future<List<HasilOperasi>> kirimPerubahan(
    List<Map<String, dynamic>> operasi, {
    String? token,
  }) async {
    final response = await _pengirim.kirim(
      'POST',
      '/api/v1/sync',
      statusSukses: 200,
      headerTambahan: _pengirim.headerSesi('POST', token: token),
      isiJson: {'operasi': operasi},
    );
    return _pengirim.bacaJson(response, (json) {
      final hasil = [
        for (final h in json['hasil'] as List)
          HasilOperasi.dariJson(h as Map<String, dynamic>),
      ];
      if (hasil.length != operasi.length) throw const FormatException();
      for (var i = 0; i < hasil.length; i++) {
        if (hasil[i].idOperasi != operasi[i]['id_operasi']) {
          throw const FormatException();
        }
      }
      return hasil;
    });
  }
}
