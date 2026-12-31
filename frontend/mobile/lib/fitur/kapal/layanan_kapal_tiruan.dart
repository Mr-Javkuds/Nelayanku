import 'package:flutter/foundation.dart';

import 'kapal.dart';

/// Pengganti server selama klien API kapal belum tersedia.
///
/// Isinya kapal contoh dari dokumen desain dan kembali seperti semula setiap
/// kali aplikasi dibuka. Di build rilis semua permintaan ditolak. Hapus berkas
/// ini setelah API tersambung.
class LayananKapalTiruan implements LayananKapal {
  LayananKapalTiruan({
    this.jeda = const Duration(milliseconds: 400),
    this.rilis = kReleaseMode,
    List<KapalSaya>? kapal,
  }) : _kapal = [...kapal ?? _contoh];

  static const List<KapalSaya> _contoh = [
    (
      id: '5b1d7a52-0c1e-4c55-8a3c-2f6b9d0e1001',
      profil: (
        namaKapal: 'KM Sinar Laut Jaya',
        nomorRegistrasi: 'GT.120 No. 4521/Ba',
        pangkalan: pangkalanBawaan,
        catatan: null,
      ),
      namaNakhoda: 'Sutrisno',
      status: StatusAktif.berlayar,
      terlambat: false,
    ),
    (
      id: '5b1d7a52-0c1e-4c55-8a3c-2f6b9d0e1002',
      profil: (
        namaKapal: 'KM Sinar Laut Abadi',
        nomorRegistrasi: null,
        pangkalan: pangkalanBawaan,
        catatan: null,
      ),
      namaNakhoda: null,
      status: null,
      terlambat: false,
    ),
  ];

  /// Meniru waktu tunggu jaringan.
  final Duration jeda;
  final bool rilis;
  final List<KapalSaya> _kapal;

  Future<void> _tunggu() async {
    if (rilis) {
      throw const GalatKapal('Data kapal belum tersedia di versi ini.');
    }
    await Future<void>.delayed(jeda);
  }

  void _periksaNama(String nama) {
    if (nama.isNotEmpty) return;
    throw const GalatKapal(
      'Periksa kembali isian Anda.',
      kolom: {KolomKapal.nama: 'Nama kapal wajib diisi.'},
    );
  }

  @override
  Future<List<KapalSaya>> daftar() async {
    await _tunggu();
    return List.unmodifiable(_kapal);
  }

  @override
  Future<KapalSaya> buat(ProfilKapal profil) async {
    await _tunggu();
    _periksaNama(profil.namaKapal);
    final KapalSaya kapal = (
      id: 'kapal-tiruan-${_kapal.length + 1}',
      profil: profil,
      namaNakhoda: null,
      status: null,
      terlambat: false,
    );
    _kapal.add(kapal);
    return kapal;
  }

  @override
  Future<KapalSaya> ubah(String id, Map<String, String?> perubahan) async {
    await _tunggu();
    final urutan = _kapal.indexWhere((kapal) => kapal.id == id);
    if (urutan < 0) throw const GalatKapal('Data tidak ditemukan.');

    final lama = _kapal[urutan];
    String? nilai(String kolom, String? semula) =>
        perubahan.containsKey(kolom) ? perubahan[kolom] : semula;

    final nama = nilai(KolomKapal.nama, lama.profil.namaKapal) ?? '';
    _periksaNama(nama);
    return _kapal[urutan] = (
      id: lama.id,
      profil: (
        namaKapal: nama,
        nomorRegistrasi: nilai(
          KolomKapal.nomorRegistrasi,
          lama.profil.nomorRegistrasi,
        ),
        pangkalan:
            nilai(KolomKapal.pangkalan, lama.profil.pangkalan) ??
            pangkalanBawaan,
        catatan: nilai(KolomKapal.catatan, lama.profil.catatan),
      ),
      namaNakhoda: lama.namaNakhoda,
      status: lama.status,
      terlambat: lama.terlambat,
    );
  }
}
