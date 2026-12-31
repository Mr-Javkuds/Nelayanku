import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../data/database_provider.dart';
import '../../data/layanan_biaya_lokal.dart';
import '../perbekalan/perbekalan.dart';

export '../catatan/catatan.dart';

/// Kategori biaya operasional (SRS-F11).
enum KategoriBiaya {
  bahanBakar('Bahan bakar', Ikon.localGasStation),
  perbekalan('Perbekalan', Ikon.inventory2),
  pelabuhan('Pelabuhan', Ikon.anchor),
  lainLain('Lain-lain', Ikon.receiptLong);

  const KategoriBiaya(this.nilai, this.ikon);

  /// Sama dengan nilai di kontrak API.
  final String nilai;
  final IconData ikon;
}

/// Mengikuti skema `IsianBiaya` di `contracts/openapi.yaml`.
typedef IsianBiaya = ({
  KategoriBiaya kategori,
  DateTime tanggal,

  /// Rupiah, lebih dari 0.
  int jumlah,
  String? keterangan,

  /// Kosong berarti biaya umum.
  PelayaranCatatan? pelayaran,
});

typedef CatatanBiaya = ({
  String idLokal,
  IsianBiaya isian,

  /// Berasal dari pembelian perbekalan, jadi diubah lewat formulir pembelian
  /// supaya stoknya ikut disesuaikan (SYS-DATA-5).
  bool pembelian,
});

typedef IsiBiaya = ({
  List<CatatanBiaya> catatan,

  /// Pelayaran yang masih bisa diberi catatan.
  PelayaranCatatan? pelayaranAktif,
});

/// Biaya operasional kapal milik Nelayan yang sedang masuk (SRS-F11).
///
/// Penolakan dilempar sebagai [GalatCatatan].
abstract interface class LayananBiaya {
  /// Tanpa pembelian perbekalan, karena itu dibaca dari [LayananPerbekalan].
  Future<IsiBiaya> muat();

  Future<void> catat(IsianBiaya isian);

  Future<void> ubah(String idLokal, IsianBiaya isian);

  Future<void> hapus(String idLokal);
}

/// Disimpan di database lokal akun yang sedang masuk.
final layananBiayaProvider = Provider<LayananBiaya>(
  (ref) => LayananBiayaLokal(ref.watch(databaseLokalProvider)),
);

/// Semua biaya, termasuk pembelian perbekalan. Dimuat ulang sendiri setiap kali
/// pembeliannya berubah.
final isiBiayaProvider = FutureProvider.autoDispose<IsiBiaya>(
  (ref) async {
    final layanan = ref.watch(layananBiayaProvider);
    final perbekalan = await ref.watch(isiPerbekalanProvider.future);
    final isi = await layanan.muat();
    return (
      catatan: [...isi.catatan, ...biayaPembelian(perbekalan)],
      pelayaranAktif: isi.pelayaranAktif,
    );
  },
  // Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
  retry: (_, _) => null,
);

/// Pembelian perbekalan sebagai biaya kategori Perbekalan (SRS-F10).
List<CatatanBiaya> biayaPembelian(IsiPerbekalan perbekalan) {
  final item = {for (final satu in perbekalan.item) satu.idLokal: satu.isian};

  String keterangan(IsianPembelian isian) {
    final barang = item[isian.idItem];
    if (barang == null) return 'Pembelian perbekalan';
    return 'Beli ${barang.nama} '
        '${tulisJumlah(isian.kuantitasX100, barang.satuan)}';
  }

  return [
    for (final (:idLokal, :isian) in perbekalan.pembelian)
      (
        idLokal: idLokal,
        isian: (
          kategori: KategoriBiaya.perbekalan,
          tanggal: isian.tanggal,
          // Yang terlalu besar untuk dihitung sudah ditolak saat dicatat.
          jumlah: totalPembelian(
            kuantitasX100: isian.kuantitasX100,
            hargaSatuan: isian.hargaSatuan,
          )!,
          keterangan: keterangan(isian),
          pelayaran: isian.pelayaran,
        ),
        pembelian: true,
      ),
  ];
}

typedef KelompokBiaya = ({
  List<CatatanBiaya> pelayaranIni,
  List<CatatanBiaya> umum,

  /// Tertaut ke pelayaran selain yang sedang aktif.
  List<CatatanBiaya> pelayaranLain,
});

/// Mengelompokkan biaya menurut pelayarannya, masing-masing dari yang terbaru.
///
/// Biaya umum tidak pernah masuk ke pelayaran mana pun (D06).
KelompokBiaya kelompokkanBiaya(IsiBiaya isi) {
  final KelompokBiaya kelompok = (
    pelayaranIni: [],
    umum: [],
    pelayaranLain: [],
  );
  final terbaruDulu = [...isi.catatan]
    ..sort((a, b) => b.isian.tanggal.compareTo(a.isian.tanggal));
  for (final satu in terbaruDulu) {
    final pelayaran = satu.isian.pelayaran;
    if (pelayaran == null) {
      kelompok.umum.add(satu);
    } else if (pelayaran.idLokal == isi.pelayaranAktif?.idLokal) {
      kelompok.pelayaranIni.add(satu);
    } else {
      kelompok.pelayaranLain.add(satu);
    }
  }
  return kelompok;
}

int totalBiaya(List<CatatanBiaya> catatan) =>
    catatan.fold(0, (total, satu) => total + satu.isian.jumlah);
