import 'package:drift/drift.dart';

import 'tabel_antrean_sinkron.dart';

/// Tabel lokal persinggahan mengikuti skema `Persinggahan` di `contracts/openapi.yaml`.
@DataClassName('DataPersinggahan')
class Persinggahan extends Table {
  TextColumn get idPersinggahan => text().nullable()();
  TextColumn get idLokal => text()();
  TextColumn get idLokalPelayaran => text()();
  TextColumn get lokasi => text()();
  TextColumn get tglTiba => text()();
  TextColumn get tglBerangkat => text().nullable()();
  TextColumn get catatan => text().nullable()();
  TextColumn get dihapusPada =>
      text().nullable().map(const KonverterWaktuUtc())();

  @override
  Set<Column> get primaryKey => {idLokal};
}

/// Tabel lokal jenis ikan mengikuti skema `JenisIkan` di `contracts/openapi.yaml`.
@DataClassName('DataJenisIkan')
class JenisIkan extends Table {
  TextColumn get idJenis => text().nullable()();
  TextColumn get idLokal => text()();
  TextColumn get namaIkan => text()();
  TextColumn get keterangan => text().nullable()();
  TextColumn get dihapusPada =>
      text().nullable().map(const KonverterWaktuUtc())();

  @override
  Set<Column> get primaryKey => {idLokal};
}

/// Tabel lokal tangkapan mengikuti skema `Tangkapan` di `contracts/openapi.yaml`.
@DataClassName('DataTangkapan')
class Tangkapan extends Table {
  TextColumn get idTangkapan => text().nullable()();
  TextColumn get idLokal => text()();
  TextColumn get idLokalPelayaran => text()();
  TextColumn get idLokalJenis => text()();
  TextColumn get tanggal => text()();
  TextColumn get lokasiPerairan => text().nullable()();
  IntColumn get beratX100 => integer()();
  TextColumn get namaIkan => text()();
  TextColumn get dihapusPada =>
      text().nullable().map(const KonverterWaktuUtc())();

  @override
  Set<Column> get primaryKey => {idLokal};
}

/// Tabel lokal penjualan mengikuti skema `Penjualan` di `contracts/openapi.yaml`.
@DataClassName('DataPenjualan')
class Penjualan extends Table {
  TextColumn get idPenjualan => text().nullable()();
  TextColumn get idLokal => text()();
  TextColumn get idLokalPelayaran => text()();
  TextColumn get idLokalJenis => text()();
  TextColumn get idLokalPersinggahan => text().nullable()();
  TextColumn get tanggal => text()();
  TextColumn get lokasi => text()();
  IntColumn get jumlahX100 => integer()();
  IntColumn get hargaPerKg => integer()();
  TextColumn get pembeli => text().nullable()();
  TextColumn get namaIkan => text()();
  IntColumn get totalHarga => integer().nullable()();
  TextColumn get dihapusPada =>
      text().nullable().map(const KonverterWaktuUtc())();

  @override
  Set<Column> get primaryKey => {idLokal};
}
