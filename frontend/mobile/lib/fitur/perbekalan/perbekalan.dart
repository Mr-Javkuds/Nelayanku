import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/sesi_provider.dart';
import '../../data/database_provider.dart';
import '../../data/layanan_perbekalan_lokal.dart';
import '../catatan/catatan.dart';

export '../catatan/catatan.dart';

/// Kategori yang sama dengan checklist (SRS-F06).
const kategoriPerbekalan = [
  'BBM',
  'Es/Freezer',
  'Makanan',
  'Alat tangkap',
  'Keselamatan',
  'Obat',
  'Suku cadang',
  'Perawatan kapal',
  'Lainnya',
];

/// Bagian item yang bisa diisi Nelayan di formulir.
typedef IsianItem = ({
  String nama,
  String kategori,
  String satuan,
  int minimumX100,
});

/// Mengikuti skema `Perbekalan` di `contracts/openapi.yaml`.
typedef ItemPerbekalan = ({
  String idLokal,
  IsianItem isian,
  int stokX100,

  /// Pelaku dan waktu (UTC) penyesuaian stok terakhir.
  String? diubahOleh,
  DateTime? diubahPada,
});

typedef PelayaranPembelian = PelayaranCatatan;

/// Mengikuti skema `IsianPembelian` di `contracts/openapi.yaml`.
typedef IsianPembelian = ({
  String idItem,
  String? pemasok,
  int kuantitasX100,
  int hargaSatuan,
  DateTime tanggal,

  /// Kosong berarti biaya umum.
  PelayaranPembelian? pelayaran,
});

typedef Pembelian = ({String idLokal, IsianPembelian isian});

typedef IsiPerbekalan = ({
  List<ItemPerbekalan> item,
  List<Pembelian> pembelian,

  /// Pelayaran yang masih bisa diberi catatan.
  PelayaranPembelian? pelayaranAktif,
});

/// Perbekalan kapal milik Nelayan yang sedang masuk (SRS-F10).
///
/// Penolakan dilempar sebagai [GalatPerbekalan].
abstract interface class LayananPerbekalan {
  Future<IsiPerbekalan> muat();

  Future<void> tambahItem(IsianItem isian, {required int stokAwalX100});

  /// Stok tidak ikut berubah. Pakai [sesuaikanStok].
  Future<void> ubahItem(String idLokal, IsianItem isian);

  Future<void> hapusItem(String idLokal);

  Future<void> sesuaikanStok(
    String idLokal, {
    required int stokBaruX100,
    required String alasan,
  });

  /// Mencatat biaya dan menambah stok sekaligus (SYS-DATA-5).
  Future<void> catatPembelian(IsianPembelian isian);

  Future<void> ubahPembelian(String idLokal, IsianPembelian isian);

  Future<void> hapusPembelian(String idLokal);
}

/// Disimpan di database lokal akun yang sedang masuk.
final layananPerbekalanProvider = Provider<LayananPerbekalan>(
  (ref) => LayananPerbekalanLokal(
    ref.watch(databaseLokalProvider),
    ref.watch(sesiProvider)!.namaLengkap,
  ),
);

final isiPerbekalanProvider = FutureProvider.autoDispose<IsiPerbekalan>(
  (ref) => ref.watch(layananPerbekalanProvider).muat(),
  // Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
  retry: (_, _) => null,
);

/// Stok sama dengan minimum juga ditandai (SRS-F10 uji 3).
bool stokRendah(ItemPerbekalan item) => item.stokX100 <= item.isian.minimumX100;

IconData ikonPerbekalan(String kategori) => switch (kategori) {
  'BBM' => Ikon.localGasStation,
  'Es/Freezer' => Ikon.acUnit,
  'Makanan' => Ikon.riceBowl,
  'Suku cadang' || 'Perawatan kapal' => Ikon.build,
  _ => Ikon.inventory2,
};

/// Contoh: `1.200 liter`.
String tulisJumlah(int nilaiX100, String satuan) =>
    '${formatAngka(nilaiX100, desimal: 2)} $satuan';

/// Total rupiah, dibulatkan ke rupiah terdekat. `null` bila terlalu besar
/// untuk dihitung.
int? totalPembelian({required int kuantitasX100, required int hargaSatuan}) {
  const maksimal = 0x7fffffffffffffff;
  if (kuantitasX100 > 0 && hargaSatuan > (maksimal - 50) ~/ kuantitasX100) {
    return null;
  }
  return (kuantitasX100 * hargaSatuan + 50) ~/ 100;
}

/// Stok setelah pembelian [lama] diganti [baru] (SYS-DATA-5).
///
/// Tanpa [lama] berarti pembelian baru, tanpa [baru] berarti dihapus. Ditolak
/// bila ada stok yang menjadi negatif.
List<ItemPerbekalan> terapkanPembelian(
  List<ItemPerbekalan> semua, {
  IsianPembelian? lama,
  IsianPembelian? baru,
}) {
  return [
    for (final item in semua)
      _tambahStok(
        item,
        _jumlahBeli(baru, item.idLokal) - _jumlahBeli(lama, item.idLokal),
      ),
  ];
}

int _jumlahBeli(IsianPembelian? isian, String idItem) =>
    isian != null && isian.idItem == idItem ? isian.kuantitasX100 : 0;

ItemPerbekalan _tambahStok(ItemPerbekalan item, int selisihX100) {
  if (selisihX100 == 0) return item;
  final stokX100 = item.stokX100 + selisihX100;
  if (stokX100 < 0) {
    final sisa = tulisJumlah(item.stokX100, item.isian.satuan);
    throw GalatPerbekalan(
      'Stok ${item.isian.nama} tinggal $sisa. Sesuaikan stok lebih dulu.',
    );
  }
  return (
    idLokal: item.idLokal,
    isian: item.isian,
    stokX100: stokX100,
    diubahOleh: item.diubahOleh,
    diubahPada: item.diubahPada,
  );
}

typedef GalatPerbekalan = GalatCatatan;
