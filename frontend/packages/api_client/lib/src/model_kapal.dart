enum StatusPelayaranAktif { persiapan, berlayar }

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
    final status = _teksAtauNull(json, 'status_pelayaran');
    final sinkron = _teksAtauNull(json, 'sinkron_terakhir');
    return Kapal(
      idKapal: _teksWajib(json, 'id_kapal'),
      namaKapal: _teksWajib(json, 'nama_kapal'),
      nomorRegistrasi: _teksAtauNull(json, 'nomor_registrasi'),
      pangkalan: _teksWajib(json, 'pangkalan'),
      catatan: _teksAtauNull(json, 'catatan'),
      namaPengelola: _teksWajib(json, 'nama_pengelola'),
      namaNakhoda: _teksAtauNull(json, 'nama_nakhoda'),
      statusPelayaran: status == null
          ? null
          : StatusPelayaranAktif.values.byName(status.toLowerCase()),
      terlambat: json['terlambat'] as bool,
      sinkronTerakhir: sinkron == null ? null : DateTime.parse(sinkron).toUtc(),
    );
  }
}

String _teksWajib(Map<String, dynamic> json, String kunci) {
  final nilai = json[kunci] as String;
  if (nilai.trim().isEmpty) throw const FormatException();
  return nilai;
}

String? _teksAtauNull(Map<String, dynamic> json, String kunci) {
  if (!json.containsKey(kunci)) throw const FormatException();
  return json[kunci] as String?;
}
