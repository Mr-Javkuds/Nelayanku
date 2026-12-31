import 'package:drift/drift.dart';

import 'tabel_antrean_sinkron.dart';

/// Nilai `JenisRiwayat` sesuai `contracts/openapi.yaml`.
abstract final class JenisRiwayat {
  static const status = 'STATUS';
  static const estimasi = 'ESTIMASI';
}

/// Tabel lokal kapal mengikuti skema `Kapal` di `contracts/openapi.yaml`.
@DataClassName('DataKapal')
class Kapal extends Table {
  TextColumn get idKapal => text()();
  TextColumn get namaKapal => text()();
  TextColumn get nomorRegistrasi => text().nullable()();
  TextColumn get pangkalan => text()();
  TextColumn get catatan => text().nullable()();
  TextColumn get namaPengelola => text()();
  TextColumn get namaNakhoda => text().nullable()();
  TextColumn get statusPelayaran => text().nullable()();
  BoolColumn get terlambat => boolean().withDefault(const Constant(false))();
  TextColumn get sinkronTerakhir =>
      text().nullable().map(const KonverterWaktuUtc())();

  @override
  Set<Column> get primaryKey => {idKapal};

  @override
  List<String> get customConstraints => [
    "CHECK (status_pelayaran IS NULL OR status_pelayaran IN ('Persiapan', 'Berlayar'))",
  ];
}

/// Tabel lokal pelayaran mengikuti skema `Pelayaran` di `contracts/openapi.yaml`.
@DataClassName('DataPelayaran')
class Pelayaran extends Table {
  TextColumn get idPelayaran => text().nullable()();
  TextColumn get idLokal => text()();
  TextColumn get idKapal => text()();
  TextColumn get kode => text().nullable()();
  TextColumn get status => text()();
  BoolColumn get denganPengecualian =>
      boolean().withDefault(const Constant(false))();
  TextColumn get tglRencanaBerangkat => text()();
  TextColumn get waktuBerangkat =>
      text().nullable().map(const KonverterWaktuUtc())();
  TextColumn get estimasiPulang => text().map(const KonverterWaktuUtc())();
  TextColumn get waktuPulangAktual =>
      text().nullable().map(const KonverterWaktuUtc())();
  TextColumn get alasanBatal => text().nullable()();
  TextColumn get catatan => text().nullable()();
  BoolColumn get terlambat => boolean().withDefault(const Constant(false))();
  IntColumn get versi => integer().nullable()();

  @override
  Set<Column> get primaryKey => {idLokal};

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('Persiapan', 'Berlayar', 'Selesai', 'Dibatalkan'))",
  ];
}

/// Tabel lokal riwayat mengikuti skema `Riwayat` di `contracts/openapi.yaml`.
@DataClassName('DataRiwayat')
class Riwayat extends Table {
  TextColumn get idRiwayat => text().nullable()();
  TextColumn get idLokal => text()();
  TextColumn get idLokalPelayaran => text()();
  TextColumn get jenis => text()();
  TextColumn get nilaiLama => text().nullable()();
  TextColumn get nilaiBaru => text()();
  TextColumn get alasan => text().nullable()();
  TextColumn get waktuPerubahan => text().map(const KonverterWaktuUtc())();
  TextColumn get namaPelaku => text()();
  TextColumn get peranPelaku => text()();
  TextColumn get sumber => text()();

  @override
  Set<Column> get primaryKey => {idLokal};

  @override
  List<String> get customConstraints => [
    "CHECK (jenis IN ('STATUS', 'ESTIMASI'))",
    "CHECK (peran_pelaku IN ('NELAYAN', 'PENGELOLA', 'ADMIN'))",
    "CHECK (sumber IN ('online', 'offline'))",
  ];
}

/// Nilai `StatusChecklist` sesuai `contracts/openapi.yaml`.
abstract final class NilaiStatusChecklist {
  static const siap = 'Siap';
  static const belumSiap = 'Belum siap';
  static const dikecualikan = 'Dikecualikan';
}

/// Tabel lokal checklist mengikuti skema `IsianChecklist` di
/// `contracts/openapi.yaml`.
@DataClassName('DataChecklist')
class Checklist extends Table {
  TextColumn get idLokal => text()();
  TextColumn get idLokalPelayaran => text()();
  TextColumn get namaItem => text()();
  TextColumn get kategori => text()();
  TextColumn get status => text()();
  TextColumn get alasanPengecualian => text().nullable()();
  TextColumn get dihapusPada =>
      text().nullable().map(const KonverterWaktuUtc())();

  @override
  Set<Column> get primaryKey => {idLokal};

  @override
  List<String> get customConstraints => [
    "CHECK (kategori IN ('BBM', 'Es/Freezer', 'Makanan', 'Alat tangkap', "
        "'Keselamatan', 'Obat', 'Suku cadang', 'Perawatan kapal', 'Lainnya'))",
    "CHECK (status IN ('Siap', 'Belum siap', 'Dikecualikan'))",
  ];
}
