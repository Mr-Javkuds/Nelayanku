import 'package:domain/domain.dart'
    show Keuangan, PenjualanDihitung, hitungKeuangan;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/sesi_provider.dart';
import '../../data/database_provider.dart';
import '../../data/layanan_laba_rugi_lokal.dart';
import '../biaya/biaya.dart';
import '../pantauan/pantauan.dart' show StatusPelayaran;
import '../perawatan/perawatan.dart';

export 'package:domain/domain.dart' show Keuangan, PenjualanDihitung;

export '../catatan/catatan.dart';
export '../pantauan/pantauan.dart' show StatusPelayaran;

/// Bagian pelayaran yang dibutuhkan untuk menghitung laba/rugi.
typedef PenjualanPelayaran = ({
  /// Kosong bila pelayarannya dibuka tanpa sinyal dan belum tersinkron.
  String? kode,
  StatusPelayaran status,
  List<PenjualanDihitung> penjualan,
});

typedef LabaRugi = ({String? kode, StatusPelayaran status, Keuangan keuangan});

/// Penjualan di pelayaran milik Nelayan yang sedang masuk.
///
/// Biaya dan perawatan tidak di sini karena sudah ada di layanannya sendiri.
/// Penolakan dilempar sebagai [GalatCatatan].
abstract interface class LayananLabaRugi {
  Future<PenjualanPelayaran> muat(String idPelayaran);
}

/// Dibaca dari database lokal akun yang sedang masuk.
final layananLabaRugiProvider = Provider<LayananLabaRugi>(
  (ref) => LayananLabaRugiLokal(
    ref.watch(databaseLokalProvider),
    ref.watch(sesiProvider.select((s) => s?.idKapal)) ?? '',
  ),
);

/// Laba/rugi satu pelayaran menurut id lokalnya. Dihitung ulang sendiri setiap
/// kali biaya, pembelian, atau perawatannya berubah.
final labaRugiProvider = FutureProvider.autoDispose.family<LabaRugi, String>(
  (ref, idPelayaran) async {
    final layanan = ref.watch(layananLabaRugiProvider);
    final menungguBiaya = ref.watch(isiBiayaProvider.future);
    final menungguPerawatan = ref.watch(isiPerawatanProvider.future);

    final biaya = await menungguBiaya;
    final perawatan = await menungguPerawatan;
    final (:kode, :status, :penjualan) = await layanan.muat(idPelayaran);
    return (
      kode: kode,
      status: status,
      keuangan: hitungKeuangan(
        idPelayaran: idPelayaran,
        ditutup: !status.aktif,
        penjualan: penjualan,
        biaya: [
          for (final (:isian, idLokal: _, pembelian: _) in biaya.catatan)
            (idPelayaran: isian.pelayaran?.idLokal, jumlah: isian.jumlah),
        ],
        perawatan: [
          for (final (:isian, idLokal: _) in perawatan.catatan)
            (idPelayaran: isian.pelayaran?.idLokal, jumlah: isian.biaya),
        ],
      ),
    );
  },
  // Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
  retry: (_, _) => null,
);
