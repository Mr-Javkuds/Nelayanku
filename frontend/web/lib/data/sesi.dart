import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'galat.dart';
import 'layanan_sesi_tiruan.dart';

/// Login dan logout web admin (API-1, API-11).
///
/// Sesi disimpan browser sebagai cookie `HttpOnly` (SEC-7), jadi token tidak
/// pernah dikembalikan ke sini. Penolakan server dilempar sebagai
/// [GalatLayanan].
abstract interface class LayananSesi {
  Future<void> masuk({required String namaPengguna, required String kataSandi});

  Future<void> keluar();
}

/// Masih data tiruan. Ganti di sini setelah `api_client` tersedia.
final layananSesiProvider = Provider<LayananSesi>((ref) => LayananSesiTiruan());

/// Nama Admin di bar atas. Masih tiruan, nanti dibaca dari `GET /auth/saya`.
final namaAdminProvider = Provider<String>((ref) => 'Admin Sistem');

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
    await kirim(
      () => layanan.masuk(namaPengguna: namaPengguna, kataSandi: kataSandi),
    );
    state = true;
  }

  Future<void> keluar() async {
    await kirim(ref.read(layananSesiProvider).keluar);
    state = false;
  }
}
