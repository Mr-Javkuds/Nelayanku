import 'package:api_client/api_client.dart' as api;

import 'kapal.dart';

/// Kapal dari server (API-12, API-13).
///
/// Semua kegagalan diubah menjadi [GalatKapal] supaya layar cukup mengenal
/// satu jenis galat.
class LayananKapalApi implements LayananKapal {
  const LayananKapalApi(this._klien, this._token);

  final api.KlienKapal _klien;
  final String _token;

  @override
  Future<List<KapalSaya>> daftar() => _jalankan(
    () async => (await _klien.daftar(token: _token)).map(_keKapal).toList(),
  );

  @override
  Future<KapalSaya> buat(ProfilKapal profil) => _jalankan(
    () async => _keKapal(
      await _klien.buat(
        token: _token,
        namaKapal: profil.namaKapal,
        nomorRegistrasi: profil.nomorRegistrasi,
        pangkalan: profil.pangkalan,
        catatan: profil.catatan,
      ),
    ),
    // Kapalnya mungkin sudah tersimpan dan tidak bisa dihapus, jadi pengguna
    // tidak diminta langsung mencoba lagi.
    pesanTanpaJawaban:
        'Jawaban server tidak diterima. '
        'Periksa daftar kapal sebelum menyimpan lagi.',
  );

  @override
  Future<KapalSaya> ubah(String id, Map<String, String?> perubahan) =>
      _jalankan(
        () async => _keKapal(await _klien.ubah(id, perubahan, token: _token)),
      );

  /// [pesanTanpaJawaban] menggantikan pesan saat waktu habis, koneksi putus,
  /// atau jawaban tidak terbaca, karena server mungkin sudah menyimpan data.
  Future<T> _jalankan<T>(
    Future<T> Function() permintaan, {
    String? pesanTanpaJawaban,
  }) async {
    try {
      return await permintaan();
    } on api.GalatApi catch (galat) {
      throw switch (galat) {
        api.GalatServer(:final pesan, :final kolom) => GalatKapal(
          pesan,
          kolom: kolom,
        ),
        api.GalatKomunikasi(:final pesan) => GalatKapal(
          pesanTanpaJawaban ?? pesan,
        ),
        api.GalatPermintaan(:final pesan) => GalatKapal(pesan),
      };
    }
  }

  static KapalSaya _keKapal(api.Kapal kapal) => (
    id: kapal.idKapal,
    profil: (
      namaKapal: kapal.namaKapal,
      nomorRegistrasi: kapal.nomorRegistrasi,
      pangkalan: kapal.pangkalan,
      catatan: kapal.catatan,
    ),
    namaNakhoda: kapal.namaNakhoda,
    status: switch (kapal.statusPelayaran) {
      null => null,
      api.StatusPelayaranAktif.persiapan => StatusAktif.persiapan,
      api.StatusPelayaranAktif.berlayar => StatusAktif.berlayar,
    },
    terlambat: kapal.terlambat,
  );
}
