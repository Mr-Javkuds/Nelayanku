import 'package:api_client/api_client.dart' as api;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'alamat_server.dart';

/// Memilih pemeriksa koneksi server. Pada flavor `dev` debug tanpa
/// `ALAMAT_SERVER` dianggap terhubung, mengikuti pola `pilihKlienLogin`.
Future<bool> Function() pilihPemeriksaKoneksi(
  String? flavor,
  bool debug,
  String alamatServer,
  Future<bool> Function() cekServer,
) => flavor == 'dev' && debug && alamatServer.isEmpty
    ? () async => true
    : cekServer;

/// Fungsi cek server (`/health`) yang dapat diganti di tes.
final cekKoneksiProvider = Provider<Future<bool> Function()>(
  (ref) => pilihPemeriksaKoneksi(
    appFlavor,
    kDebugMode,
    const String.fromEnvironment('ALAMAT_SERVER'),
    () async => api.KlienSinkron(
      alamatServer: bacaAlamatServer().toString(),
      platform: api.PlatformLogin.android,
    ).cekServer(),
  ),
);

/// Hasil pemeriksaan keterjangkauan server.
final statusKoneksiProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(cekKoneksiProvider)(),
  retry: (_, _) => null,
);

/// Benar bila server terjangkau; `false` saat tidak terjangkau atau gagal.
final adaKoneksiProvider = Provider<bool>((ref) {
  final status = ref.watch(statusKoneksiProvider);
  return switch (status) {
    AsyncData(:final value) when !status.isLoading => value,
    AsyncError() => false,
    _ => true,
  };
});
