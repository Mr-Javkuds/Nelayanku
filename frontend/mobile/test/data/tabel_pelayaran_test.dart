import 'package:domain/domain.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_pelayaran.dart';

void main() {
  group('tabel kapal, pelayaran, dan riwayat', () {
    late DatabaseLokal db;
    final t0 = DateTime.utc(2027, 1, 5, 6, 0);
    final est1 = DateTime.utc(2027, 2, 10);
    final est2 = DateTime.utc(2027, 2, 20);

    Sesi sesi(String kapal) => Sesi(
      token: 'token',
      peran: Peran.nelayan,
      idPengguna: 'pengguna-1',
      namaLengkap: 'Sutrisno',
      idKapal: kapal,
      kedaluwarsa: est2,
    );

    Future<Penolakan?> buka({String kapal = 'kapal-1'}) => db.bukaPelayaran(
      rencanaBerangkat: DateTime(2027, 1, 6),
      estimasiPulang: est1,
      waktuPerubahan: t0,
      sesi: sesi(kapal),
    );

    Future<Penolakan?> ubahStatus(
      String id,
      StatusPelayaran status, {
      DateTime? waktu,
      String? alasan,
    }) async {
      // Item bawaan ditandai siap supaya bisa mulai berlayar.
      await db
          .update(db.checklist)
          .write(const ChecklistCompanion(status: Value('Siap')));
      return db.ubahStatusPelayaran(
        idLokalPelayaran: id,
        statusBaru: status,
        waktu: waktu ?? t0,
        waktuPerubahan: t0,
        sesi: sesi('kapal-1'),
        alasan: alasan,
      );
    }

    Future<String> idTerakhir() async =>
        (await db.select(db.pelayaran).get()).last.idLokal;

    Future<void> ubahEstimasi(
      String id,
      String riw, {
      String? alasan,
      String pelaku = 'Budi Hartono',
    }) => db.ubahEstimasiPelayaran(
      idLokalPelayaran: id,
      idLokalRiwayat: riw,
      estimasiBaru: est2,
      alasan: alasan,
      waktuPerubahan: t0.add(const Duration(days: 1)),
      namaPelaku: pelaku,
      peranPelaku: 'PENGELOLA',
      sumber: 'online',
    );

    setUp(() => db = DatabaseLokal.memori());
    tearDown(() async => db.close());

    test('D01 menolak pelayaran aktif kedua di kapal sama', () async {
      await buka();
      final ply1 = await idTerakhir();
      expect((await buka())?.kode, 'PELAYARAN_AKTIF_ADA');
      await ubahStatus(ply1, StatusPelayaran.berlayar);
      expect((await buka())?.kode, 'PELAYARAN_AKTIF_ADA');
      await buka(kapal: 'kapal-2');

      await ubahStatus(ply1, StatusPelayaran.selesai);
      await buka();
      final ply2 = await idTerakhir();
      final ditolak = await ubahStatus(ply1, StatusPelayaran.berlayar);
      expect(ditolak?.kode, 'TRANSISI_TIDAK_SAH');
      await ubahStatus(ply2, StatusPelayaran.dibatalkan, alasan: 'Cuaca');
      await buka();

      expect(await db.select(db.pelayaran).get(), hasLength(4));
    });

    test('N06 catat riwayat UTC dan gagal bila tak ada', () async {
      await db
          .into(db.kapal)
          .insert(
            KapalCompanion.insert(
              idKapal: 'kapal-1',
              namaKapal: 'KM Sinar Laut',
              pangkalan: 'Juwana, Kabupaten Pati',
              namaPengelola: 'Budi Hartono',
            ),
          );
      final lokal = DateTime(2027, 1, 6, 12, 0);
      await buka();
      final ply1 = await idTerakhir();
      await ubahStatus(ply1, StatusPelayaran.berlayar, waktu: lokal);
      await ubahEstimasi(ply1, 'riw-3', alasan: 'Pindah lokasi');

      final p = await (db.select(
        db.pelayaran,
      )..where((t) => t.idLokal.equals(ply1))).getSingle();
      expect(p.terlambat, isFalse);
      expect(p.idPelayaran ?? p.kode ?? p.versi, isNull);
      expect(p.waktuBerangkat!.isUtc, isTrue);
      expect(p.estimasiPulang, est2);

      final r = await db.select(db.riwayat).get();
      expect(r, hasLength(3));
      expect(r[0].jenis, JenisRiwayat.status);
      expect(r[0].nilaiLama, isNull);
      expect(r[0].nilaiBaru, StatusPelayaran.persiapan.teks);
      expect(r[1].nilaiLama, StatusPelayaran.persiapan.teks);
      expect(r[1].nilaiBaru, StatusPelayaran.berlayar.teks);
      expect(r[2].jenis, JenisRiwayat.estimasi);
      expect(r[2].nilaiLama, est1.toIso8601String());
      expect(r[2].nilaiBaru, est2.toIso8601String());
      expect(r[2].namaPelaku, 'Budi Hartono');
      expect(r[2].alasan, 'Pindah lokasi');
      expect(r.every((e) => e.waktuPerubahan.isUtc), isTrue);

      await expectLater(
        () => ubahStatus('tidak-ada', StatusPelayaran.berlayar),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        () => ubahEstimasi('tidak-ada', 'riw-y'),
        throwsA(isA<StateError>()),
      );
      expect(await db.select(db.riwayat).get(), hasLength(3));
    });

    test('riwayat gagal membatalkan perubahan pelayaran (rollback)', () async {
      await buka();
      final ply1 = await idTerakhir();
      final riw1 = (await db.select(db.riwayat).getSingle()).idLokal;
      await db.customStatement(
        'CREATE TRIGGER gagal BEFORE INSERT ON antrean_sinkron '
        "BEGIN SELECT RAISE(ABORT, 'gagal'); END",
      );
      await expectLater(() => buka(kapal: 'kapal-2'), throwsA(anything));
      await expectLater(
        () => ubahStatus(ply1, StatusPelayaran.berlayar),
        throwsA(anything),
      );
      await expectLater(() => ubahEstimasi(ply1, riw1), throwsA(anything));

      final p = await db.select(db.pelayaran).get();
      expect(p, hasLength(1));
      expect(p.single.status, StatusPelayaran.persiapan.teks);
      expect(p.single.estimasiPulang, est1);
      expect(await db.select(db.riwayat).get(), hasLength(1));
      expect(await db.select(db.antreanSinkron).get(), hasLength(9));
    });
  });
}
