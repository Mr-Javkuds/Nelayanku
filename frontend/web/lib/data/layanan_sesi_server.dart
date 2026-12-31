import 'package:api_client/api_client.dart';

import 'galat.dart';
import 'sesi.dart';

/// Login lewat server NelayanKU.
///
/// Alamat server dikosongkan karena web disajikan dari alamat yang sama
/// (TEK-2), dan browser yang mengurus cookie sesinya (SEC-7).
class LayananSesiServer implements LayananSesi {
  LayananSesiServer({KlienLogin? klien})
    : _klien =
          klien ?? KlienLogin(alamatServer: '', platform: PlatformLogin.web);

  final KlienLogin _klien;

  @override
  Future<String> masuk({
    required String namaPengguna,
    required String kataSandi,
  }) => _terjemahkan(() async {
    await _klien.login(namaPengguna: namaPengguna, kataSandi: kataSandi);
    try {
      final akun = await _klien.ambilAkunSaya();
      if (akun.peran != Peran.admin) {
        throw const GalatLayanan(
          kode: 'PLATFORM_TIDAK_SESUAI',
          pesan: 'Gunakan aplikasi yang sesuai untuk peran Anda.',
        );
      }
      return akun.namaLengkap;
    } on Exception {
      await _tutupSesi();
      rethrow;
    }
  });

  /// Menutup sesi yang telanjur dibuka saat login tidak bisa diselesaikan,
  /// supaya muat ulang halaman tidak langsung masuk.
  Future<void> _tutupSesi() async {
    try {
      await _klien.logout();
    } on Exception {
      // Diabaikan. Yang perlu diketahui pengguna adalah galat loginnya.
    }
  }

  @override
  Future<String?> pulihkan() => _terjemahkan(() async {
    try {
      final akun = await _klien.ambilAkunSaya();
      return akun.peran == Peran.admin ? akun.namaLengkap : null;
    } on GalatServer catch (galat) {
      if (galat.status == 401) return null;
      rethrow;
    }
  });

  @override
  Future<void> keluar() => _terjemahkan(() async {
    try {
      await _klien.logout();
    } on GalatServer catch (galat) {
      // Sesi sudah berakhir di server, jadi tujuannya sudah tercapai.
      if (galat.status != 401) rethrow;
    }
  });
}

/// Mengubah galat `api_client` menjadi [GalatLayanan] yang dikenal layar.
Future<T> _terjemahkan<T>(Future<T> Function() permintaan) async {
  try {
    return await permintaan();
  } on GalatServer catch (galat) {
    throw GalatLayanan(
      kode: galat.kode,
      pesan: galat.pesan,
      kolom: galat.kolom,
    );
  } on GalatKomunikasi catch (galat) {
    throw GalatLayanan(kode: 'GALAT_KOMUNIKASI', pesan: galat.pesan);
  }
}
