import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';

void main() {
  group('antrean sinkron', () {
    late DatabaseLokal db;

    setUp(() {
      db = DatabaseLokal.memori();
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'operasi tersimpan dan terbaca berurutan sesuai urutan dibuat',
      () async {
        final waktu1 = DateTime.utc(2026, 12, 30, 8, 0, 0);
        final waktu2 = DateTime.utc(2026, 12, 30, 8, 1, 0);
        final waktu3 = DateTime.utc(2026, 12, 30, 8, 2, 0);

        final urut1 = await db.tambahAntreanSinkron(
          idOperasi: 'op-1',
          entitas: EntitasSinkron.pelayaran,
          operasi: OperasiSinkron.buat,
          idLokal: 'lokal-pelayaran-1',
          waktuPerubahan: waktu1,
          data: '{"tgl_rencana_berangkat":"2027-01-05"}',
        );
        final urut2 = await db.tambahAntreanSinkron(
          idOperasi: 'op-2',
          entitas: EntitasSinkron.pelayaran,
          operasi: OperasiSinkron.ubahStatus,
          idLokal: 'lokal-pelayaran-1',
          waktuPerubahan: waktu2,
          data: '{"status_baru":"Berlayar"}',
        );
        final urut3 = await db.tambahAntreanSinkron(
          idOperasi: 'op-3',
          entitas: EntitasSinkron.jenisIkan,
          operasi: OperasiSinkron.hapus,
          idLokal: 'lokal-ikan-1',
          waktuPerubahan: waktu3,
        );

        final antrean = await db.ambilAntreanMenunggu();

        expect(urut1, lessThan(urut2));
        expect(urut2, lessThan(urut3));
        expect(antrean.map((e) => e.idOperasi).toList(), [
          'op-1',
          'op-2',
          'op-3',
        ]);
        expect(antrean[0].status, StatusSinkron.menunggu);
        expect(antrean[0].kodePenolakan, isNull);
        expect(antrean[0].pesanPenolakan, isNull);
        expect(antrean[1].operasi, OperasiSinkron.ubahStatus);
        expect(antrean[2].entitas, EntitasSinkron.jenisIkan);
        expect(antrean[2].data, isNull);
      },
    );

    test('waktu_perubahan tetap UTC dan nilainya utuh saat dibaca kembali', () async {
      final waktuUtc = DateTime.utc(2026, 12, 17, 3, 15, 45, 123);
      final waktuLokal = DateTime(2026, 12, 17, 10, 15, 45, 456);

      await db.tambahAntreanSinkron(
        idOperasi: 'op-utc',
        entitas: EntitasSinkron.tangkapan,
        operasi: OperasiSinkron.buat,
        idLokal: 'lokal-tangkapan-1',
        waktuPerubahan: waktuUtc,
        data: '{"berat_x100":40000}',
      );
      await db.tambahAntreanSinkron(
        idOperasi: 'op-lokal',
        entitas: EntitasSinkron.penjualan,
        operasi: OperasiSinkron.buat,
        idLokal: 'lokal-penjualan-1',
        waktuPerubahan: waktuLokal,
        data: '{"jumlah_x100":10000}',
      );

      final antrean = await db.ambilAntreanMenunggu();

      expect(antrean[0].waktuPerubahan.isUtc, isTrue);
      expect(antrean[0].waktuPerubahan, waktuUtc);
      expect(antrean[1].waktuPerubahan.isUtc, isTrue);
      expect(antrean[1].waktuPerubahan, waktuLokal.toUtc());

      final barisMentah = await db
          .customSelect(
            'SELECT waktu_perubahan FROM antrean_sinkron WHERE id_operasi = ?',
            variables: [Variable.withString('op-utc')],
          )
          .getSingle();
      expect(
        barisMentah.read<String>('waktu_perubahan'),
        '2026-12-17T03:15:45.123Z',
      );
    });

    test('id_operasi ganda ditolak', () async {
      await db.tambahAntreanSinkron(
        idOperasi: 'op-sama',
        entitas: EntitasSinkron.tangkapan,
        operasi: OperasiSinkron.buat,
        idLokal: 'lokal-1',
        waktuPerubahan: DateTime.utc(2026, 12, 30, 9, 0, 0),
        data: '{"berat_x100":1000}',
      );

      await expectLater(
        () => db.tambahAntreanSinkron(
          idOperasi: 'op-sama',
          entitas: EntitasSinkron.tangkapan,
          operasi: OperasiSinkron.buat,
          idLokal: 'lokal-2',
          waktuPerubahan: DateTime.utc(2026, 12, 30, 9, 1, 0),
          data: '{"berat_x100":2000}',
        ),
        throwsA(
          predicate<Object>(
            (err) => err.toString().toUpperCase().contains('UNIQUE'),
          ),
        ),
      );
    });

    test('operasi yang ditolak tidak ikut terbaca sebagai menunggu', () async {
      await db.tambahAntreanSinkron(
        idOperasi: 'op-ditolak',
        entitas: EntitasSinkron.penjualan,
        operasi: OperasiSinkron.buat,
        idLokal: 'lokal-jual-1',
        waktuPerubahan: DateTime.utc(2026, 12, 18, 4, 0, 0),
        data: '{"jumlah_x100":150000}',
      );
      await db.tambahAntreanSinkron(
        idOperasi: 'op-diterima',
        entitas: EntitasSinkron.tangkapan,
        operasi: OperasiSinkron.buat,
        idLokal: 'lokal-tangkap-1',
        waktuPerubahan: DateTime.utc(2026, 12, 18, 4, 1, 0),
        data: '{"berat_x100":40000}',
      );
      await db.tambahAntreanSinkron(
        idOperasi: 'op-menunggu',
        entitas: EntitasSinkron.biaya,
        operasi: OperasiSinkron.buat,
        idLokal: 'lokal-biaya-1',
        waktuPerubahan: DateTime.utc(2026, 12, 18, 4, 2, 0),
        data: '{"jumlah":500000}',
      );

      final diubahDitolak = await db.ubahStatusAntrean(
        idOperasi: 'op-ditolak',
        status: StatusSinkron.ditolak,
        kodePenolakan: 'STOK_TIDAK_CUKUP',
        pesanPenolakan:
            'Stok Tongkol tersedia 1.200 kg; jumlah dijual 1.500 kg.',
      );
      final diubahDiterima = await db.ubahStatusAntrean(
        idOperasi: 'op-diterima',
        status: StatusSinkron.diterima,
      );

      expect(diubahDitolak, 1);
      expect(diubahDiterima, 1);

      final menunggu = await db.ambilAntreanMenunggu();
      expect(menunggu.map((e) => e.idOperasi).toList(), ['op-menunggu']);

      final barisDitolak = await (db.select(
        db.antreanSinkron,
      )..where((t) => t.idOperasi.equals('op-ditolak'))).getSingle();
      expect(barisDitolak.status, StatusSinkron.ditolak);
      expect(barisDitolak.kodePenolakan, 'STOK_TIDAK_CUKUP');
      expect(
        barisDitolak.pesanPenolakan,
        'Stok Tongkol tersedia 1.200 kg; jumlah dijual 1.500 kg.',
      );
    });
  });

  test(
    'databaseLokalProvider menutup database saat container dibuang',
    () async {
      final container = ProviderContainer(
        overrides: [
          sesiProvider.overrideWithBuild(
            (ref, notifier) => Sesi(
              token: 'tkn-1',
              peran: Peran.nelayan,
              idPengguna: 'akun-1',
              namaLengkap: 'Sutrisno',
              idKapal: 'kpl-1',
              kedaluwarsa: DateTime.utc(2027, 1, 1),
            ),
          ),
          koneksiDatabaseProvider.overrideWith(
            (ref, idPengguna) => NativeDatabase.memory(),
          ),
        ],
      );

      final dbProvider = container.read(databaseLokalProvider);
      expect(await dbProvider.ambilAntreanMenunggu(), isEmpty);

      container.dispose();
      await Future<void>.delayed(Duration.zero);

      await expectLater(
        () => dbProvider.ambilAntreanMenunggu(),
        throwsA(isA<StateError>()),
      );
    },
  );
}
