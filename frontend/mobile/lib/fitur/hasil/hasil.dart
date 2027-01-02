import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/sesi_provider.dart';
import '../../data/database_provider.dart';
import '../../data/layanan_hasil_lokal.dart';
import '../catatan/catatan.dart';

export '../catatan/catatan.dart';

/// Jenis ikan milik kapal (SRS-F08).
typedef JenisIkanKapal = ({
  String idLokal,
  String namaIkan,
  String? keterangan,
});

/// Mengikuti skema `IsianTangkapan` di `contracts/openapi.yaml`.
typedef IsianTangkapan = ({
  String idJenis,
  DateTime tanggal,
  String? lokasiPerairan,

  /// Perseratus kg, lebih dari 0.
  int beratX100,
});

/// Mengikuti skema `IsianPenjualan` di `contracts/openapi.yaml`.
typedef IsianPenjualan = ({
  String idJenis,
  String? idPersinggahan,
  DateTime tanggal,
  String lokasi,

  /// Perseratus kg, lebih dari 0.
  int jumlahX100,

  /// Rupiah, lebih dari 0.
  int hargaPerKg,
  String? pembeli,
});

typedef CatatanTangkapan = ({
  String idLokal,
  String namaIkan,
  IsianTangkapan isian,
});

typedef CatatanPenjualan = ({
  String idLokal,
  String namaIkan,
  IsianPenjualan isian,
});

typedef IsiHasil = ({
  /// Waktu berangkat (UTC) pelayaran yang sedang Berlayar. Kosong bila tidak
  /// ada yang Berlayar, dan kedua daftar catatannya ikut kosong.
  DateTime? waktuBerangkat,

  /// Urut nama.
  List<JenisIkanKapal> jenis,

  /// Hanya dari pelayaran yang sedang Berlayar.
  List<CatatanTangkapan> tangkapan,
  List<CatatanPenjualan> penjualan,
  List<({String idLokal, String lokasi})> persinggahan,
});

/// Tangkapan dan penjualan pada pelayaran yang sedang Berlayar, untuk kapal
/// milik Nelayan yang sedang masuk (SRS-F08, SRS-F09).
///
/// Semua aturan diperiksa ulang di sini walau layarnya sudah memeriksa.
/// Penolakan dilempar sebagai [GalatCatatan].
abstract interface class LayananHasil {
  Future<IsiHasil> muat();

  /// Menghasilkan id lokal jenis yang baru. Nama yang sudah ada ditolak tanpa
  /// membedakan huruf besar.
  Future<String> tambahJenis({required String nama, String? keterangan});

  /// Mengubah nama dan keterangan jenis ikan. Nama duplikat ditolak tanpa
  /// membedakan huruf besar.
  Future<void> ubahJenis(
    String idLokal, {
    required String nama,
    String? keterangan,
  });

  /// Menandai jenis ikan terhapus. Ditolak bila masih dipakai tangkapan atau
  /// penjualan yang belum dihapus (SYS-DATA-2).
  Future<void> hapusJenis(String idLokal);

  Future<void> catatTangkapan(IsianTangkapan isian);

  /// Ditolak bila stok menjadi negatif (SYS-DATA-1).
  Future<void> ubahTangkapan(String idLokal, IsianTangkapan isian);

  /// Ditolak bila stok menjadi negatif (SYS-DATA-1).
  Future<void> hapusTangkapan(String idLokal);

  /// Ditolak bila melebihi stok (D03), atau bila tanggalnya di luar rentang
  /// pelayaran dan [tanggalDikonfirmasi] `false` (D02).
  Future<void> catatPenjualan(
    IsianPenjualan isian, {
    required bool tanggalDikonfirmasi,
  });

  /// Aturannya sama dengan [catatPenjualan].
  Future<void> ubahPenjualan(
    String idLokal,
    IsianPenjualan isian, {
    required bool tanggalDikonfirmasi,
  });

  Future<void> hapusPenjualan(String idLokal);
}

/// Disimpan di database lokal akun yang sedang masuk.
final layananHasilProvider = Provider<LayananHasil>(
  (ref) => LayananHasilLokal(
    ref.watch(databaseLokalProvider),
    ref.watch(sesiProvider)!,
  ),
);

final isiHasilProvider = FutureProvider.autoDispose<IsiHasil>(
  (ref) => ref.watch(layananHasilProvider).muat(),
  // Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
  retry: (_, _) => null,
);

/// Stok satu jenis ikan dalam perseratus kg (D03).
///
/// Saat mengubah penjualan, isi [tanpaPenjualan] dengan id lokalnya supaya
/// jumlah lamanya tidak ikut mengurangi stok.
int stokX100(IsiHasil isi, String idJenis, {String? tanpaPenjualan}) {
  var stok = 0;
  for (final (idLokal: _, namaIkan: _, :isian) in isi.tangkapan) {
    if (isian.idJenis == idJenis) stok += isian.beratX100;
  }
  for (final (:idLokal, namaIkan: _, :isian) in isi.penjualan) {
    if (isian.idJenis == idJenis && idLokal != tanpaPenjualan) {
      stok -= isian.jumlahX100;
    }
  }
  return stok;
}
