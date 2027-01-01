import 'package:api_client/api_client.dart' as api;

/// Awalan token sesi dummy, pembeda dari token server asli.
const awalanTokenDummy = 'dummy-token-';

/// Klien login lokal untuk pengembangan. Tidak menghubungi atau menyimpan data
/// di server; pemilihan akun ini hanya aktif pada flavor dev.
class KlienLoginDummy implements api.KlienLogin {
  const KlienLoginDummy();

  static const _sandi = 'Dummy12345';
  static const _akun = <String, _AkunDummy>{
    'nelayan.dummy': _AkunDummy(
      id: 'dummy-nelayan',
      nama: 'Nelayan Dummy',
      peran: api.Peran.nelayan,
      idKapal: 'dummy-kapal',
      namaKapal: 'Kapal Dummy',
    ),
    'pengelola.dummy': _AkunDummy(
      id: 'dummy-pengelola',
      nama: 'Pengelola Dummy',
      peran: api.Peran.pengelola,
    ),
    'admin.dummy': _AkunDummy(
      id: 'dummy-admin',
      nama: 'Admin Dummy',
      peran: api.Peran.admin,
    ),
  };

  @override
  String get alamatServer => 'http://localhost';

  @override
  api.PlatformLogin get platform => api.PlatformLogin.android;

  @override
  Duration get batasWaktu => const Duration(seconds: 15);

  @override
  Future<api.JawabanLogin> login({
    required String namaPengguna,
    required String kataSandi,
  }) async {
    final akun = _akun[namaPengguna];
    if (akun == null || kataSandi != _sandi) {
      throw api.GalatServer(
        status: 401,
        kode: 'KREDENSIAL_SALAH',
        pesan: 'Nama pengguna atau kata sandi salah',
      );
    }
    return api.JawabanLogin(
      token: '$awalanTokenDummy${akun.id}',
      peran: akun.peran,
      idKapal: akun.idKapal,
      kedaluwarsa: DateTime.now().toUtc().add(const Duration(hours: 24)),
    );
  }

  @override
  Future<api.AkunSaya> ambilAkunSaya({String? token}) async {
    final id = token?.replaceFirst(awalanTokenDummy, '');
    final akun = _akun.values.where((item) => item.id == id).firstOrNull;
    if (akun == null) {
      throw api.GalatServer(
        status: 401,
        kode: 'SESI_HABIS',
        pesan: 'Sesi berakhir. Silakan login lagi.',
      );
    }
    return api.AkunSaya(
      idPengguna: akun.id,
      namaPengguna: _akun.entries
          .firstWhere((entry) => entry.value == akun)
          .key,
      namaLengkap: akun.nama,
      peran: akun.peran,
      kapal: akun.idKapal == null
          ? null
          : api.KapalTertaut(
              idKapal: akun.idKapal!,
              namaKapal: akun.namaKapal!,
            ),
    );
  }

  @override
  Future<void> logout({String? token}) async {}
}

/// Syarat memakai klien dummy, dipakai bersama oleh login dan sinkron.
bool pakaiKlienDummy(String? flavor, bool debug, String alamatServer) =>
    flavor == 'dev' && debug && alamatServer.isEmpty;

/// Memilih dummy hanya untuk dev; flavor lain tetap membuat klien server.
api.KlienLogin pilihKlienLogin(
  String? flavor,
  bool debug,
  String alamatServer,
  api.KlienLogin Function() klienServer,
) => pakaiKlienDummy(flavor, debug, alamatServer)
    ? const KlienLoginDummy()
    : klienServer();

class _AkunDummy {
  const _AkunDummy({
    required this.id,
    required this.nama,
    required this.peran,
    this.idKapal,
    this.namaKapal,
  });

  final String id;
  final String nama;
  final api.Peran peran;
  final String? idKapal;
  final String? namaKapal;
}
