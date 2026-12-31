import 'package:flutter/foundation.dart';

import 'perawatan.dart';

/// Pengganti penyimpanan lokal selama fungsinya belum tersedia.
///
/// Isinya perawatan contoh dari dokumen desain dan kembali seperti semula
/// setiap kali aplikasi dibuka. Di build rilis semua permintaan ditolak. Hapus
/// berkas ini setelah penyimpanan lokal tersambung.
class LayananPerawatanTiruan implements LayananPerawatan {
  LayananPerawatanTiruan({
    this.jeda = const Duration(milliseconds: 400),
    this.rilis = kReleaseMode,
    IsiPerawatan? isi,
  }) : _isi = isi ?? contoh;

  static const PelayaranCatatan pelayaranContoh = (
    idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f2001',
    kode: 'PLY-2026-014',
    ditutup: false,
  );

  static final IsiPerawatan contoh = (
    catatan: [
      (
        idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f4001',
        isian: (
          jenis: JenisPerawatan.rutin,
          tanggal: DateTime(2026, 12, 24),
          deskripsi: 'Servis mesin bantu',
          biaya: 0,
          status: StatusPerawatan.terjadwal,
          jadwalBerikutnya: null,
          pelayaran: null,
        ),
      ),
      (
        idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f4002',
        isian: (
          jenis: JenisPerawatan.perbaikan,
          tanggal: DateTime(2026, 9, 3),
          deskripsi: 'Ganti impeller pompa air',
          biaya: 2750000,
          status: StatusPerawatan.selesai,
          jadwalBerikutnya: null,
          pelayaran: pelayaranContoh,
        ),
      ),
    ],
    pelayaranAktif: pelayaranContoh,
  );

  /// Meniru waktu tunggu penyimpanan.
  final Duration jeda;
  final bool rilis;
  IsiPerawatan _isi;
  int _nomor = 0;

  Future<void> _tunggu() async {
    if (rilis) {
      throw const GalatCatatan('Data perawatan belum tersedia di versi ini.');
    }
    await Future<void>.delayed(jeda);
  }

  void _simpan(List<CatatanPerawatan> catatan) =>
      _isi = (catatan: catatan, pelayaranAktif: _isi.pelayaranAktif);

  /// Penjaga terakhir bila formulirnya kelewatan (SRS-F07 uji 1 dan 2).
  void _periksaIsian(IsianPerawatan isian) {
    if (isian.deskripsi.trim().isEmpty) {
      throw const GalatCatatan('Deskripsi wajib diisi.');
    }
    if (isian.biaya < 0) {
      throw const GalatCatatan('Biaya tidak boleh negatif.');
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
  Future<IsiPerawatan> muat() async {
    await _tunggu();
    return _isi;
  }

  @override
  Future<void> catat(IsianPerawatan isian) async {
    await _tunggu();
    _periksaIsian(isian);
    _simpan([
      ..._isi.catatan,
      (idLokal: 'perawatan-tiruan-${++_nomor}', isian: isian),
    ]);
  }

  @override
  Future<void> ubah(String idLokal, IsianPerawatan isian) async {
    await _tunggu();
    _periksaBolehUbah(idLokal);
    _periksaIsian(isian);
    _simpan([
      for (final satu in _isi.catatan)
        if (satu.idLokal == idLokal) (idLokal: idLokal, isian: isian) else satu,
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
