/// Dasar semua galat dari klien API.
sealed class GalatApi implements Exception {
  const GalatApi();
}

/// Galat resmi dari server sesuai skema `Galat` pada `contracts/openapi.yaml`
/// (misalnya status 400, 401, 403, 423, 429, dan 500).
class GalatServer extends GalatApi {
  GalatServer({
    required this.status,
    required this.kode,
    required this.pesan,
    Map<String, String> kolom = const {},
    this.idPermintaan = '',
  }) : kolom = Map<String, String>.unmodifiable(kolom);

  /// Kode status HTTP dari server.
  final int status;

  /// Kode tetap yang dibaca program (misalnya `KREDENSIAL_SALAH`).
  final String kode;

  /// Pesan dari server apa adanya untuk pengguna.
  final String pesan;

  /// Pesan galat per kolom isian. Kosong bila tidak terkait kolom tertentu.
  final Map<String, String> kolom;

  /// ID permintaan dari server untuk pelacakan log.
  final String idPermintaan;

  /// Membaca [GalatServer] dari objek JSON sesuai skema `Galat`.
  ///
  /// Melempar [FormatException] bila bentuk JSON tidak sesuai kontrak.
  factory GalatServer.dariJson(int status, Map<String, Object?> json) {
    final kode = json['kode'];
    final pesan = json['pesan'];
    final kolomMentah = json['kolom'];
    final idPermintaan = json['id_permintaan'];

    if (kode is! String ||
        pesan is! String ||
        kolomMentah is! Map<Object?, Object?> ||
        idPermintaan is! String) {
      throw const FormatException(
        'Struktur galat server tidak sesuai kontrak.',
      );
    }

    final kolom = <String, String>{};
    for (final entry in kolomMentah.entries) {
      final kunci = entry.key;
      final nilai = entry.value;
      if (kunci is! String || nilai is! String) {
        throw const FormatException('Nilai kolom galat harus berupa teks.');
      }
      kolom[kunci] = nilai;
    }

    return GalatServer(
      status: status,
      kode: kode,
      pesan: pesan,
      kolom: kolom,
      idPermintaan: idPermintaan,
    );
  }

  @override
  String toString() =>
      'GalatServer(status: $status, kode: $kode, pesan: $pesan, '
      'kolom: $kolom, idPermintaan: $idPermintaan)';
}

/// Jenis galat di luar jawaban galat server.
enum JenisGalatKomunikasi {
  /// Server mati, jaringan putus, atau koneksi gagal.
  tidakTerjangkau,

  /// Permintaan melewati batas waktu tunggu.
  batasWaktuHabis,

  /// Jawaban server bukan JSON sah atau tidak sesuai kontrak.
  jawabanTidakSah,
}

/// Galat komunikasi atau format jawaban yang bukan galat resmi server.
class GalatKomunikasi extends GalatApi {
  const GalatKomunikasi({
    required this.jenis,
    required this.pesan,
    this.status,
  });

  final JenisGalatKomunikasi jenis;
  final String pesan;

  /// Status HTTP bila server sempat membalas namun isinya tidak sah.
  final int? status;

  @override
  String toString() =>
      'GalatKomunikasi(jenis: ${jenis.name}, status: $status, pesan: $pesan)';
}
