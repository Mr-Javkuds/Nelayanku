import 'package:http/http.dart' as http;

import 'model_login.dart';
import 'pengirim_api.dart';

class KlienLogin {
  KlienLogin({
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

  Future<JawabanLogin> login({
    required String namaPengguna,
    required String kataSandi,
  }) async {
    final response = await _pengirim.kirim(
      'POST',
      '/api/v1/auth/login',
      statusSukses: 200,
      isiJson: {
        'nama_pengguna': namaPengguna,
        'kata_sandi': kataSandi,
        'platform': platform.nilai,
      },
    );
    return _pengirim.bacaJson(
      response,
      (json) => JawabanLogin.dariJson(json, platform: platform),
    );
  }

  Future<AkunSaya> ambilAkunSaya({String? token}) async {
    final response = await _pengirim.kirim(
      'GET',
      '/api/v1/auth/saya',
      statusSukses: 200,
      headerTambahan: _pengirim.headerSesi('GET', token: token),
    );
    return _pengirim.bacaJson(response, AkunSaya.dariJson);
  }

  Future<AkunSaya> ubahAkunSaya({
    required String namaLengkap,
    String? token,
  }) async {
    final response = await _pengirim.kirim(
      'PATCH',
      '/api/v1/auth/saya',
      statusSukses: 200,
      headerTambahan: _pengirim.headerSesi('PATCH', token: token),
      isiJson: {'nama_lengkap': namaLengkap},
    );
    return _pengirim.bacaJson(response, AkunSaya.dariJson);
  }

  Future<void> gantiSandi({
    required String sandiLama,
    required String sandiBaru,
    String? token,
  }) async {
    await _pengirim.kirim(
      'POST',
      '/api/v1/auth/sandi',
      statusSukses: 204,
      headerTambahan: _pengirim.headerSesi('POST', token: token),
      isiJson: {'sandi_lama': sandiLama, 'sandi_baru': sandiBaru},
    );
  }

  Future<void> logout({String? token}) async {
    await _pengirim.kirim(
      'POST',
      '/api/v1/auth/logout',
      statusSukses: 204,
      headerTambahan: _pengirim.headerSesi('POST', token: token),
    );
  }
}
