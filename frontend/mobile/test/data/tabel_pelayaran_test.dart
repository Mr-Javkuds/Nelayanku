import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/data/tabel_pelayaran.dart';

void main() {
  group('tabel kapal, pelayaran, dan riwayat', () {
    late DatabaseLokal db;
    final t0 = DateTime.utc(2027, 1, 5, 6, 0);
    final est1 = DateTime.utc(2027, 2, 10);
    final est2 = DateTime.utc(2027, 2, 20);

    Sesi sesi(
      String? kapal, {
      Peran peran = Peran.nelayan,
      String nama = 'Sutrisno',
    }) => Sesi(
      token: 'token',
      peran: peran,
      idPengguna: 'pengguna-1',
      namaLengkap: nama,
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

    Future<Penolakan?> ubahEstimasi(
      String id, {
      String? riw,
      DateTime? estimasi,
      String alasan = 'Pindah lokasi',
      Sesi? s,
    }) => db.ubahEstimasiPelayaran(
      idLokalPelayaran: id,
      idLokalRiwayat: riw,
      estimasiBaru: estimasi ?? est2,
      alasan: alasan,
      waktuPerubahan: t0.add(const Duration(days: 1)),
      sesi: s ?? sesi('kapal-1'),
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
      final lokal = DateTime(2027, 1, 4, 12, 0);
      await buka();
      final ply1 = await idTerakhir();
      await ubahStatus(ply1, StatusPelayaran.berlayar, waktu: lokal);
      expect(await ubahEstimasi(ply1, riw: 'riw-3'), isNull);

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
      expect(r[2].namaPelaku, 'Sutrisno');
      expect(r[2].peranPelaku, 'NELAYAN');
      expect(r[2].sumber, 'offline');
      expect(r[2].alasan, 'Pindah lokasi');
      expect(r.every((e) => e.waktuPerubahan.isUtc), isTrue);

      final op = (await db.ambilAntreanMenunggu()).last;
      expect(op.entitas, EntitasSinkron.estimasi);
      expect(op.operasi, OperasiSinkron.buat);
      expect(op.idLokal, 'riw-3');
      expect(jsonDecode(op.data!), {
        'id_lokal_pelayaran': ply1,
        'estimasi_baru': est2.toIso8601String(),
        'alasan': 'Pindah lokasi',
      });

      await expectLater(
        () => ubahStatus('tidak-ada', StatusPelayaran.berlayar),
        throwsA(isA<StateError>()),
      );
      expect(
        (await ubahEstimasi('tidak-ada', riw: 'riw-y'))?.kode,
        'TIDAK_DITEMUKAN',
      );
      expect(await db.select(db.riwayat).get(), hasLength(3));
    });

    test(
      'ubahEstimasiPelayaran menolak akses, status, dan alasan kosong',
      () async {
        await buka();
        final ply1 = await idTerakhir();

        final saatPersiapan = await ubahEstimasi(ply1);
        expect(saatPersiapan?.kode, 'PELAYARAN_TIDAK_BERLAYAR');
        expect(
          saatPersiapan?.pesan,
          'Estimasi hanya dapat diubah saat pelayaran Berlayar.',
        );

        await ubahStatus(ply1, StatusPelayaran.berlayar);
        for (final s in [sesi('kapal-1', peran: Peran.pengelola), sesi(null)]) {
          final ditolak = await ubahEstimasi(ply1, s: s);
          expect(ditolak?.kode, 'AKSES_DITOLAK');
          expect(ditolak?.pesan, 'Hak akses tidak mencukupi.');
        }

        final kapalLain = await ubahEstimasi(ply1, s: sesi('kapal-2'));
        expect(kapalLain?.kode, 'TIDAK_DITEMUKAN');
        expect(kapalLain?.pesan, 'Data tidak ditemukan.');

        final tanpaAlasan = await ubahEstimasi(ply1, alasan: '   ');
        expect(tanpaAlasan?.kode, 'ISIAN_TIDAK_SAH');
        expect(tanpaAlasan?.pesan, 'Alasan perubahan wajib diisi.');

        // Estimasi lampau tetap diterima (F04, D08).
        final lampau = DateTime.utc(2026, 12, 1);
        expect(
          await ubahEstimasi(ply1, estimasi: lampau, alasan: ' Koreksi '),
          isNull,
        );
        expect(
          (await db.select(db.pelayaran).getSingle()).estimasiPulang,
          lampau,
        );
        expect((await db.select(db.riwayat).get()).last.alasan, 'Koreksi');

        // Pelayaran ditutup (Selesai dan Dibatalkan) tidak bisa diubah.
        await ubahStatus(ply1, StatusPelayaran.selesai);
        final ditutup = await ubahEstimasi(ply1);
        expect(ditutup?.kode, 'PELAYARAN_SUDAH_DITUTUP');
        expect(
          ditutup?.pesan,
          'Pelayaran sudah Selesai/Dibatalkan dan hanya dapat dibaca.',
        );

        await buka();
        final ply2 = await idTerakhir();
        await ubahStatus(ply2, StatusPelayaran.dibatalkan, alasan: 'Cuaca');
        final dibatalkan = await ubahEstimasi(ply2);
        expect(dibatalkan?.kode, 'PELAYARAN_SUDAH_DITUTUP');
        expect(
          dibatalkan?.pesan,
          'Pelayaran sudah Selesai/Dibatalkan dan hanya dapat dibaca.',
        );
      },
    );

    test('riwayat gagal membatalkan perubahan pelayaran (rollback)', () async {
      await buka();
      final ply1 = await idTerakhir();
      await db.customStatement(
        'CREATE TRIGGER gagal BEFORE INSERT ON antrean_sinkron '
        "BEGIN SELECT RAISE(ABORT, 'gagal'); END",
      );
      await expectLater(() => buka(kapal: 'kapal-2'), throwsA(anything));
      await expectLater(
        () => ubahStatus(ply1, StatusPelayaran.berlayar),
        throwsA(anything),
      );

      final p = await db.select(db.pelayaran).get();
      expect(p, hasLength(1));
      expect(p.single.status, StatusPelayaran.persiapan.teks);
      expect(p.single.estimasiPulang, est1);
      expect(await db.select(db.riwayat).get(), hasLength(1));
      expect(await db.select(db.antreanSinkron).get(), hasLength(9));
    });

    test('antrean gagal membatalkan ubah estimasi (rollback)', () async {
      await buka();
      final ply1 = await idTerakhir();
      await ubahStatus(ply1, StatusPelayaran.berlayar);
      await db.customStatement(
        'CREATE TRIGGER gagal BEFORE INSERT ON antrean_sinkron '
        "BEGIN SELECT RAISE(ABORT, 'gagal'); END",
      );
      await expectLater(() => ubahEstimasi(ply1), throwsA(anything));
      expect((await db.select(db.pelayaran).getSingle()).estimasiPulang, est1);
      expect(await db.select(db.riwayat).get(), hasLength(2));
      expect(await db.select(db.antreanSinkron).get(), hasLength(10));
    });
  });
}
