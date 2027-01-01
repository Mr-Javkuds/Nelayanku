import 'package:api_client/api_client.dart' as api;

import 'klien_login_dummy.dart' show awalanTokenDummy, pakaiKlienDummy;

/// Klien kapal lokal untuk akun nelayan dummy.
class KlienKapalDummy implements api.KlienKapal {
  const KlienKapalDummy();

  @override
  String get alamatServer => 'http://localhost';

  @override
  api.PlatformLogin get platform => api.PlatformLogin.android;

  @override
  Duration get batasWaktu => const Duration(seconds: 15);

  @override
  Future<List<api.Kapal>> daftar({String? token}) async {
    if (token != '${awalanTokenDummy}dummy-nelayan') {
      throw api.GalatServer(
        status: 401,
        kode: 'SESI_HABIS',
        pesan: 'Sesi berakhir. Silakan login lagi.',
      );
    }
    return [
      api.Kapal(
        idKapal: 'dummy-kapal',
        namaKapal: 'Kapal Dummy',
        nomorRegistrasi: 'GT.120 No. 4521/Ba',
        pangkalan: 'Juwana, Kabupaten Pati',
        catatan: 'Kapal contoh untuk pengembangan.',
        namaPengelola: 'Pengelola Dummy',
        namaNakhoda: null,
        statusPelayaran: null,
        terlambat: false,
        sinkronTerakhir: DateTime.utc(2027, 1, 1),
      ),
    ];
  }

  @override
  Future<api.Kapal> buat({
    String? token,
    required String namaKapal,
    String? nomorRegistrasi,
    String? pangkalan,
    String? catatan,
  }) => throw UnsupportedError('Klien dummy hanya mendukung baca kapal.');

  @override
  Future<api.Kapal> ubah(
    String id,
    Map<String, String?> perubahan, {
    String? token,
  }) => throw UnsupportedError('Klien dummy hanya mendukung baca kapal.');
}

api.KlienKapal pilihKlienKapal(
  String? flavor,
  bool debug,
  String alamatServer,
  api.KlienKapal Function() klienServer,
) => pakaiKlienDummy(flavor, debug, alamatServer)
    ? const KlienKapalDummy()
    : klienServer();
