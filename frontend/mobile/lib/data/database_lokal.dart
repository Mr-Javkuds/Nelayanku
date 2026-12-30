import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'tabel_antrean_sinkron.dart';

part 'database_lokal.g.dart';

/// Basis data SQLite lokal aplikasi mobile (Drift).
@DriftDatabase(tables: [AntreanSinkron])
class DatabaseLokal extends _$DatabaseLokal {
  DatabaseLokal([QueryExecutor? executor]) : super(executor ?? _bukaKoneksi());

  /// Membuka database di memori untuk kebutuhan pengujian otomatis.
  DatabaseLokal.memori() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _bukaKoneksi() {
    return driftDatabase(
      name: 'nelayanku',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }

  /// Menambahkan satu operasi ke antrean sinkronisasi dengan status `menunggu`.
  Future<int> tambahAntreanSinkron({
    required String idOperasi,
    required EntitasSinkron entitas,
    required OperasiSinkron operasi,
    required String idLokal,
    required DateTime waktuPerubahan,
    String? data,
  }) {
    return into(antreanSinkron).insert(
      AntreanSinkronCompanion.insert(
        idOperasi: idOperasi,
        entitas: entitas,
        operasi: operasi,
        idLokal: idLokal,
        waktuPerubahan: waktuPerubahan.toUtc(),
        data: Value(data),
      ),
    );
  }

  /// Membaca operasi yang masih `menunggu` sesuai urutan dibuat (FIFO).
  Future<List<ItemAntreanSinkron>> ambilAntreanMenunggu() {
    return (select(antreanSinkron)
          ..where((t) => t.status.equalsValue(StatusSinkron.menunggu))
          ..orderBy([(t) => OrderingTerm.asc(t.nomorUrut)]))
        .get();
  }

  /// Mengubah status satu operasi berdasarkan `id_operasi`, termasuk menyimpan
  /// kode dan pesan penolakan bila ditolak server.
  Future<int> ubahStatusAntrean({
    required String idOperasi,
    required StatusSinkron status,
    String? kodePenolakan,
    String? pesanPenolakan,
  }) {
    return (update(
      antreanSinkron,
    )..where((t) => t.idOperasi.equals(idOperasi))).write(
      AntreanSinkronCompanion(
        status: Value(status),
        kodePenolakan: Value(kodePenolakan),
        pesanPenolakan: Value(pesanPenolakan),
      ),
    );
  }
}
