import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database_provider.dart';
import '../../data/layanan_perawatan_lokal.dart';
import '../catatan/catatan.dart';

export '../catatan/catatan.dart';

/// Batas huruf deskripsi (SRS-F07).
const batasDeskripsi = 500;

enum JenisPerawatan {
  rutin('Rutin'),
  perbaikan('Perbaikan');

  const JenisPerawatan(this.nilai);

  /// Sama dengan nilai di kontrak API.
  final String nilai;
}

enum StatusPerawatan {
  terjadwal('Terjadwal'),
  selesai('Selesai');

  const StatusPerawatan(this.nilai);

  /// Sama dengan nilai di kontrak API.
  final String nilai;
}

/// Mengikuti skema `IsianPerawatan` di `contracts/openapi.yaml`.
typedef IsianPerawatan = ({
  JenisPerawatan jenis,
  DateTime tanggal,
  String deskripsi,

  /// Rupiah, boleh 0.
  int biaya,
  StatusPerawatan status,
  DateTime? jadwalBerikutnya,

  /// Kosong berarti tidak terkait pelayaran.
  PelayaranCatatan? pelayaran,
});

typedef CatatanPerawatan = ({String idLokal, IsianPerawatan isian});

typedef IsiPerawatan = ({
  List<CatatanPerawatan> catatan,

  /// Pelayaran yang masih bisa diberi catatan.
  PelayaranCatatan? pelayaranAktif,
});

/// Perawatan kapal milik Nelayan yang sedang masuk (SRS-F07).
///
/// Penolakan dilempar sebagai [GalatCatatan].
abstract interface class LayananPerawatan {
  Future<IsiPerawatan> muat();

  Future<void> catat(IsianPerawatan isian);

  Future<void> ubah(String idLokal, IsianPerawatan isian);

  Future<void> hapus(String idLokal);
}

/// Disimpan di database lokal akun yang sedang masuk.
final layananPerawatanProvider = Provider<LayananPerawatan>(
  (ref) => LayananPerawatanLokal(ref.watch(databaseLokalProvider)),
);

final isiPerawatanProvider = FutureProvider.autoDispose<IsiPerawatan>(
  (ref) => ref.watch(layananPerawatanProvider).muat(),
  // Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
  retry: (_, _) => null,
);

/// Yang terjadwal, dari yang paling dekat.
List<CatatanPerawatan> perawatanTerjadwal(List<CatatanPerawatan> semua) => [
  for (final satu in semua)
    if (satu.isian.status == StatusPerawatan.terjadwal) satu,
]..sort((a, b) => a.isian.tanggal.compareTo(b.isian.tanggal));

/// Yang sudah selesai, dari yang terbaru.
List<CatatanPerawatan> riwayatPerawatan(List<CatatanPerawatan> semua) => [
  for (final satu in semua)
    if (satu.isian.status == StatusPerawatan.selesai) satu,
]..sort((a, b) => b.isian.tanggal.compareTo(a.isian.tanggal));

/// Pesan untuk kolom jadwal berikutnya, atau `null` bila tidak ada masalah.
String? periksaJadwal(DateTime? tanggal, DateTime? jadwal) =>
    tanggal != null && jadwal != null && !jadwal.isAfter(tanggal)
    ? 'Jadwal berikutnya harus setelah tanggal perawatan.'
    : null;
