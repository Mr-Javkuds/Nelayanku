import 'package:api_client/api_client.dart' as api;

import 'klien_login_dummy.dart' show pakaiKlienDummy;

/// Klien kapal lokal untuk akun nelayan dummy.
class KlienKapalDummy {
  const KlienKapalDummy();

  Future<List<api.Kapal>> daftar({String? token}) async {
    if (token != 'dummy-token-dummy-nelayan') {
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
        sinkronTerakhir: null,
      ),
    ];
  }
}

Object pilihKlienKapal(
  String? flavor,
  bool debug,
  String alamatServer,
  api.KlienKapal Function() klienServer,
) => pakaiKlienDummy(flavor, debug, alamatServer)
    ? const KlienKapalDummy()
    : klienServer();
