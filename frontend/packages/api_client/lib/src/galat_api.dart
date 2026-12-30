sealed class GalatApi implements Exception {
  const GalatApi();
}

class GalatServer extends GalatApi {
  GalatServer({
    required this.status,
    required this.kode,
    required this.pesan,
    Map<String, String> kolom = const {},
  }) : kolom = Map.unmodifiable(kolom);

  final int status;
  final String kode;
  final String pesan;
  final Map<String, String> kolom;

  factory GalatServer.dariJson(int status, Map<String, dynamic> json) {
    return GalatServer(
      status: status,
      kode: json['kode'] as String,
      pesan: json['pesan'] as String,
      kolom: Map<String, String>.from(json['kolom'] as Map),
    );
  }
}

enum JenisGalatKomunikasi { tidakTerjangkau, batasWaktuHabis, jawabanTidakSah }

class GalatKomunikasi extends GalatApi {
  const GalatKomunikasi({
    required this.jenis,
    required this.pesan,
    this.status,
  });

  final JenisGalatKomunikasi jenis;
  final String pesan;
  final int? status;
}

class GalatPermintaan extends GalatApi {
  const GalatPermintaan({required this.pesan});

  final String pesan;
}
