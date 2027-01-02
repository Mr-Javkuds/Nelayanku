/// Ambang hari keterlambatan sesuai skema `AmbangHari` di contracts/openapi.yaml.
const ambangHariSah = [14, 30, 60, 90];

/// Notifikasi keterlambatan yang sudah terbit dari API-9 (`GET /notifikasi`).
class Notifikasi {
  const Notifikasi({
    required this.idKasus,
    required this.idKapal,
    required this.namaKapal,
    required this.ambangHari,
    required this.teks,
    required this.dikirimPada,
  });

  final String idKasus;
  final String idKapal;
  final String namaKapal;
  final int ambangHari;
  final String teks;

  /// Waktu pengiriman dalam UTC.
  final DateTime dikirimPada;

  /// Kunci anti-duplikat sesuai SRD 5.3 dan contracts/openapi.yaml.
  String get kunci => '$idKasus:$ambangHari';

  factory Notifikasi.dariJson(Map<String, dynamic> json) {
    final ambang = json['ambang_hari'];
    if (ambang is! int || !ambangHariSah.contains(ambang)) {
      throw const FormatException();
    }
    return Notifikasi(
      idKasus: _teksWajib(json, 'id_kasus'),
      idKapal: _teksWajib(json, 'id_kapal'),
      namaKapal: _teksWajib(json, 'nama_kapal'),
      ambangHari: ambang,
      teks: _teksWajib(json, 'teks'),
      dikirimPada: DateTime.parse(_teksWajib(json, 'dikirim_pada')).toUtc(),
    );
  }
}

String _teksWajib(Map<String, dynamic> json, String kunci) {
  final nilai = json[kunci] as String;
  if (nilai.trim().isEmpty) throw const FormatException();
  return nilai;
}
