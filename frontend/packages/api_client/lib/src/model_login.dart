/// Peran pengguna sesuai skema `Peran` pada `contracts/openapi.yaml`.
enum Peran {
  nelayan('NELAYAN'),
  pengelola('PENGELOLA'),
  admin('ADMIN');

  const Peran(this.nilai);

  /// Nilai string sesuai kontrak OpenAPI.
  final String nilai;

  /// Mengubah nilai string dari JSON menjadi [Peran], atau `null` bila tidak dikenal.
  static Peran? dariNilai(String nilai) {
    for (final peran in values) {
      if (peran.nilai == nilai) {
        return peran;
      }
    }
    return null;
  }
}

/// Isi permintaan login sesuai skema `PermintaanLogin` pada `contracts/openapi.yaml`.
class PermintaanLogin {
  const PermintaanLogin({
    required this.namaPengguna,
    required this.kataSandi,
    this.platform = platformAndroid,
  });

  static const String platformAndroid = 'ANDROID';
  static const String platformWeb = 'WEB';

  final String namaPengguna;
  final String kataSandi;
  final String platform;

  /// Mengubah permintaan menjadi objek JSON sesuai kontrak.
  Map<String, Object?> keJson() => {
    'nama_pengguna': namaPengguna,
    'kata_sandi': kataSandi,
    'platform': platform,
  };

  @override
  String toString() =>
      'PermintaanLogin(namaPengguna: $namaPengguna, platform: $platform)';
}

/// Isi jawaban login berhasil (200) sesuai skema `JawabanLogin` pada `contracts/openapi.yaml`.
class JawabanLogin {
  const JawabanLogin({
    required this.peran,
    required this.idKapal,
    required this.kedaluwarsa,
    this.token,
  });

  /// Token sesi. Selalu ada untuk login platform `ANDROID`.
  final String? token;

  /// Peran akun yang berhasil masuk.
  final Peran peran;

  /// ID kapal tertaut. Terisi untuk `NELAYAN`, `null` untuk peran lain.
  final String? idKapal;

  /// Waktu kedaluwarsa sesi dalam UTC.
  final DateTime kedaluwarsa;

  /// Membaca [JawabanLogin] dari objek JSON sesuai kontrak.
  ///
  /// Melempar [FormatException] bila ada bidang wajib yang hilang atau tipenya salah.
  factory JawabanLogin.dariJson(Map<String, Object?> json) {
    final tokenMentah = json['token'];
    if (tokenMentah is! String?) {
      throw const FormatException('Bidang token harus berupa teks.');
    }

    final peranMentah = json['peran'];
    if (peranMentah is! String) {
      throw const FormatException('Bidang peran wajib berupa teks.');
    }
    final peran = Peran.dariNilai(peranMentah);
    if (peran == null) {
      throw const FormatException('Nilai peran tidak dikenal.');
    }

    if (!json.containsKey('id_kapal')) {
      throw const FormatException('Bidang id_kapal wajib ada.');
    }
    final idKapalMentah = json['id_kapal'];
    if (idKapalMentah is! String?) {
      throw const FormatException(
        'Bidang id_kapal harus berupa teks atau null.',
      );
    }

    final kedaluwarsaMentah = json['kedaluwarsa'];
    if (kedaluwarsaMentah is! String) {
      throw const FormatException(
        'Bidang kedaluwarsa wajib berupa teks waktu.',
      );
    }
    final kedaluwarsa = DateTime.tryParse(kedaluwarsaMentah);
    if (kedaluwarsa == null) {
      throw const FormatException('Format waktu kedaluwarsa tidak sah.');
    }

    return JawabanLogin(
      token: tokenMentah,
      peran: peran,
      idKapal: idKapalMentah,
      kedaluwarsa: kedaluwarsa.toUtc(),
    );
  }

  @override
  String toString() =>
      'JawabanLogin(peran: ${peran.nilai}, idKapal: $idKapal, '
      'kedaluwarsa: ${kedaluwarsa.toUtc().toIso8601String()})';
}
