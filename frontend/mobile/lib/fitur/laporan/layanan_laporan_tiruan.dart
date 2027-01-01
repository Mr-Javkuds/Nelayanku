import 'package:flutter/foundation.dart';

import '../pantauan/layanan_pantauan_tiruan.dart';
import '../pantauan/pantauan.dart';
import 'laporan.dart';

/// Pengganti server selama klien API-18 belum tersedia.
///
/// Angka bulanan hanya dari transaksi contoh yang bertanggal di dokumen desain,
/// jadi jumlahnya tidak sama dengan angka tahunan. Di build rilis semua
/// permintaan ditolak. Hapus berkas ini setelah API tersambung.
class LayananLaporanTiruan implements LayananLaporan {
  const LayananLaporanTiruan(
    this._pantauan, {
    this.jeda = const Duration(milliseconds: 400),
    this.rilis = kReleaseMode,
  });

  final LayananPantauanUsulan _pantauan;

  /// Meniru waktu tunggu jaringan.
  final Duration jeda;
  final bool rilis;

  static final _idJaya = LayananPantauanTiruan.contoh.first.pelayaran.idKapal;

  @override
  Future<Laporan> muat(PermintaanLaporan permintaan) async {
    if (rilis) {
      throw const GalatCatatan('Laporan belum tersedia di versi ini.');
    }
    await Future<void>.delayed(jeda);
    final (:idKapal, :periode, :idPelayaran, :tahun, :bulan) = permintaan;
    final milikJaya = idKapal == _idJaya && tahun == 2026;
    final keuangan = switch (periode) {
      JenisPeriode.pelayaran => await _pantauan.keuangan(idPelayaran!),
      JenisPeriode.tahun when milikJaya => _hitung(
        pendapatan: 282000000,
        biayaOperasional: 103000000,
        biayaPerawatan: 9000000,
        biayaUmum: 3200000,
        isFinal: false,
      ),
      JenisPeriode.bulan when milikJaya => switch (bulan) {
        DateTime.july => _hitung(biayaOperasional: 18500000, isFinal: false),
        DateTime.september => _hitung(biayaPerawatan: 2750000, isFinal: false),
        DateTime.december => _hitung(pendapatan: 11000000, isFinal: false),
        _ => _hitung(),
      },
      _ => _hitung(),
    };
    return (
      adaData:
          keuangan.pendapatan > 0 ||
          keuangan.biayaOperasional > 0 ||
          keuangan.biayaPerawatan > 0,
      keuangan: keuangan,
    );
  }

  static Keuangan _hitung({
    int pendapatan = 0,
    int biayaOperasional = 0,
    int biayaPerawatan = 0,
    int biayaUmum = 0,
    bool isFinal = true,
  }) => (
    pendapatan: pendapatan,
    biayaOperasional: biayaOperasional,
    biayaPerawatan: biayaPerawatan,
    labaRugi: pendapatan - biayaOperasional - biayaPerawatan,
    biayaUmum: biayaUmum,
    isFinal: isFinal,
    perluDicek: false,
  );
}
