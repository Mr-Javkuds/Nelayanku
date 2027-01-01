enum StatusOperasi { diterima, ditolak }

/// Jawaban server untuk satu operasi yang dikirim lewat `POST /sync`.
class HasilOperasi {
  const HasilOperasi({
    required this.idOperasi,
    required this.hasil,
    required this.kode,
    required this.pesan,
    required this.dataServer,
  });

  final String idOperasi;
  final StatusOperasi hasil;

  /// Kode dan pesan penolakan, null bila diterima.
  final String? kode;
  final String? pesan;

  /// Baris yang berlaku di server, apa adanya. Bentuknya mengikuti entitas.
  final Map<String, dynamic>? dataServer;

  factory HasilOperasi.dariJson(Map<String, dynamic> json) {
    return HasilOperasi(
      idOperasi: json['id_operasi'] as String,
      hasil: StatusOperasi.values.byName(json['hasil'] as String),
      kode: json['kode'] as String?,
      pesan: json['pesan'] as String?,
      dataServer: json['data_server'] as Map<String, dynamic>?,
    );
  }
}
