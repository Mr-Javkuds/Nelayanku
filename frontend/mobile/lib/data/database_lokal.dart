import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'tabel_antrean_sinkron.dart';

part 'database_lokal.g.dart';

/// Batas maksimal operasi per permintaan `POST /sync` (API-7).
const int batasOperasiSync = 100;

/// Hasil pemrosesan satu operasi dari jawaban `POST /sync` (API-7).
class HasilSinkronOperasi {
  const HasilSinkronOperasi.diterima(this.idOperasi)
    : diterima = true,
      kodePenolakan = null,
      pesanPenolakan = null;

  const HasilSinkronOperasi.ditolak(
    this.idOperasi, {
    this.kodePenolakan,
    this.pesanPenolakan,
  }) : diterima = false;

  final String idOperasi;
  final bool diterima;
  final String? kodePenolakan;
  final String? pesanPenolakan;
}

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

  /// Mengambil paling banyak 100 operasi `menunggu` urut `nomor_urut` naik,
  /// menahan operasi yang didahului operasi `ditolak` dengan `id_lokal` sama.
  Future<List<ItemAntreanSinkron>> ambilAntreanSiapKirim() {
    final ditolak = alias(antreanSinkron, 'ditolak');
    return (select(antreanSinkron)
          ..where(
            (t) =>
                t.status.equalsValue(StatusSinkron.menunggu) &
                notExistsQuery(
                  selectOnly(ditolak)
                    ..addColumns([ditolak.nomorUrut])
                    ..where(
                      ditolak.status.equalsValue(StatusSinkron.ditolak) &
                          ditolak.idLokal.equalsExp(t.idLokal) &
                          ditolak.nomorUrut.isSmallerThan(t.nomorUrut),
                    ),
                ),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.nomorUrut)])
          ..limit(batasOperasiSync))
        .get();
  }

  /// Menerapkan hasil jawaban `POST /sync` per `id_operasi` dalam satu
  /// transaksi. Hanya mengubah baris `menunggu`; operasi tanpa jawaban tetap
  /// `menunggu`.
  Future<void> terapkanHasilSync(List<HasilSinkronOperasi> hasil) {
    return transaction(() async {
      for (final item in hasil) {
        await (update(antreanSinkron)..where(
              (t) =>
                  t.idOperasi.equals(item.idOperasi) &
                  t.status.equalsValue(StatusSinkron.menunggu),
            ))
            .write(
              AntreanSinkronCompanion(
                status: Value(
                  item.diterima
                      ? StatusSinkron.diterima
                      : StatusSinkron.ditolak,
                ),
                kodePenolakan: Value(item.diterima ? null : item.kodePenolakan),
                pesanPenolakan: Value(
                  item.diterima ? null : item.pesanPenolakan,
                ),
              ),
            );
      }
    });
  }

  /// Memperbaiki operasi `ditolak` dalam satu transaksi: menghapus baris lama
  /// dan memasukkan operasi baru ber-`id_operasi` baru dengan `id_lokal` sama.
  Future<int> perbaikiOperasiDitolak({
    required String idOperasiLama,
    required String idOperasiBaru,
    required DateTime waktuPerubahan,
    String? data,
  }) {
    if (idOperasiBaru == idOperasiLama) {
      throw ArgumentError('id_operasi baru harus berbeda dari id_operasi lama');
    }

    return transaction(() async {
      final lama = await (select(
        antreanSinkron,
      )..where((t) => t.idOperasi.equals(idOperasiLama))).getSingleOrNull();
      if (lama == null || lama.status != StatusSinkron.ditolak) {
        throw StateError('Operasi $idOperasiLama tidak berstatus ditolak');
      }

      await (delete(
        antreanSinkron,
      )..where((t) => t.idOperasi.equals(idOperasiLama))).go();

      return into(antreanSinkron).insert(
        AntreanSinkronCompanion.insert(
          nomorUrut: Value(lama.nomorUrut),
          idOperasi: idOperasiBaru,
          entitas: lama.entitas,
          operasi: lama.operasi,
          idLokal: lama.idLokal,
          waktuPerubahan: waktuPerubahan.toUtc(),
          data: Value(data ?? lama.data),
        ),
      );
    });
  }

  /// Mengembalikan daftar operasi berstatus `ditolak` urut `nomor_urut` naik.
  Future<List<ItemAntreanSinkron>> ambilAntreanDitolak() {
    return (select(antreanSinkron)
          ..where((t) => t.status.equalsValue(StatusSinkron.ditolak))
          ..orderBy([(t) => OrderingTerm.asc(t.nomorUrut)]))
        .get();
  }
}
