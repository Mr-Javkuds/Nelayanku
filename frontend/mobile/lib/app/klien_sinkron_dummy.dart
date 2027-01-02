import 'package:api_client/api_client.dart' as api;

import 'klien_login_dummy.dart' show pakaiKlienDummy;

/// Klien sinkron lokal untuk pengembangan. Menerima semua operasi tanpa
/// jaringan, supaya alur "menunggu" menjadi "tersinkron" bisa dilihat.
class KlienSinkronDummy implements api.KlienSinkron {
  const KlienSinkronDummy();

  @override
  String get alamatServer => 'http://localhost';

  @override
  api.PlatformLogin get platform => api.PlatformLogin.android;

  @override
  Duration get batasWaktu => const Duration(seconds: 15);

  @override
  Future<bool> cekServer() async => true;

  @override
  Future<List<api.HasilOperasi>> kirimPerubahan(
    List<Map<String, dynamic>> operasi, {
    String? token,
  }) async => [
    for (final o in operasi)
      api.HasilOperasi(
        idOperasi: o['id_operasi'] as String,
        hasil: api.StatusOperasi.diterima,
        kode: null,
        pesan: null,
        dataServer: null,
      ),
  ];
}

/// Syaratnya sama dengan login dummy, lewat [pakaiKlienDummy].
api.KlienSinkron pilihKlienSinkron(
  String? flavor,
  bool debug,
  String alamatServer,
  api.KlienSinkron Function() klienServer,
) => pakaiKlienDummy(flavor, debug, alamatServer)
    ? const KlienSinkronDummy()
    : klienServer();
