import 'package:drift/drift.dart';

import 'tabel_antrean_sinkron.dart';

/// Tabel lokal perbekalan mengikuti skema `Perbekalan` di `contracts/openapi.yaml`.
@DataClassName('DataPerbekalan')
class Perbekalan extends Table {
  TextColumn get idPerbekalan => text().nullable()();
  TextColumn get idLokal => text()();
  TextColumn get namaItem => text()();
  TextColumn get kategori => text()();
  TextColumn get satuan => text()();
  IntColumn get stokMinimumX100 => integer()();
  IntColumn get stokX100 => integer()();
  TextColumn get catatanPenyesuaian => text().nullable()();
  TextColumn get diubahOleh => text().nullable()();
  TextColumn get diubahPada =>
      text().nullable().map(const KonverterWaktuUtc())();
  TextColumn get dihapusPada =>
      text().nullable().map(const KonverterWaktuUtc())();

  @override
  Set<Column> get primaryKey => {idLokal};
}

/// Tabel lokal biaya mengikuti skema `Biaya` di `contracts/openapi.yaml`.
@DataClassName('DataBiaya')
class Biaya extends Table {
  TextColumn get idBiaya => text().nullable()();
  TextColumn get idLokal => text()();
  TextColumn get idLokalPelayaran => text().nullable()();
  TextColumn get kategori => text()();
  TextColumn get tanggal => text()();
  IntColumn get jumlah => integer()();
  TextColumn get keterangan => text().nullable()();
  TextColumn get idLokalPerbekalan => text().nullable()();
  IntColumn get kuantitasX100 => integer().nullable()();
  IntColumn get hargaSatuan => integer().nullable()();
  TextColumn get pemasok => text().nullable()();
  TextColumn get dihapusPada =>
      text().nullable().map(const KonverterWaktuUtc())();

  @override
  Set<Column> get primaryKey => {idLokal};

  @override
  List<String> get customConstraints => [
    "CHECK (kategori IN ('Bahan bakar', 'Perbekalan', 'Pelabuhan', 'Lain-lain'))",
  ];
}

/// Tabel lokal perawatan mengikuti skema `Perawatan` di `contracts/openapi.yaml`.
@DataClassName('DataPerawatan')
class Perawatan extends Table {
  TextColumn get idPerawatan => text().nullable()();
  TextColumn get idLokal => text()();
  TextColumn get idLokalPelayaran => text().nullable()();
  TextColumn get jenis => text()();
  TextColumn get tanggal => text()();
  TextColumn get deskripsi => text()();
  IntColumn get biaya => integer()();
  TextColumn get status => text()();
  TextColumn get jadwalBerikutnya => text().nullable()();
  TextColumn get dihapusPada =>
      text().nullable().map(const KonverterWaktuUtc())();

  @override
  Set<Column> get primaryKey => {idLokal};

  @override
  List<String> get customConstraints => [
    "CHECK (jenis IN ('Rutin', 'Perbaikan'))",
    "CHECK (status IN ('Terjadwal', 'Selesai'))",
  ];
}
