import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'tabel_antrean_sinkron.dart';
import 'tabel_hasil.dart';
import 'tabel_operasional.dart';
import 'tabel_pelayaran.dart';

part 'database_lokal.g.dart';

/// Batas maksimal operasi per permintaan `POST /sync` (API-7).
const int batasOperasiSync = 100;

final _polaIdPengguna = RegExp(r'^[a-zA-Z0-9-]+$');

/// Menyusun nama berkas SQLite khusus untuk satu akun pengguna (SRS-F16).
String namaBerkasDatabase(String idPengguna) {
  if (!_polaIdPengguna.hasMatch(idPengguna)) {
    throw ArgumentError('ID pengguna tidak valid untuk nama berkas database.');
  }
  return 'nelayanku_$idPengguna';
}

/// Membuka koneksi SQLite khusus untuk satu akun pengguna (SRS-F16).
QueryExecutor bukaKoneksiDatabase(String idPengguna) => driftDatabase(
  name: namaBerkasDatabase(idPengguna),
  native: const DriftNativeOptions(
    databaseDirectory: getApplicationSupportDirectory,
  ),
);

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
@DriftDatabase(
  tables: [
    AntreanSinkron,
    Kapal,
    Pelayaran,
    Riwayat,
    Persinggahan,
    JenisIkan,
    Tangkapan,
    Penjualan,
    Perbekalan,
    Biaya,
    Perawatan,
  ],
)
class DatabaseLokal extends _$DatabaseLokal {
  DatabaseLokal(super.executor);

