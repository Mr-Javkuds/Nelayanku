import 'package:api_client/api_client.dart' as api;

import '../../app/klien_login_dummy.dart'
    show awalanTokenDummy, pakaiKlienDummy;

/// Klien notifikasi lokal untuk mode dev (API-9). Hanya melayani sesi dummy
/// milik Pengelola.
class KlienNotifikasiDummy implements api.KlienNotifikasi {
  const KlienNotifikasiDummy();

  @override
  String get alamatServer => 'http://localhost';

  @override
  api.PlatformLogin get platform => api.PlatformLogin.android;

  @override
  Duration get batasWaktu => const Duration(seconds: 15);

  @override
  Future<List<api.Notifikasi>> daftar({String? token}) async {
    if (token != '${awalanTokenDummy}dummy-pengelola') {
      throw api.GalatServer(
        status: 401,
        kode: 'SESI_HABIS',
        pesan: 'Sesi berakhir. Silakan login lagi.',
      );
    }
    return [
      api.Notifikasi(
        idKasus: '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c5001',
        idKapal: '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001',
        namaKapal: 'KM Sinar Laut Jaya',
        ambangHari: 30,
        teks: 'Waktu kepulangan KM Sinar Laut Jaya lebih lambat 1 bulan dari estimasi.',
        dikirimPada: DateTime.utc(2026, 12, 15, 5, 30),
      ),
      api.Notifikasi(
        idKasus: '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c5001',
        idKapal: '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001',
        namaKapal: 'KM Sinar Laut Jaya',
        ambangHari: 14,
        teks: 'Waktu kepulangan KM Sinar Laut Jaya lebih lambat 2 minggu dari estimasi.',
        dikirimPada: DateTime.utc(2026, 11, 29, 5, 30),
      ),
    ];
  }
}

/// Memakai dummy hanya di flavor dev tanpa ALAMAT_SERVER.
api.KlienNotifikasi pilihKlienNotifikasi(
  String? flavor,
  bool debug,
  String alamatServer,
  api.KlienNotifikasi Function() klienServer,
) => pakaiKlienDummy(flavor, debug, alamatServer)
    ? const KlienNotifikasiDummy()
    : klienServer();
