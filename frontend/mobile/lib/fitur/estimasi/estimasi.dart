import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../pantauan/pantauan.dart';
import 'layanan_estimasi_tiruan.dart';

/// Mengikuti skema `PerbaruiEstimasi` di `contracts/openapi.yaml`. Waktu dalam
/// UTC.
typedef IsianEstimasi = ({
  DateTime estimasiBaru,
  String alasan,
  DateTime waktuPerubahan,

  /// Versi pelayaran yang sedang dilihat pengguna.
  int versi,
});

/// Penolakan API-4 dengan kalimat dari server.
class GalatEstimasi extends GalatCatatan {
  const GalatEstimasi(
    super.pesan, {
    this.galatEstimasi,
    this.galatAlasan,
    this.perluMuatUlang = false,
  });

  /// Pesan untuk kolom `estimasi_baru`.
  final String? galatEstimasi;

  /// Pesan untuk kolom `alasan`.
  final String? galatAlasan;

  /// Pelayarannya sudah diubah orang lain (`VERSI_BERBEDA`).
  final bool perluMuatUlang;
}

/// Mengubah estimasi pulang (API-4). Penolakan dilempar sebagai
/// [GalatEstimasi].
abstract interface class LayananEstimasi {
  /// Menghasilkan `true` bila ada kasus keterlambatan yang direset.
  Future<bool> perbarui(String idPelayaran, IsianEstimasi isian);
}

/// Masih data tiruan. Ganti di sini setelah klien API-4 tersedia.
final layananEstimasiProvider = Provider<LayananEstimasi>(
  (ref) => LayananEstimasiTiruan(ref.watch(layananPantauanProvider)),
);

/// MENUNGGU INTEGRASI: sementara selalu dianggap terhubung. Ganti dengan
/// pemeriksaan server.
final adaKoneksiProvider = Provider<bool>((ref) => true);

/// Perubahan terbaru dari Nelayan yang disertai alasan.
PerubahanEstimasi? alasanTerakhirNelayan(List<PerubahanEstimasi> riwayat) {
  for (final satu in riwayat.reversed) {
    if (satu.peranPelaku == Peran.nelayan && satu.alasan != null) return satu;
  }
  return null;
}
