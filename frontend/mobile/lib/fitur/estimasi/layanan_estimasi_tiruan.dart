import 'package:flutter/foundation.dart';

import '../pantauan/layanan_pantauan_tiruan.dart';
import '../pantauan/pantauan.dart';
import 'estimasi.dart';

/// Pengganti server selama klien API-4 belum tersedia.
///
/// Di build rilis semua permintaan ditolak. Hapus berkas ini setelah API
/// tersambung.
class LayananEstimasiTiruan implements LayananEstimasi {
  LayananEstimasiTiruan(this._pantauan, {this.rilis = kReleaseMode});

  final LayananPantauan _pantauan;
  final bool rilis;

  @override
  Future<bool> perbarui(String idPelayaran, IsianEstimasi isian) async {
    if (rilis) {
      throw const GalatEstimasi(
        'Perubahan estimasi belum tersedia di versi ini.',
      );
    }
    final detail = await _pantauan.detail(idPelayaran);
    final pelayaran = detail.pelayaran;
    if (isian.alasan.trim().isEmpty) {
      throw const GalatEstimasi(
        'Periksa kembali isian Anda.',
        galatAlasan: 'Alasan perubahan wajib diisi.',
      );
    }
    if (!pelayaran.status.aktif) {
      throw const GalatEstimasi(
        'Pelayaran sudah Selesai/Dibatalkan dan hanya dapat dibaca.',
        perluMuatUlang: true,
      );
    }
    if (pelayaran.versi != isian.versi) {
      throw const GalatEstimasi(
        'Data sudah berubah. Muat ulang, lalu coba lagi.',
        perluMuatUlang: true,
      );
    }

    if (_pantauan case final LayananPantauanTiruan tiruan) {
      tiruan.terapkanEstimasi(detail, (
        lama: pelayaran.estimasiPulang,
        baru: isian.estimasiBaru,
        alasan: isian.alasan,
        waktu: isian.waktuPerubahan,
        pelaku: 'Budi Hartono',
        peranPelaku: Peran.pengelola,
      ));
    }
    return pelayaran.terlambat;
  }
}
