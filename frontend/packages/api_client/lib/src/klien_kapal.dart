import 'package:http/http.dart' as http;

import 'model_kapal.dart';
import 'model_login.dart';
import 'pengirim_api.dart';

class KlienKapal {
  KlienKapal({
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

  Future<List<Kapal>> daftar({String? token}) async {
    final response = await _pengirim.kirim(
      'GET',
      '/api/v1/kapal',
      statusSukses: 200,
      headerTambahan: _pengirim.headerSesi('GET', token: token),
    );
    return _pengirim.bacaJson(response, (json) {
      final data = json['data'];
      if (data is! List) throw const FormatException();
      final hasil = <Kapal>[];
      for (final item in data) {
        if (item is! Map<String, dynamic>) throw const FormatException();
        hasil.add(Kapal.dariJson(item));
      }
      return hasil;
    });
  }

  Future<Kapal> buat({
    String? token,
    required String namaKapal,
    String? nomorRegistrasi,
    String? pangkalan,
    String? catatan,
  }) async {
    final response = await _pengirim.kirim(
      'POST',
      '/api/v1/kapal',
      statusSukses: 201,
      headerTambahan: _pengirim.headerSesi('POST', token: token),
      isiJson: {
        'nama_kapal': namaKapal,
        'nomor_registrasi': ?nomorRegistrasi,
        'pangkalan': ?pangkalan,
        'catatan': ?catatan,
      },
    );
    return _pengirim.bacaJson(response, Kapal.dariJson);
  }

  Future<Kapal> ubah(
    String id,
    Map<String, String?> perubahan, {
    String? token,
  }) async {
    final response = await _pengirim.kirim(
      'PATCH',
      '/api/v1/kapal/${Uri.encodeComponent(id)}',
      statusSukses: 200,
      headerTambahan: _pengirim.headerSesi('PATCH', token: token),
      isiJson: perubahan,
    );
    return _pengirim.bacaJson(response, Kapal.dariJson);
  }
}
