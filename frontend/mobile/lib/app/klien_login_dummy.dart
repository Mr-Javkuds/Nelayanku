import 'dart:convert';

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

  MapEntry<String, _AkunDummy> _cariAkun(String? token) {
    final id = token?.replaceFirst(awalanTokenDummy, '');
    final entry = _akun.entries
        .where((item) => item.value.id == id)
        .firstOrNull;
    if (entry == null) {
      throw api.GalatServer(
        status: 401,
        kode: 'SESI_HABIS',
        pesan: 'Sesi berakhir. Silakan login lagi.',
      );
    }
    return entry;
  }

  api.AkunSaya _keAkunSaya(
    MapEntry<String, _AkunDummy> entry,
    String namaLengkap,
  ) {
    final akun = entry.value;
    return api.AkunSaya(
      idPengguna: akun.id,
      namaPengguna: entry.key,
      namaLengkap: namaLengkap,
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
  Future<api.AkunSaya> ambilAkunSaya({String? token}) async {
    final entry = _cariAkun(token);
    return _keAkunSaya(entry, entry.value.nama);
  }

  api.GalatServer _galatIsian(String kolom, String pesan) => api.GalatServer(
    status: 422,
    kode: 'ISIAN_TIDAK_SAH',
    pesan: 'Periksa kembali isian Anda.',
    kolom: {kolom: pesan},
  );

  @override
  Future<api.AkunSaya> ubahAkunSaya({
    required String namaLengkap,
    String? token,
  }) async {
    final entry = _cariAkun(token);
    final nama = namaLengkap.trim();
    if (nama.isEmpty) {
      throw _galatIsian('nama_lengkap', 'Nama lengkap wajib diisi.');
    }
    if (nama.length > 100) {
      throw _galatIsian('nama_lengkap', 'Nama lengkap maksimal 100 karakter.');
    }
    return _keAkunSaya(entry, nama);
  }

  @override
  Future<void> gantiSandi({
    required String sandiLama,
    required String sandiBaru,
    String? token,
  }) async {
    _cariAkun(token);
    if (sandiLama != _sandi) {
      throw api.GalatServer(
        status: 422,
        kode: 'SANDI_LAMA_SALAH',
        pesan: 'Kata sandi lama salah.',
        kolom: const {'sandi_lama': 'Kata sandi lama salah.'},
      );
    }
    if (sandiBaru.length < 8) {
      throw _galatIsian('sandi_baru', 'Kata sandi minimal 8 karakter.');
    }
    if (utf8.encode(sandiBaru).length > 72) {
      throw _galatIsian('sandi_baru', 'Kata sandi maksimal 72 byte.');
    }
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
