import 'package:flutter/services.dart' show appFlavor;

/// Alamat server dari `--dart-define=ALAMAT_SERVER=...`, sudah diperiksa.
Uri bacaAlamatServer() => periksaAlamatServer(
  const String.fromEnvironment('ALAMAT_SERVER'),
  flavor: appFlavor,
);

/// Memeriksa [alamat] sesuai [flavor] (SRD 11.1, SEC-3).
///
/// Tanpa flavor, aturannya sama dengan prod: wajib https.
Uri periksaAlamatServer(String alamat, {required String? flavor}) {
  // Alamatnya tidak ikut ditulis di pesan karena bisa memuat kata sandi.
  Never tolak(String alasan) => throw FormatException('ALAMAT_SERVER $alasan');

  final uri = Uri.tryParse(alamat);
  if (uri == null || uri.host.isEmpty) {
    tolak('harus URL lengkap, misalnya https://server.example');
  }
  if (uri.userInfo.isNotEmpty) {
    tolak('tidak boleh memuat nama pengguna atau kata sandi');
  }
  final bolehHttp = flavor == 'dev' || flavor == 'demo';
  if (!uri.isScheme('https') && !(bolehHttp && uri.isScheme('http'))) {
    tolak('wajib https; http hanya boleh di flavor dev dan demo');
  }
  if (uri.hasQuery || uri.hasFragment) {
    tolak('tidak boleh memuat query atau fragment');
  }
  // Klien login menambahkan /api/v1 sendiri.
  if (RegExp(r'/api/v1/*$').hasMatch(uri.path)) {
    tolak('ditulis tanpa akhiran /api/v1');
  }
  return uri;
}
