import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'galat.dart';
import 'layanan_sesi_server.dart';
import 'layanan_sesi_tiruan.dart';

/// Login dan logout web admin (API-1, API-11).
///
/// Sesi disimpan browser sebagai cookie `HttpOnly` (SEC-7), jadi token tidak
/// pernah dikembalikan ke sini. Penolakan server dilempar sebagai
/// [GalatLayanan].
abstract interface class LayananSesi {
  /// Mengembalikan nama lengkap Admin.
  Future<String> masuk({
    required String namaPengguna,
    required String kataSandi,
  });

  /// Nama lengkap Admin yang sesinya masih berlaku, atau `null` bila perlu
  /// login lagi.
  Future<String?> pulihkan();

  Future<void> keluar();
}

/// Build rilis selalu memakai server. Selain itu bawaannya data tiruan, dan
/// server dinyalakan dengan `--dart-define=PAKAI_SERVER=true`.
const _pakaiServer = kReleaseMode || bool.fromEnvironment('PAKAI_SERVER');

final layananSesiProvider = Provider<LayananSesi>(
  (ref) => _pakaiServer ? LayananSesiServer() : LayananSesiTiruan(),
);

/// Nama lengkap Admin yang sudah masuk, atau `null` bila belum.
final sesiProvider = NotifierProvider<SesiNotifier, String?>(SesiNotifier.new);

class SesiNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  /// Dipanggil sekali saat web dibuka, supaya muat ulang halaman tidak
  /// meminta login lagi.
  Future<void> pulihkan() async {
    try {
      final nama = await ref.read(layananSesiProvider).pulihkan();
      if (ref.mounted) state = nama;
    } on Exception {
      // Halaman masuk tetap tampil. Gangguannya diberitahukan saat login.
    }
  }

  Future<void> masuk({
    required String namaPengguna,
    required String kataSandi,
  }) async {
    final layanan = ref.read(layananSesiProvider);
    state = await kirim(
      () => layanan.masuk(namaPengguna: namaPengguna, kataSandi: kataSandi),
    );
  }

  Future<void> keluar() async {
    await kirim(ref.read(layananSesiProvider).keluar);
    state = null;
  }
}
