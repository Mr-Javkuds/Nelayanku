enum Peran { nelayan, pengelola, admin }

class JawabanLogin {
  const JawabanLogin({
    required this.token,
    required this.peran,
    required this.idKapal,
    required this.kedaluwarsa,
  });

  final String token;
  final Peran peran;
  final String? idKapal;
  final DateTime kedaluwarsa;

  factory JawabanLogin.dariJson(Map<String, dynamic> json) {
    final token = json['token'] as String;
    if (token.isEmpty) {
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
