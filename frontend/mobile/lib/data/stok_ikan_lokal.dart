import 'package:drift/drift.dart';

import '../fitur/pantauan/pantauan.dart' show StokIkan;
import 'database_lokal.dart';

/// Stok sisa per jenis ikan (D03): tangkapan dikurangi penjualan, tanpa baris
/// yang dihapus. Pelayaran milik kapal lain menghasilkan daftar kosong.
Future<List<StokIkan>> bacaStokIkan(
  DatabaseLokal db,
  String idKapal,
  String idPelayaran,
) async {
  final pelayaran =
      await (db.select(db.pelayaran)..where(
            (t) => t.idLokal.equals(idPelayaran) & t.idKapal.equals(idKapal),
          ))
          .getSingleOrNull();
  if (pelayaran == null) return [];

  final tangkapan =
      await (db.select(db.tangkapan)..where(
            (t) =>
                t.idLokalPelayaran.equals(idPelayaran) & t.dihapusPada.isNull(),
          ))
          .get();
  final penjualan =
      await (db.select(db.penjualan)..where(
            (t) =>
                t.idLokalPelayaran.equals(idPelayaran) & t.dihapusPada.isNull(),
          ))
          .get();

  // Kuncinya id jenis ikan, isinya nama dan stok.
  final stok = <String, StokIkan>{};
  void tambah(String idJenis, String namaIkan, int beratX100) {
    final lama = stok[idJenis]?.stokX100 ?? 0;
    stok[idJenis] = (namaIkan: namaIkan, stokX100: lama + beratX100);
  }

  for (final satu in tangkapan) {
    tambah(satu.idLokalJenis, satu.namaIkan, satu.beratX100);
  }
  for (final satu in penjualan) {
    tambah(satu.idLokalJenis, satu.namaIkan, -satu.jumlahX100);
  }

  return stok.values.toList()..sort((a, b) => a.namaIkan.compareTo(b.namaIkan));
}
