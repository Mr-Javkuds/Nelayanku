import 'package:drift/drift.dart';

/// Nama entitas yang dapat dikirim lewat `POST /sync` sesuai `contracts/openapi.yaml`.
enum EntitasSinkron {
  pelayaran('pelayaran'),
  estimasi('estimasi'),
  checklist('checklist'),
  persinggahan('persinggahan'),
  jenisIkan('jenis_ikan'),
  tangkapan('tangkapan'),
  penjualan('penjualan'),
  perbekalan('perbekalan'),
  pembelian('pembelian'),
  biaya('biaya'),
  perawatan('perawatan');

  const EntitasSinkron(this.nilai);

  final String nilai;

  static EntitasSinkron dariNilai(String nilai) {
    return values.firstWhere(
      (item) => item.nilai == nilai,
      orElse: () => throw ArgumentError.value(
        nilai,
        'nilai',
        'Entitas sinkron tidak dikenal',
      ),
    );
  }
}

/// Jenis operasi pada `POST /sync` sesuai `contracts/openapi.yaml`.
enum OperasiSinkron {
  buat('buat'),
  ubah('ubah'),
  hapus('hapus'),
  ubahStatus('ubah_status');

  const OperasiSinkron(this.nilai);

  final String nilai;

  static OperasiSinkron dariNilai(String nilai) {
    return values.firstWhere(
      (item) => item.nilai == nilai,
      orElse: () => throw ArgumentError.value(
        nilai,
        'nilai',
        'Operasi sinkron tidak dikenal',
      ),
    );
  }
}

/// Status satu operasi di antrean sinkronisasi lokal.
///
/// - [menunggu]: belum dikonfirmasi server dan siap dikirim (SRS-F16).
/// - [diterima]: sudah dikonfirmasi server pada jawaban `POST /sync`.
/// - [ditolak]: ditolak server karena aturan bisnis, menunggu perbaikan pengguna.
enum StatusSinkron {
  menunggu('menunggu'),
  diterima('diterima'),
  ditolak('ditolak');

  const StatusSinkron(this.nilai);

  final String nilai;

  static StatusSinkron dariNilai(String nilai) {
    return values.firstWhere(
      (item) => item.nilai == nilai,
      orElse: () => throw ArgumentError.value(
        nilai,
        'nilai',
        'Status sinkron tidak dikenal',
      ),
    );
  }
}

/// Menyimpan [DateTime] sebagai teks ISO 8601 UTC agar nilai dan status UTC
/// tetap utuh saat dibaca kembali dari SQLite tanpa dipengaruhi zona waktu lokal.
class KonverterWaktuUtc extends TypeConverter<DateTime, String> {
  const KonverterWaktuUtc();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb).toUtc();

  @override
  String toSql(DateTime value) => value.toUtc().toIso8601String();
}

class KonverterEntitasSinkron extends TypeConverter<EntitasSinkron, String> {
  const KonverterEntitasSinkron();

  @override
  EntitasSinkron fromSql(String fromDb) => EntitasSinkron.dariNilai(fromDb);

  @override
  String toSql(EntitasSinkron value) => value.nilai;
}

class KonverterOperasiSinkron extends TypeConverter<OperasiSinkron, String> {
  const KonverterOperasiSinkron();

  @override
  OperasiSinkron fromSql(String fromDb) => OperasiSinkron.dariNilai(fromDb);

  @override
  String toSql(OperasiSinkron value) => value.nilai;
}

class KonverterStatusSinkron extends TypeConverter<StatusSinkron, String> {
  const KonverterStatusSinkron();

  @override
  StatusSinkron fromSql(String fromDb) => StatusSinkron.dariNilai(fromDb);

  @override
  String toSql(StatusSinkron value) => value.nilai;
}

/// Tabel antrean operasi `POST /sync` yang disimpan lokal sebelum tersinkron.
@DataClassName('ItemAntreanSinkron')
class AntreanSinkron extends Table {
  /// Nomor urut otomatis untuk menjaga urutan kirim FIFO sesuai waktu dibuat.
  IntColumn get nomorUrut => integer().autoIncrement()();

  /// UUID unik per operasi yang dikirim ke `POST /sync`.
  TextColumn get idOperasi => text().unique()();

  /// Nama entitas persis seperti `contracts/openapi.yaml`.
  TextColumn get entitas => text().map(const KonverterEntitasSinkron())();

  /// Jenis operasi persis seperti `contracts/openapi.yaml`.
  TextColumn get operasi => text().map(const KonverterOperasiSinkron())();

  /// UUID lokal entitas yang diubah.
  TextColumn get idLokal => text()();

  /// Isi operasi dalam format JSON teks. Boleh kosong untuk operasi `hapus`.
  TextColumn get data => text().nullable()();

  /// Waktu perubahan dalam UTC (ISO 8601).
  TextColumn get waktuPerubahan => text().map(const KonverterWaktuUtc())();

  /// Status sinkronisasi operasi.
  TextColumn get status => text()
      .withDefault(Constant(StatusSinkron.menunggu.nilai))
      .map(const KonverterStatusSinkron())();

  /// Kode penolakan dari server bila status [StatusSinkron.ditolak].
  TextColumn get kodePenolakan => text().nullable()();

  /// Pesan penolakan dari server untuk layar Perlu diperbaiki.
  TextColumn get pesanPenolakan => text().nullable()();
}
