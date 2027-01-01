import 'package:api_client/api_client.dart' as api;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'alamat_server.dart';

/// Batas waktu tunggu pemeriksaan `/health`.
const batasWaktuCekKoneksi = Duration(seconds: 4);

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

/// Pabrik `http.Client` untuk pemeriksaan koneksi agar mudah diganti di tes.
final pabrikHttpKoneksiProvider = Provider<http.Client Function()>(
  (ref) => http.Client.new,
);

/// Membuat fungsi cek `/health` dengan `http.Client` eksplisit.
///
/// Client ditutup setelah cek selesai atau gagal (`finally`), dan juga bila
/// provider dibuang lebih cepat lewat [saatDibuang].
Future<bool> Function() buatPemeriksaServer({
  required String Function() bacaAlamat,
  required http.Client Function() buatClient,
  void Function(void Function())? saatDibuang,
  Duration batasWaktu = batasWaktuCekKoneksi,
}) {
  final clientAktif = <http.Client>{};

  void tutup(http.Client client) {
    if (clientAktif.remove(client)) {
      client.close();
    }
  }

  saatDibuang?.call(() {
    for (final client in clientAktif.toList()) {
      tutup(client);
    }
  });

  return () async {
    final alamat = bacaAlamat();
    final client = buatClient();
    clientAktif.add(client);
    try {
      return await api.KlienSinkron(
        alamatServer: alamat,
        platform: api.PlatformLogin.android,
        httpClient: client,
        batasWaktu: batasWaktu,
      ).cekServer();
    } finally {
      tutup(client);
    }
  };
}

/// Fungsi cek server (`/health`) yang dapat diganti di tes.
final cekKoneksiProvider = Provider.autoDispose<Future<bool> Function()>((ref) {
  final buatClient = ref.watch(pabrikHttpKoneksiProvider);
  return pilihPemeriksaKoneksi(
    appFlavor,
    kDebugMode,
    const String.fromEnvironment('ALAMAT_SERVER'),
    buatPemeriksaServer(
      bacaAlamat: () => bacaAlamatServer().toString(),
      buatClient: buatClient,
      saatDibuang: ref.onDispose,
    ),
  );
});

/// Hasil pemeriksaan keterjangkauan server.
final statusKoneksiProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(cekKoneksiProvider)(),
  retry: (_, _) => null,
);

/// Benar bila server terjangkau; `false` saat tidak terjangkau atau gagal.
final adaKoneksiProvider = Provider.autoDispose<bool>((ref) {
  final status = ref.watch(statusKoneksiProvider);
  return switch (status) {
    AsyncData(:final value) => value,
    AsyncError() => false,
    // Saat cek ulang, pertahankan hasil sebelumnya agar banner tidak berkedip.
    _ => status.value ?? !status.hasError,
  };
});
