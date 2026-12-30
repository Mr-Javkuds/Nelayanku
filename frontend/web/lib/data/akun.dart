import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'galat.dart';
import 'layanan_akun_tiruan.dart';

enum Peran {
  nelayan('Nelayan'),
  pengelola('Pengelola'),
  admin('Admin');

  const Peran(this.label);

  final String label;
}

/// Satu akun hanya punya satu status. Akun nonaktif tetap [nonaktif] walaupun
/// sedang terkunci.
enum StatusAkun {
  aktif('Aktif'),
  nonaktif('Nonaktif'),
  terkunci('Terkunci');

  const StatusAkun(this.label);

  final String label;
}

typedef KapalTertaut = ({String id, String nama});

class Akun {
  const Akun({
    required this.id,
    required this.namaPengguna,
    required this.namaLengkap,
    required this.peran,
    required this.status,
    this.kapal,
    this.gagalLogin = 0,
    this.terkunciHingga,
  });

  final String id;
  final String namaPengguna;
  final String namaLengkap;
  final Peran peran;
  final StatusAkun status;

  /// Hanya terisi untuk Nelayan. Pengelola bisa punya lebih dari satu kapal.
  final KapalTertaut? kapal;
  final int gagalLogin;

  /// Waktu UTC, kosong bila tidak terkunci.
  final DateTime? terkunciHingga;
}

/// Satu halaman daftar akun. [kursorBerikutnya] kosong di halaman terakhir.
typedef HalamanAkun = ({List<Akun> akun, String? kursorBerikutnya});

/// Jumlah semua akun, tidak terpengaruh pencarian atau halaman.
///
/// [nelayanAktif] adalah akun Nelayan yang tidak dinonaktifkan, termasuk yang
/// sedang terkunci.
typedef RingkasanAkun = ({
  int nelayan,
  int nelayanAktif,
  int pengelola,
  int admin,
  int aktif,
  int nonaktif,
  int terkunci,
});

/// Kapal yang bisa ditautkan ke akun Nelayan.
typedef PilihanKapal = ({
  String id,
  String nama,
  String namaPengelola,
  bool punyaNelayanAktif,
});

/// Isian untuk membuat akun. [idKapal] hanya diisi untuk Nelayan.
typedef AkunBaru = ({
  String namaPengguna,
  String namaLengkap,
  String sandiAwal,
  Peran peran,
  String? idKapal,
});

/// Memeriksa nama pengguna. Hasilnya pesan galat, atau `null` bila sah.
String? periksaNamaPengguna(String nama) {
  if (nama.isEmpty) return 'Nama pengguna wajib diisi.';
  final panjang = nama.runes.length;
  if (panjang < 4 || panjang > 50) return 'Nama pengguna harus 4–50 karakter.';
  return null;
}

/// Memeriksa nama lengkap. Hasilnya pesan galat, atau `null` bila sah.
String? periksaNamaLengkap(String nama) {
  if (nama.isEmpty) return 'Nama lengkap wajib diisi.';
  if (nama.runes.length > 100) return 'Nama lengkap maksimal 100 karakter.';
  return null;
}

/// Memeriksa sandi baru (SEC-9). Hasilnya pesan galat, atau `null` bila sah.
///
/// Batas atasnya dihitung per byte karena itu batas bcrypt di server. Satu
/// huruf beraksen atau emoji bisa memakan lebih dari satu byte.
String? periksaSandiBaru(String sandi) {
  if (sandi.runes.length < 8) return 'Kata sandi minimal 8 karakter.';
  if (utf8.encode(sandi).length > 72) return 'Kata sandi terlalu panjang.';
  return null;
}

/// Pengelolaan akun oleh Admin (API-A1, API-A2).
///
/// Penolakan server dilempar sebagai [GalatLayanan].
abstract interface class LayananAkun {
  /// [cari] adalah bagian dari nama pengguna.
  Future<HalamanAkun> daftar({String cari = '', String? kursor});

  Future<RingkasanAkun> ringkasan();

  Future<Akun> lihat(String id);

  Future<void> buat(AkunBaru akun);

  Future<void> resetSandi(String id, {required String sandiBaru});

  Future<void> ubahKapal(String id, {required String idKapal});

  /// Mengaktifkan atau menonaktifkan akun.
  Future<void> ubahAktif(String id, {required bool aktif});

  Future<List<PilihanKapal>> pilihanKapal();
}

/// Masih data tiruan. Ganti di sini setelah `api_client` tersedia.
final layananAkunProvider = Provider<LayananAkun>((ref) => LayananAkunTiruan());

typedef PermintaanDaftar = ({String cari, String? kursor});

final daftarAkunProvider = FutureProvider.autoDispose
    .family<HalamanAkun, PermintaanDaftar>((ref, permintaan) {
      final layanan = ref.watch(layananAkunProvider);
      return kirim(
        () => layanan.daftar(cari: permintaan.cari, kursor: permintaan.kursor),
      );
    }, retry: _tanpaUlang);

final ringkasanAkunProvider = FutureProvider.autoDispose<RingkasanAkun>((ref) {
  return kirim(ref.watch(layananAkunProvider).ringkasan);
}, retry: _tanpaUlang);

final akunProvider = FutureProvider.autoDispose.family<Akun, String>((ref, id) {
  final layanan = ref.watch(layananAkunProvider);
  return kirim(() => layanan.lihat(id));
}, retry: _tanpaUlang);

final pilihanKapalProvider = FutureProvider.autoDispose<List<PilihanKapal>>((
  ref,
) {
  return kirim(ref.watch(layananAkunProvider).pilihanKapal);
}, retry: _tanpaUlang);

/// Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
Duration? _tanpaUlang(int percobaan, Object galat) => null;
