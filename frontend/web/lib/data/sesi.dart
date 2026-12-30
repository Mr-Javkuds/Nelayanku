import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'layanan_sesi_tiruan.dart';

/// Penolakan dari server. Bentuknya mengikuti skema `Galat` di kontrak API.
class GalatSesi implements Exception {
  const GalatSesi({
    required this.kode,
    required this.pesan,
    this.kolom = const {},
  });

  final String kode;

  /// Kalimat untuk pengguna, ditampilkan apa adanya.
  final String pesan;

  /// Pesan per kolom, misalnya `kata_sandi`.
  final Map<String, String> kolom;

  bool get akunTerkunci => kode == 'AKUN_TERKUNCI';
}

/// Login dan logout web admin (API-1, API-11).
///
/// Sesi disimpan browser sebagai cookie `HttpOnly` (SEC-7), jadi token tidak
/// pernah dikembalikan ke sini. Penolakan server dilempar sebagai [GalatSesi].
abstract interface class LayananSesi {
  Future<void> masuk({required String namaPengguna, required String kataSandi});

  Future<void> keluar();
}

/// Masih data tiruan. Ganti di sini setelah `api_client` tersedia.
final layananSesiProvider = Provider<LayananSesi>((ref) => LayananSesiTiruan());

/// `true` bila Admin sudah masuk.
final sesiProvider = NotifierProvider<SesiNotifier, bool>(SesiNotifier.new);

class SesiNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> masuk({
    required String namaPengguna,
    required String kataSandi,
  }) async {
    final layanan = ref.read(layananSesiProvider);
    await _kirim(
      () => layanan.masuk(namaPengguna: namaPengguna, kataSandi: kataSandi),
    );
    state = true;
  }

  Future<void> keluar() async {
    await _kirim(ref.read(layananSesiProvider).keluar);
    state = false;
  }

  /// Kegagalan selain penolakan server, misalnya jaringan putus, diberi pesan
  /// gangguan supaya pengguna selalu tahu permintaannya tidak berhasil.
  Future<void> _kirim(Future<void> Function() permintaan) async {
    try {
      await permintaan();
    } on GalatSesi {
      rethrow;
    } on Exception {
      throw const GalatSesi(
        kode: 'GALAT_SERVER',
        pesan: 'Terjadi gangguan. Coba lagi nanti.',
      );
    }
  }
}
