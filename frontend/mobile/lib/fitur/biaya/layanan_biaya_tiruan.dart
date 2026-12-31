import 'package:flutter/foundation.dart';

import 'biaya.dart';

/// Pengganti penyimpanan lokal selama fungsinya belum tersedia.
///
/// Isinya biaya contoh dari Figma dan kembali seperti semula
/// setiap kali aplikasi dibuka. Di build rilis semua permintaan ditolak. Hapus
/// berkas ini setelah penyimpanan lokal tersambung.
class LayananBiayaTiruan implements LayananBiaya {
  LayananBiayaTiruan({
    this.jeda = const Duration(milliseconds: 400),
    this.rilis = kReleaseMode,
    IsiBiaya? isi,
  }) : _isi = isi ?? contoh;

  static const PelayaranCatatan pelayaranContoh = (
    idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f2001',
    kode: 'PLY-2026-014',
    ditutup: false,
  );

  static final IsiBiaya contoh = (
    catatan: [
      (
        idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f5001',
        isian: (
          kategori: KategoriBiaya.bahanBakar,
          tanggal: DateTime(2026, 7, 14),
          jumlah: 18500000,
          keterangan: 'Isi solar di Benoa',
          pelayaran: pelayaranContoh,
        ),
        pembelian: false,
      ),
      (
        idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f5002',
        isian: (
          kategori: KategoriBiaya.pelabuhan,
          tanggal: DateTime(2026, 12, 12),
          jumlah: 1250000,
          keterangan: 'Retribusi Pelabuhan Ambon',
          pelayaran: pelayaranContoh,
        ),
        pembelian: false,
      ),
      (
        idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f5003',
        isian: (
          kategori: KategoriBiaya.lainLain,
          tanggal: DateTime(2026, 11, 5),
          jumlah: 3200000,
          keterangan: 'Perpanjangan izin kapal',
          pelayaran: null,
        ),
        pembelian: false,
      ),
    ],
    pelayaranAktif: pelayaranContoh,
  );

  /// Meniru waktu tunggu penyimpanan.
  final Duration jeda;
  final bool rilis;
  IsiBiaya _isi;
  int _nomor = 0;

  Future<void> _tunggu() async {
    if (rilis) {
      throw const GalatCatatan('Data biaya belum tersedia di versi ini.');
    }
    await Future<void>.delayed(jeda);
  }

  void _simpan(List<CatatanBiaya> catatan) =>
      _isi = (catatan: catatan, pelayaranAktif: _isi.pelayaranAktif);

  /// Penjaga terakhir bila formulirnya kelewatan.
  void _periksaIsian(IsianBiaya isian) {
    if (isian.jumlah <= 0) {
      throw const GalatCatatan('Jumlah harus lebih dari 0.');
    }
    if (isian.pelayaran?.ditutup ?? false) {
      throw const GalatCatatan(pesanPelayaranDitutup);
    }
  }

  /// Memastikan catatannya ada dan masih boleh diubah atau dihapus.
  void _periksaBolehUbah(String idLokal) {
    final catatan = _isi.catatan.firstWhere(
      (satu) => satu.idLokal == idLokal,
      orElse: () => throw const GalatCatatan('Data tidak ditemukan.'),
    );
    if (catatan.isian.pelayaran?.ditutup ?? false) {
      throw const GalatCatatan(pesanPelayaranDitutup);
    }
  }

  @override
  Future<IsiBiaya> muat() async {
    await _tunggu();
    return _isi;
  }

  @override
  Future<void> catat(IsianBiaya isian) async {
    await _tunggu();
    _periksaIsian(isian);
    _simpan([
      ..._isi.catatan,
      (idLokal: 'biaya-tiruan-${++_nomor}', isian: isian, pembelian: false),
    ]);
  }

  @override
  Future<void> ubah(String idLokal, IsianBiaya isian) async {
    await _tunggu();
    _periksaBolehUbah(idLokal);
    _periksaIsian(isian);
    _simpan([
      for (final satu in _isi.catatan)
        if (satu.idLokal == idLokal)
          (idLokal: idLokal, isian: isian, pembelian: false)
        else
          satu,
    ]);
  }

  @override
  Future<void> hapus(String idLokal) async {
    await _tunggu();
    _periksaBolehUbah(idLokal);
    _simpan([
      for (final satu in _isi.catatan)
        if (satu.idLokal != idLokal) satu,
    ]);
  }
}
