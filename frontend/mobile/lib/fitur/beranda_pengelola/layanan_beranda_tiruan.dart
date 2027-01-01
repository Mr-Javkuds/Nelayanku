import 'package:flutter/foundation.dart';

import '../kapal/kapal.dart' show LayananKapal;
import '../pantauan/pantauan.dart';
import 'beranda_pengelola.dart';

/// Pengganti server selama klien API-17 belum tersedia.
///
/// Isinya disusun dari data contoh pantauan, supaya angkanya sama dengan layar
/// lain. Di build rilis semua permintaan ditolak. Hapus berkas ini setelah API
/// tersambung.
class LayananBerandaTiruan implements LayananBeranda {
  LayananBerandaTiruan({
    required this.kapal,
    required this.pantauan,
    required this.usulan,
    required this.sekarang,
    this.rilis = kReleaseMode,
  });

  final LayananKapal kapal;
  final LayananPantauan pantauan;
  final LayananPantauanUsulan usulan;
  final DateTime Function() sekarang;
  final bool rilis;

  @override
  Future<IsiBeranda> muat(String idKapal) async {
    if (rilis) {
      throw const GalatCatatan('Data beranda belum tersedia di versi ini.');
    }
    final terlambat = [
      for (final satu in await kapal.daftar())
        if (satu.terlambat) satu,
    ].length;
    final daftar = await pantauan.daftar(idKapal);
    final pelayaran = daftar.data
        .where((satu) => satu.status.aktif)
        .firstOrNull;
    if (pelayaran == null) {
      return (
        sinkronTerakhir: null,
        jumlahKapalTerlambat: terlambat,
        pelayaran: null,
        kasus: null,
        catatanTerbaru: null,
        persinggahanTerakhir: null,
        keuangan: null,
      );
    }

    final detail = await pantauan.detail(pelayaran.id);
    final singgah = terbaruDulu(
      detail.persinggahan,
      (satu) => satu.tiba,
    ).firstOrNull;
    final estimasi = pelayaran.estimasiPulang;
    return (
      sinkronTerakhir: detail.sinkronTerakhir,
      jumlahKapalTerlambat: terlambat,
      pelayaran: pelayaran,
      kasus: pelayaran.terlambat
          ? (
              id: 'kasus-tiruan-${pelayaran.id}',
              estimasiAcuan: estimasi,
              hariTerlambat: -sisaHari(estimasi.toLocal(), sekarang()),
            )
          : null,
      catatanTerbaru: kabarTerakhir(detail),
      persinggahanTerakhir: singgah == null
          ? null
          : (lokasi: singgah.lokasi, tiba: singgah.tiba),
      keuangan: await usulan.keuangan(pelayaran.id),
    );
  }
}
