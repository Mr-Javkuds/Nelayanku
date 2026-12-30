/// Penolakan dari server. Bentuknya mengikuti skema `Galat` di kontrak API.
class GalatLayanan implements Exception {
  const GalatLayanan({
    required this.kode,
    required this.pesan,
    this.kolom = const {},
  });

  static const gangguan = GalatLayanan(
    kode: 'GALAT_SERVER',
    pesan: 'Terjadi gangguan. Coba lagi nanti.',
  );

  final String kode;

  /// Kalimat untuk pengguna, ditampilkan apa adanya.
  final String pesan;

  /// Pesan per kolom, misalnya `kata_sandi`.
  final Map<String, String> kolom;

  bool get akunTerkunci => kode == 'AKUN_TERKUNCI';
}

/// Menjalankan [permintaan] ke layanan.
///
/// Kegagalan selain penolakan server, misalnya jaringan putus, diberi pesan
/// gangguan supaya pengguna selalu tahu permintaannya tidak berhasil.
Future<T> kirim<T>(Future<T> Function() permintaan) async {
  try {
    return await permintaan();
  } on GalatLayanan {
    rethrow;
  } on Exception {
    throw GalatLayanan.gangguan;
  }
}
