import 'package:flutter/foundation.dart';

import 'laba_rugi.dart';

/// Pengganti penyimpanan lokal selama fungsinya belum tersedia.
///
/// Isinya penjualan contoh dari Figma. Di build rilis semua permintaan ditolak.
/// Hapus berkas ini setelah penyimpanan lokal tersambung.
class LayananLabaRugiTiruan implements LayananLabaRugi {
  LayananLabaRugiTiruan({
    this.jeda = const Duration(milliseconds: 400),
    this.rilis = kReleaseMode,
    Map<String, PenjualanPelayaran>? isi,
  }) : _isi = isi ?? contoh;

  static const idContoh = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f2001';

  static const Map<String, PenjualanPelayaran> contoh = {
    idContoh: (
      kode: 'PLY-2026-014',
      status: StatusPelayaran.berlayar,
      penjualan: [
        (jumlahX100: 50000, hargaPerKg: 22000, total: 11000000),
        (jumlahX100: 80000, hargaPerKg: 21000, total: 16800000),
        (jumlahX100: 120000, hargaPerKg: 21000, total: 25200000),
      ],
    ),
  };

  /// Meniru waktu tunggu penyimpanan.
  final Duration jeda;
  final bool rilis;
  final Map<String, PenjualanPelayaran> _isi;

  @override
  Future<PenjualanPelayaran> muat(String idPelayaran) async {
    if (rilis) {
      throw const GalatCatatan('Laba/rugi belum tersedia di versi ini.');
    }
    await Future<void>.delayed(jeda);
    return _isi[idPelayaran] ??
        (throw const GalatCatatan('Data tidak ditemukan.'));
  }
}
