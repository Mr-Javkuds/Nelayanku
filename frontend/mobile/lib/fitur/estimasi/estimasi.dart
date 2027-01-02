import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/sesi_provider.dart';
import '../../data/database_lokal.dart';
import '../../data/database_provider.dart';
import '../../data/tabel_pelayaran.dart';
import '../pantauan/pantauan.dart';
import 'layanan_estimasi_tiruan.dart';

export '../../app/koneksi_provider.dart' show adaKoneksiProvider;

/// Pelayaran kapal di sesi beserta riwayat `ESTIMASI` dari database lokal
/// (NEL-06, SRS-F04). `null` bila tidak ada atau milik kapal lain.
final dataEstimasiLokalProvider = StreamProvider.autoDispose
    .family<
      ({DataPelayaran pelayaran, List<PerubahanEstimasi> riwayat})?,
      String
    >((ref, idPelayaran) {
      final idKapal = ref.watch(sesiProvider.select((s) => s?.idKapal)) ?? '';
      return ref
          .watch(databaseLokalProvider)
          .pantauPelayaran(idLokal: idPelayaran, idKapal: idKapal)
          .map(
            (hasil) => hasil == null
                ? null
                : (
                    pelayaran: hasil.pelayaran,
                    riwayat: [
                      for (final r in hasil.riwayat)
                        if (r.jenis == JenisRiwayat.estimasi)
                          (
                            lama: r.nilaiLama == null
                                ? null
                                : DateTime.parse(r.nilaiLama!).toUtc(),
                            baru: DateTime.parse(r.nilaiBaru).toUtc(),
                            alasan: r.alasan,
                            waktu: r.waktuPerubahan.toUtc(),
                            pelaku: r.namaPelaku,
                            peranPelaku: r.peranPelaku == 'PENGELOLA'
                                ? Peran.pengelola
                                : Peran.nelayan,
                          ),
                    ],
                  ),
          );
    }, retry: (_, _) => null);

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

/// Perubahan terbaru dari Nelayan yang disertai alasan.
PerubahanEstimasi? alasanTerakhirNelayan(List<PerubahanEstimasi> riwayat) {
  for (final satu in riwayat.reversed) {
    if (satu.peranPelaku == Peran.nelayan && satu.alasan != null) return satu;
  }
  return null;
}
