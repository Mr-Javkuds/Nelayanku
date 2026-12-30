enum Peran { nelayan, pengelola, admin }

enum PlatformLogin {
  android('ANDROID'),
  web('WEB');

  const PlatformLogin(this.nilai);
  final String nilai;
}

class JawabanLogin {
  const JawabanLogin({
    required this.token,
    required this.peran,
    required this.idKapal,
    required this.kedaluwarsa,
  });

  final String? token;
  final Peran peran;
  final String? idKapal;
  final DateTime kedaluwarsa;

  factory JawabanLogin.dariJson(
    Map<String, dynamic> json, {
    required PlatformLogin platform,
  }) {
    final token = platform == PlatformLogin.web
        ? null
        : json['token'] as String;
    if (token != null && token.trim().isEmpty) {
      throw const FormatException('Token kosong.');
    }
    return JawabanLogin(
      token: token,
      peran: Peran.values.byName((json['peran'] as String).toLowerCase()),
      idKapal: json['id_kapal'] as String?,
      kedaluwarsa: DateTime.parse(json['kedaluwarsa'] as String).toUtc(),
    );
  }
}

String _teksWajib(Map<String, dynamic> json, String kunci) {
  final nilai = json[kunci] as String;
  if (nilai.trim().isEmpty) throw const FormatException();
  return nilai;
}

class KapalTertaut {
  const KapalTertaut({required this.idKapal, required this.namaKapal});

  final String idKapal;
  final String namaKapal;

  factory KapalTertaut.dariJson(Map<String, dynamic> json) => KapalTertaut(
    idKapal: _teksWajib(json, 'id_kapal'),
    namaKapal: _teksWajib(json, 'nama_kapal'),
  );
}

class AkunSaya {
  const AkunSaya({
    required this.idPengguna,
    required this.namaPengguna,
    required this.namaLengkap,
    required this.peran,
    required this.kapal,
  });

  final String idPengguna;
  final String namaPengguna;
  final String namaLengkap;
  final Peran peran;
  final KapalTertaut? kapal;

  factory AkunSaya.dariJson(Map<String, dynamic> json) {
    if (!json.containsKey('kapal')) throw const FormatException();
    final kapal = json['kapal'];
    return AkunSaya(
      idPengguna: _teksWajib(json, 'id_pengguna'),
      namaPengguna: _teksWajib(json, 'nama_pengguna'),
      namaLengkap: _teksWajib(json, 'nama_lengkap'),
      peran: Peran.values.byName((json['peran'] as String).toLowerCase()),
      kapal: kapal == null
          ? null
          : KapalTertaut.dariJson(kapal as Map<String, dynamic>),
    );
  }
}
