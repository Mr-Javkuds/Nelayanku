import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/sesi_provider.dart' show butuhSesiPengelola;
import '../pantauan/pantauan.dart';
import 'layanan_laporan_tiruan.dart';

enum JenisPeriode {
  pelayaran('Per pelayaran'),
  bulan('Bulanan'),
  tahun('Tahunan');

  const JenisPeriode(this.label);

  final String label;
}

/// Parameter `GET /laporan` di `contracts/openapi.yaml`. Satu laporan memuat
/// satu kapal.
typedef PermintaanLaporan = ({
  String idKapal,
  JenisPeriode periode,

  /// Hanya untuk laporan per pelayaran.
  String? idPelayaran,

  /// Untuk laporan bulanan dan tahunan.
  int? tahun,

  /// Hanya untuk laporan bulanan. 1 berarti Januari.
  int? bulan,
});

/// Bagian skema `Laporan` yang tampil di layar.
typedef Laporan = ({bool adaData, Keuangan keuangan});

/// Laporan kapal milik Pengelola yang sedang masuk (API-18). Semua angkanya
/// dihitung server.
///
/// Penolakan dilempar sebagai [GalatCatatan].
abstract interface class LayananLaporan {
  Future<Laporan> muat(PermintaanLaporan permintaan);
}

/// Masih data tiruan. Ganti di sini setelah klien API-18 tersedia.
final layananLaporanProvider = Provider<LayananLaporan>((ref) {
  butuhSesiPengelola(ref);
  return LayananLaporanTiruan(ref.watch(layananPantauanUsulanProvider));
});

final laporanProvider = FutureProvider.autoDispose
    .family<Laporan, PermintaanLaporan>(
      (ref, permintaan) {
        butuhSesiPengelola(ref);
        return ref.watch(layananLaporanProvider).muat(permintaan);
      },
      // Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
      retry: (_, _) => null,
    );

const namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];