  /// Membuka database di memori untuk kebutuhan pengujian otomatis.
  DatabaseLokal.memori() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE UNIQUE INDEX idx_pelayaran_aktif_per_kapal '
        'ON pelayaran (id_kapal) '
        "WHERE status IN ('Persiapan', 'Berlayar')",
      );
    },
  );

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

  /// Memantau jumlah data `menunggu`. Beberapa operasi dengan `id_lokal` sama
  /// dihitung satu. Nilai baru dikirim setiap kali antrean berubah (SRS-F16).
  Stream<int> pantauJumlahMenunggu() {
    final jumlah = antreanSinkron.idLokal.count(distinct: true);
    return (selectOnly(antreanSinkron)
          ..addColumns([jumlah])
          ..where(antreanSinkron.status.equalsValue(StatusSinkron.menunggu)))
        .map((baris) => baris.read(jumlah)!)
        .watchSingle();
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

  /// Dipanggil sebelum mengantre "hapus". Operasi yang ditolak menahan operasi
  /// sesudahnya, padahal datanya akan dihapus dan tidak perlu diperbaiki lagi.
  /// Bila ada yang ditolak, semua operasi data itu yang belum diterima dibuang.
  /// Mengembalikan `false` bila "buat"-nya ditolak: server belum pernah punya
  /// datanya, jadi "hapus" tidak perlu dikirim.
  Future<bool> bersihkanAntreanSebelumHapus(String idLokal) =>
      transaction(() async {
        final ditolak =
            await (select(antreanSinkron)..where(
                  (t) =>
                      t.idLokal.equals(idLokal) &
                      t.status.equalsValue(StatusSinkron.ditolak),
                ))
                .get();
        if (ditolak.isEmpty) return true;

        await (delete(antreanSinkron)..where(
              (t) =>
                  t.idLokal.equals(idLokal) &
                  t.status.equalsValue(StatusSinkron.diterima).not(),
            ))
            .go();
        return !ditolak.any((o) => o.operasi == OperasiSinkron.buat);
      });

  /// Mengembalikan daftar operasi berstatus `ditolak` urut `nomor_urut` naik.
  Future<List<ItemAntreanSinkron>> ambilAntreanDitolak() {
    return (select(antreanSinkron)
          ..where((t) => t.status.equalsValue(StatusSinkron.ditolak))
          ..orderBy([(t) => OrderingTerm.asc(t.nomorUrut)]))
        .get();
  }

  Future<DataPelayaran> _ambilPelayaran(String idLokalPelayaran) async {
    final data = await (select(
      pelayaran,
    )..where((t) => t.idLokal.equals(idLokalPelayaran))).getSingleOrNull();
    if (data == null) {
      throw StateError('Pelayaran $idLokalPelayaran tidak ditemukan');
    }
    return data;
  }

  /// Membuka pelayaran berstatus `Persiapan` dan menulis riwayat awal dalam
  /// satu transaksi (SRS-F03, D01, N06).
  Future<void> bukaPelayaran({
    required String idLokal,
    required String idLokalRiwayat,
    required String idKapal,
    required String tglRencanaBerangkat,
    required DateTime estimasiPulang,
    required DateTime waktuPerubahan,
    required String namaPelaku,
    required String peranPelaku,
    String sumber = 'offline',
    String? catatan,
  }) => transaction(() async {
    await into(pelayaran).insert(
      PelayaranCompanion.insert(
        idLokal: idLokal,
        idKapal: idKapal,
        status: StatusPelayaran.persiapan,
        tglRencanaBerangkat: tglRencanaBerangkat,
        estimasiPulang: estimasiPulang.toUtc(),
        catatan: Value(catatan),
      ),
    );
    await into(riwayat).insert(
      RiwayatCompanion.insert(
        idLokal: idLokalRiwayat,
        idLokalPelayaran: idLokal,
        jenis: JenisRiwayat.status,
        nilaiBaru: StatusPelayaran.persiapan,
        waktuPerubahan: waktuPerubahan.toUtc(),
        namaPelaku: namaPelaku,
        peranPelaku: peranPelaku,
        sumber: sumber,
      ),
    );
  });

  /// Mengubah status pelayaran dan mencatat riwayat `STATUS` dalam satu
  /// transaksi. `nilai_lama` dibaca langsung dari database (SRS-F03, N06).
  Future<void> ubahStatusPelayaran({
    required String idLokalPelayaran,
    required String idLokalRiwayat,
    required String statusBaru,
    required DateTime waktuPerubahan,
    required String namaPelaku,
    required String peranPelaku,
    String sumber = 'offline',
    DateTime? waktuBerangkat,
    DateTime? waktuPulangAktual,
    String? alasan,
    bool? denganPengecualian,
  }) => transaction(() async {
    final lama = await _ambilPelayaran(idLokalPelayaran);
    await (update(
      pelayaran,
    )..where((t) => t.idLokal.equals(idLokalPelayaran))).write(
      PelayaranCompanion(
        status: Value(statusBaru),
        waktuBerangkat: Value.absentIfNull(waktuBerangkat?.toUtc()),
        waktuPulangAktual: Value.absentIfNull(waktuPulangAktual?.toUtc()),
        alasanBatal: statusBaru == StatusPelayaran.dibatalkan
            ? Value.absentIfNull(alasan)
            : const Value.absent(),
        denganPengecualian: Value.absentIfNull(denganPengecualian),
      ),
    );
    await into(riwayat).insert(
      RiwayatCompanion.insert(
        idLokal: idLokalRiwayat,
        idLokalPelayaran: idLokalPelayaran,
        jenis: JenisRiwayat.status,
        nilaiLama: Value(lama.status),
        nilaiBaru: statusBaru,
        alasan: Value(alasan),
        waktuPerubahan: waktuPerubahan.toUtc(),
        namaPelaku: namaPelaku,
        peranPelaku: peranPelaku,
        sumber: sumber,
      ),
    );
  });

  /// Mengubah estimasi pulang pelayaran dan mencatat riwayat `ESTIMASI` dalam
  /// satu transaksi. `nilai_lama` dibaca langsung dari database (SRS-F04, N06).
  Future<void> ubahEstimasiPelayaran({
    required String idLokalPelayaran,
    required String idLokalRiwayat,
    required DateTime estimasiBaru,
    required DateTime waktuPerubahan,
    required String namaPelaku,
    required String peranPelaku,
    String? alasan,
    String sumber = 'offline',
  }) => transaction(() async {
    final lama = await _ambilPelayaran(idLokalPelayaran);
    final estimasiUtc = estimasiBaru.toUtc();
    await (update(pelayaran)..where((t) => t.idLokal.equals(idLokalPelayaran)))
        .write(PelayaranCompanion(estimasiPulang: Value(estimasiUtc)));
    await into(riwayat).insert(
      RiwayatCompanion.insert(
        idLokal: idLokalRiwayat,
        idLokalPelayaran: idLokalPelayaran,
        jenis: JenisRiwayat.estimasi,
        nilaiLama: Value(lama.estimasiPulang.toUtc().toIso8601String()),
        nilaiBaru: estimasiUtc.toIso8601String(),
        alasan: Value(alasan),
        waktuPerubahan: waktuPerubahan.toUtc(),
        namaPelaku: namaPelaku,
        peranPelaku: peranPelaku,
        sumber: sumber,
      ),
    );
  });

  /// Menandai jenis ikan terhapus bila tak dipakai tangkapan/penjualan aktif.
  Future<bool> hapusJenisIkan({
    required String idLokal,
    required DateTime dihapusPada,
  }) => transaction(() async {
    final dipakaiTangkapan =
        await (select(tangkapan)
              ..where(
                (t) => t.idLokalJenis.equals(idLokal) & t.dihapusPada.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (dipakaiTangkapan != null) return false;

    final dipakaiPenjualan =
        await (select(penjualan)
              ..where(
                (t) => t.idLokalJenis.equals(idLokal) & t.dihapusPada.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (dipakaiPenjualan != null) return false;

    final berubah =
        await (update(
              jenisIkan,
            )..where((t) => t.idLokal.equals(idLokal) & t.dihapusPada.isNull()))
            .write(JenisIkanCompanion(dihapusPada: Value(dihapusPada.toUtc())));
    return berubah > 0;
  });

  /// Menandai persinggahan terhapus bila tak dipakai penjualan aktif.
  Future<bool> hapusPersinggahan({
    required String idLokal,
    required DateTime dihapusPada,
  }) => transaction(() async {
    final dipakai =
        await (select(penjualan)
              ..where(
                (t) =>
                    t.idLokalPersinggahan.equals(idLokal) &
                    t.dihapusPada.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (dipakai != null) return false;

    final berubah =
        await (update(
              persinggahan,
            )..where((t) => t.idLokal.equals(idLokal) & t.dihapusPada.isNull()))
            .write(
              PersinggahanCompanion(dihapusPada: Value(dihapusPada.toUtc())),
            );
    return berubah > 0;
  });

  /// Menandai perbekalan terhapus bila tak dipakai pembelian aktif.
  Future<bool> hapusPerbekalan({
    required String idLokal,
    required DateTime dihapusPada,
  }) => transaction(() async {
    final dipakai =
        await (select(biaya)
              ..where(
                (t) =>
                    t.idLokalPerbekalan.equals(idLokal) &
                    t.dihapusPada.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (dipakai != null) return false;

    final berubah =
        await (update(
              perbekalan,
            )..where((t) => t.idLokal.equals(idLokal) & t.dihapusPada.isNull()))
            .write(
              PerbekalanCompanion(dihapusPada: Value(dihapusPada.toUtc())),
            );
    return berubah > 0;
  });
}
