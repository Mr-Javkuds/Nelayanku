enum StatusPelayaranAktif {
  persiapan('Persiapan'),
  berlayar('Berlayar');

  const StatusPelayaranAktif(this.nilai);
  final String nilai;
}

class Kapal {
  const Kapal({
    required this.idKapal,
    required this.namaKapal,
    required this.nomorRegistrasi,
    required this.pangkalan,
    required this.catatan,
    required this.namaPengelola,
    required this.namaNakhoda,
    required this.statusPelayaran,
    required this.terlambat,
    required this.sinkronTerakhir,
  });

  final String idKapal;
  final String namaKapal;
  final String? nomorRegistrasi;
  final String pangkalan;
  final String? catatan;
  final String namaPengelola;
  final String? namaNakhoda;
  final StatusPelayaranAktif? statusPelayaran;
  final bool terlambat;
  final DateTime? sinkronTerakhir;

  factory Kapal.dariJson(Map<String, dynamic> json) {
    final terlambat = json['terlambat'];
    if (terlambat is! bool) throw const FormatException();
    return Kapal(
      idKapal: _teksWajib(json, 'id_kapal'),
      namaKapal: _teksWajib(json, 'nama_kapal'),
      nomorRegistrasi: _teksAtauNull(json, 'nomor_registrasi'),
      pangkalan: _teksWajib(json, 'pangkalan'),
      catatan: _teksAtauNull(json, 'catatan'),
      namaPengelola: _teksWajib(json, 'nama_pengelola'),
      namaNakhoda: _teksAtauNull(json, 'nama_nakhoda'),
      statusPelayaran: switch (_teksAtauNull(json, 'status_pelayaran')) {
        null => null,
        'Persiapan' => StatusPelayaranAktif.persiapan,
        'Berlayar' => StatusPelayaranAktif.berlayar,
        _ => throw const FormatException(),
      },
      terlambat: terlambat,
      sinkronTerakhir: _waktuAtauNull(json, 'sinkron_terakhir'),
    );
  }
}

String _teksWajib(Map<String, dynamic> json, String kunci) {
  final nilai = json[kunci];
  if (nilai is! String || nilai.trim().isEmpty) throw const FormatException();
  return nilai;
}

String? _teksAtauNull(Map<String, dynamic> json, String kunci) {
  if (!json.containsKey(kunci)) throw const FormatException();
  final nilai = json[kunci];
  if (nilai is! String?) throw const FormatException();
  return nilai;
}

DateTime? _waktuAtauNull(Map<String, dynamic> json, String kunci) {
  final nilai = _teksAtauNull(json, kunci);
  if (nilai == null) return null;
  // tryParse dipakai karena galat DateTime.parse memuat isi JSON.
  final waktu = DateTime.tryParse(nilai);
  if (waktu == null) throw const FormatException();
  return waktu.toUtc();
}
