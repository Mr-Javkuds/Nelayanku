import 'package:api_client/api_client.dart' as api;
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import '../data/sesi.dart';
import 'alamat_server.dart';
import 'klien_login_dummy.dart';
import 'peran.dart';

/// Klien login Android yang dapat diganti di tes.
final klienLoginProvider = Provider<api.KlienLogin>(
  (ref) => pilihKlienLogin(
    appFlavor,
    kDebugMode,
    const String.fromEnvironment('ALAMAT_SERVER'),
    () => api.KlienLogin(
      alamatServer: bacaAlamatServer().toString(),
      platform: api.PlatformLogin.android,
    ),
  ),
);

/// Sesi pengguna yang sedang aktif. `null` berarti belum masuk.
final sesiProvider = NotifierProvider<SesiNotifier, Sesi?>(SesiNotifier.new);

/// `idPengguna` milik sesi Pengelola aktif, atau `null` bila belum masuk atau
/// bukan Pengelola (SEC-2).
final idPengelolaAktifProvider = Provider<String?>(
  (ref) => ref.watch(
    sesiProvider.select(
      (s) => s != null && s.peran == Peran.pengelola && s.idPengguna.isNotEmpty
          ? s.idPengguna
          : null,
    ),
  ),
);

/// Memastikan sesi aktif adalah Pengelola dan mengembalikan `idPengguna`.
String butuhSesiPengelola(Ref ref) {
  final id = ref.watch(idPengelolaAktifProvider);
  if (id == null) {
    throw StateError('Sesi pengelola tidak aktif.');
  }
  return id;
}

class SesiNotifier extends Notifier<Sesi?> {
  static const _penyimpanan = PenyimpananSesi();

  @override
  Sesi? build() => null;

  void _tetapkan(Sesi? sesi) {
    state = sesi;
    ref.read(peranProvider.notifier).ubah(sesi?.peran);
  }

  Future<void> masuk(String namaPengguna, String kataSandi) async {
    final klien = ref.read(klienLoginProvider);
    final login = await klien.login(
      namaPengguna: namaPengguna,
      kataSandi: kataSandi,
    );
    final token = login.token!;
    try {
      final akun = await klien.ambilAkunSaya(token: token);
      final peran = _peranMobile(akun.peran);
      if (peran == Peran.nelayan && akun.kapal == null) {
        throw const api.GalatPermintaan(
          pesan: 'Akun belum dapat digunakan. Hubungi Admin.',
        );
      }
      final sesi = Sesi(
        token: token,
        peran: peran,
        idPengguna: akun.idPengguna,
        namaLengkap: akun.namaLengkap,
        namaPengguna: akun.namaPengguna,
        idKapal: akun.kapal?.idKapal,
        namaKapal: akun.kapal?.namaKapal,
        kedaluwarsa: login.kedaluwarsa.toUtc(),
      );
      await _penyimpanan.simpan(sesi);
      _tetapkan(sesi);
    } catch (_) {
      await _logoutAman(klien, token);
      rethrow;
    }
  }

  Future<void> pulihkan() async {
    final sesi = await _penyimpanan.baca();
    final habis =
        sesi != null && !sesi.kedaluwarsa.isAfter(DateTime.now().toUtc());
    // Sesi asli tidak boleh memakai klien dummy, dan sebaliknya: antreannya
    // bisa ditandai diterima tanpa sampai ke server. Antrean tidak dihapus.
    final tertukar =
        sesi != null &&
        sesi.token.startsWith(awalanTokenDummy) != _pakaiKlienDummy();
    if (sesi == null || tertukar || (sesi.peran == Peran.pengelola && habis)) {
      if (sesi != null) {
        try {
          await _penyimpanan.hapus();
        } catch (_) {}
      }
      _tetapkan(null);
      return;
    }
    _tetapkan(sesi);
  }

  /// Klien server gagal dibuat bila `ALAMAT_SERVER` salah atau kosong. Itu
  /// berarti bukan klien dummy, dan pemulihan sesi tidak boleh ikut gagal.
  bool _pakaiKlienDummy() {
    try {
      return ref.read(klienLoginProvider) is KlienLoginDummy;
    } catch (_) {
      return false;
    }
  }

  Future<void> perbaruiNama(
    String namaLengkap, {
    String? idPengguna,
    String? token,
  }) async {
    final sesi = state;
    if (sesi == null) return;
    if ((idPengguna != null && sesi.idPengguna != idPengguna) ||
        (token != null && sesi.token != token)) {
      return;
    }
    final baru = Sesi(
      token: sesi.token,
      peran: sesi.peran,
      idPengguna: sesi.idPengguna,
      namaLengkap: namaLengkap,
      namaPengguna: sesi.namaPengguna,
      idKapal: sesi.idKapal,
      namaKapal: sesi.namaKapal,
      kedaluwarsa: sesi.kedaluwarsa,
    );
    await _penyimpanan.simpan(baru);
    if (state?.idPengguna != sesi.idPengguna || state?.token != sesi.token) {
      return;
    }
    state = baru;
  }

  Future<void> keluar({String? idPengguna, String? token}) async {
    final sesi = state;
    if ((idPengguna != null && sesi?.idPengguna != idPengguna) ||
        (token != null && sesi?.token != token)) {
      return;
    }
    final tokenKeluar = sesi?.token;
    await _penyimpanan.hapus();
    _tetapkan(null);
    if (tokenKeluar != null) {
      await _logoutAman(ref.read(klienLoginProvider), tokenKeluar);
    }
  }

  static Peran _peranMobile(api.Peran peran) => switch (peran) {
    api.Peran.nelayan => Peran.nelayan,
    api.Peran.pengelola => Peran.pengelola,
    api.Peran.admin => throw const api.GalatPermintaan(
      pesan: 'Gunakan aplikasi yang sesuai untuk peran Anda.',
    ),
  };

  static Future<void> _logoutAman(api.KlienLogin klien, String token) async {
    try {
      await klien.logout(token: token);
    } catch (_) {}
  }
}
