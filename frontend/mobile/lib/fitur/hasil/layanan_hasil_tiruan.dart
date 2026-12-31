import 'package:flutter/foundation.dart';

import 'hasil.dart';

/// Pengganti database lokal selama fungsinya belum tersedia.
///
/// Isinya kembali seperti semula setiap kali aplikasi dibuka, dan di build
/// rilis semua permintaan ditolak. Hanya stok yang diperiksa di sini; aturan
/// lengkapnya ada di layanan lokal. Hapus berkas ini setelah tersambung.
class LayananHasilTiruan implements LayananHasil {
  LayananHasilTiruan({this.rilis = kReleaseMode, IsiHasil? isi})
    : _isi = isi ?? contoh();

  static IsiHasil contoh() => (
    waktuBerangkat: DateTime.now().toUtc().subtract(const Duration(days: 30)),
    jenis: [
      (idLokal: 'cakalang', namaIkan: 'Cakalang'),
      (idLokal: 'tongkol', namaIkan: 'Tongkol'),
    ],
    tangkapan: [
      (
        idLokal: 't1',
        namaIkan: 'Tongkol',
        isian: (
          idJenis: 'tongkol',
          tanggal: DateTime.now().subtract(const Duration(days: 3)),
          lokasiPerairan: 'Laut Banda',
          beratX100: 120000,
        ),
      ),
    ],
    penjualan: [],
  );

  final bool rilis;
  IsiHasil _isi;
  int _nomor = 0;

  String _idBaru() => 'hasil-tiruan-${++_nomor}';

  String _nama(String idJenis) =>
      _isi.jenis.firstWhere((satu) => satu.idLokal == idJenis).namaIkan;

  /// Mengganti isi, kecuali ada stok yang menjadi negatif (D03).
  void _simpan({
    List<CatatanTangkapan>? tangkapan,
    List<CatatanPenjualan>? penjualan,
    required String pesanStok,
  }) {
    final IsiHasil baru = (
      waktuBerangkat: _isi.waktuBerangkat,
      jenis: _isi.jenis,
      tangkapan: tangkapan ?? _isi.tangkapan,
      penjualan: penjualan ?? _isi.penjualan,
    );
    if (baru.jenis.any((satu) => stokX100(baru, satu.idLokal) < 0)) {
      throw GalatCatatan(pesanStok);
    }
    _isi = baru;
  }

  static const _sudahTerjual = 'Tidak bisa diubah. Ikannya sudah terjual.';
  static const _melebihiStok = 'Jumlah dijual melebihi stok.';

  @override
  Future<IsiHasil> muat() async {
    if (rilis) {
      throw const GalatCatatan('Data hasil belum tersedia di versi ini.');
    }
    return _isi;
  }

  @override
  Future<String> tambahJenis({required String nama, String? keterangan}) async {
    final sama = nama.trim().toLowerCase();
    if (_isi.jenis.any((satu) => satu.namaIkan.toLowerCase() == sama)) {
      throw const GalatCatatan('Jenis ikan sudah ada.');
    }
    final id = _idBaru();
    _isi = (
      waktuBerangkat: _isi.waktuBerangkat,
      jenis: [..._isi.jenis, (idLokal: id, namaIkan: nama.trim())]
        ..sort((a, b) => a.namaIkan.compareTo(b.namaIkan)),
      tangkapan: _isi.tangkapan,
      penjualan: _isi.penjualan,
    );
    return id;
  }

  @override
  Future<void> catatTangkapan(IsianTangkapan isian) async => _simpan(
    tangkapan: [
      ..._isi.tangkapan,
      (idLokal: _idBaru(), namaIkan: _nama(isian.idJenis), isian: isian),
    ],
    pesanStok: _sudahTerjual,
  );

  @override
  Future<void> ubahTangkapan(String idLokal, IsianTangkapan isian) async =>
      _simpan(
        tangkapan: [
          for (final satu in _isi.tangkapan)
            if (satu.idLokal == idLokal)
              (idLokal: idLokal, namaIkan: _nama(isian.idJenis), isian: isian)
            else
              satu,
        ],
        pesanStok: _sudahTerjual,
      );

  @override
  Future<void> hapusTangkapan(String idLokal) async => _simpan(
    tangkapan: [
      for (final satu in _isi.tangkapan)
        if (satu.idLokal != idLokal) satu,
    ],
    pesanStok: _sudahTerjual,
  );

  @override
  Future<void> catatPenjualan(
    IsianPenjualan isian, {
    required bool tanggalDikonfirmasi,
  }) async => _simpan(
    penjualan: [
      ..._isi.penjualan,
      (idLokal: _idBaru(), namaIkan: _nama(isian.idJenis), isian: isian),
    ],
    pesanStok: _melebihiStok,
  );

  @override
  Future<void> ubahPenjualan(
    String idLokal,
    IsianPenjualan isian, {
    required bool tanggalDikonfirmasi,
  }) async => _simpan(
    penjualan: [
      for (final satu in _isi.penjualan)
        if (satu.idLokal == idLokal)
          (idLokal: idLokal, namaIkan: _nama(isian.idJenis), isian: isian)
        else
          satu,
    ],
    pesanStok: _melebihiStok,
  );

  @override
  Future<void> hapusPenjualan(String idLokal) async => _simpan(
    penjualan: [
      for (final satu in _isi.penjualan)
        if (satu.idLokal != idLokal) satu,
    ],
    pesanStok: _melebihiStok,
  );
}
