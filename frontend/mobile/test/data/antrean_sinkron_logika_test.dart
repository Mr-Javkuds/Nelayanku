import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';

final _sesi = Sesi(
  token: 't',
  peran: Peran.nelayan,
  idPengguna: 'u1',
  namaLengkap: 'Sutrisno',
  idKapal: 'k1',
  kedaluwarsa: DateTime.utc(2100),
);

void main() {
  group('logika antrean sinkron', () {
    late DatabaseLokal db;
    final waktuDasar = DateTime.utc(2026, 12, 30, 8, 0, 0);

    Future<int> tambah(
      String idOperasi,
      String idLokal, {
      OperasiSinkron operasi = OperasiSinkron.buat,
      String? data = '{"berat_x100":1000}',
    }) {
      return db.tambahAntreanSinkron(
        idOperasi: idOperasi,
        entitas: EntitasSinkron.tangkapan,
        operasi: operasi,
        idLokal: idLokal,
        waktuPerubahan: waktuDasar,
        data: data,
      );
    }

    setUp(() => db = DatabaseLokal.memori());
    tearDown(() async => db.close());

    test('mengambil maksimal 100 operasi urut nomor_urut naik', () async {
      for (var i = 1; i <= 105; i++) {
        await tambah('op-$i', 'lokal-$i');
      }

      final siapKirim = await db.ambilAntreanSiapKirim();

      expect(siapKirim, hasLength(100));
      expect(siapKirim.first.idOperasi, 'op-1');
      expect(siapKirim.last.idOperasi, 'op-100');
      for (var i = 1; i < siapKirim.length; i++) {
        expect(siapKirim[i - 1].nomorUrut, lessThan(siapKirim[i].nomorUrut));
      }
    });

    test('menahan operasi ditolak dan menunggu ber-id_lokal sama serta tampil di daftar ditolak', () async {
      await tambah('op-1', 'lokal-a');
      await tambah('op-2', 'lokal-a', operasi: OperasiSinkron.ubah);
      await tambah('op-3', 'lokal-b');
      await db.terapkanHasilSync([
        const HasilSinkronOperasi.ditolak(
          'op-1',
          kodePenolakan: 'STOK_TIDAK_CUKUP',
          pesanPenolakan: 'Stok kurang.',
        ),
      ]);

      final siapKirim = await db.ambilAntreanSiapKirim();
      final ditolak = await db.ambilAntreanDitolak(sesi: _sesi);

      expect(siapKirim.map((e) => e.idOperasi).toList(), ['op-3']);
      expect(ditolak.map((e) => e.idOperasi).toList(), ['op-1']);
      expect(ditolak.single.kodePenolakan, 'STOK_TIDAK_CUKUP');
      expect(ditolak.single.pesanPenolakan, 'Stok kurang.');
    });

    test(
      'hasil sebagian server membiarkan operasi tanpa jawaban tetap menunggu',
      () async {
        await tambah('op-1', 'lokal-1');
        await tambah('op-2', 'lokal-2');
        await tambah('op-3', 'lokal-3');

        await db.terapkanHasilSync([
          const HasilSinkronOperasi.diterima('op-1'),
          const HasilSinkronOperasi.ditolak(
            'op-2',
            kodePenolakan: 'ISIAN_TIDAK_SAH',
            pesanPenolakan: 'Berat wajib diisi.',
          ),
        ]);

        final siapKirim = await db.ambilAntreanSiapKirim();
        final ditolak = await db.ambilAntreanDitolak(sesi: _sesi);

        expect(siapKirim.map((e) => e.idOperasi).toList(), ['op-3']);
        expect(siapKirim.single.status, StatusSinkron.menunggu);
        expect(ditolak.map((e) => e.idOperasi).toList(), ['op-2']);
        expect(ditolak.single.kodePenolakan, 'ISIAN_TIDAK_SAH');
      },
    );

    test('perbaikan operasi ditolak mengganti dengan id_operasi baru dalam satu transaksi', () async {
      await tambah('op-lama', 'lokal-a', data: '{"berat_x100":99999}');
      await tambah('op-lanjut', 'lokal-a', operasi: OperasiSinkron.ubah);
      await tambah('op-lain', 'lokal-b');
      await db.terapkanHasilSync([
        const HasilSinkronOperasi.ditolak(
          'op-lama',
          kodePenolakan: 'STOK_TIDAK_CUKUP',
          pesanPenolakan: 'Stok kurang.',
        ),
      ]);

      Future<int> perbaiki(String lama, String baru, [DateTime? waktu]) {
        return db.perbaikiOperasiDitolak(
          idOperasiLama: lama,
          idOperasiBaru: baru,
          waktuPerubahan: waktu ?? waktuDasar,
          data: '{"berat_x100":500}',
        );
      }

      await expectLater(
        () => perbaiki('op-lama', 'op-lama'),
        throwsArgumentError,
      );
      await expectLater(
        () => perbaiki('op-lain', 'op-baru-1'),
        throwsStateError,
      );
      await expectLater(
        () => perbaiki('op-lama', 'op-lain'),
        throwsA(anything),
      );
      expect(
        (await db.ambilAntreanDitolak(sesi: _sesi)).single.idOperasi,
        'op-lama',
      );

      final waktuPerbaikan = DateTime(2026, 12, 30, 16, 30, 0);
      await perbaiki('op-lama', 'op-baru', waktuPerbaikan);

      expect(await db.ambilAntreanDitolak(sesi: _sesi), isEmpty);
      final siapKirim = await db.ambilAntreanSiapKirim();
      expect(siapKirim.map((e) => e.idOperasi).toList(), [
        'op-baru',
        'op-lanjut',
        'op-lain',
      ]);
      expect(siapKirim.first.idLokal, 'lokal-a');
      expect(siapKirim.first.data, '{"berat_x100":500}');
      expect(siapKirim.first.waktuPerubahan.isUtc, isTrue);
      expect(siapKirim.first.waktuPerubahan, waktuPerbaikan.toUtc());
      expect(siapKirim.first.status, StatusSinkron.menunggu);
    });

    test('perbaikan tanpa data baru mempertahankan isi data lama', () async {
      await tambah('op-lama', 'lokal-a', data: '{"berat_x100":12345}');
      await db.terapkanHasilSync([
        const HasilSinkronOperasi.ditolak('op-lama'),
      ]);

      await db.perbaikiOperasiDitolak(
        idOperasiLama: 'op-lama',
        idOperasiBaru: 'op-baru',
        waktuPerubahan: waktuDasar,
      );

      final siapKirim = await db.ambilAntreanSiapKirim();
      expect(siapKirim.single.idOperasi, 'op-baru');
      expect(siapKirim.single.data, '{"berat_x100":12345}');
    });

    test('perbaikan operasi pertama dapat terkirim sambil tetap menahan operasi setelah ditolak berikutnya', () async {
      await tambah('op-1', 'lokal-a');
      await tambah('op-2', 'lokal-a', operasi: OperasiSinkron.ubah);
      await tambah('op-3', 'lokal-a', operasi: OperasiSinkron.ubah);
      await db.terapkanHasilSync([
        const HasilSinkronOperasi.ditolak(
          'op-1',
          kodePenolakan: 'STOK_TIDAK_CUKUP',
          pesanPenolakan: 'Stok kurang.',
        ),
        const HasilSinkronOperasi.ditolak(
          'op-2',
          kodePenolakan: 'ISIAN_TIDAK_SAH',
          pesanPenolakan: 'Berat wajib diisi.',
        ),
      ]);

      await db.perbaikiOperasiDitolak(
        idOperasiLama: 'op-1',
        idOperasiBaru: 'op-1-baru',
        waktuPerubahan: waktuDasar,
      );

      final siapKirim = await db.ambilAntreanSiapKirim();
      expect(siapKirim.map((e) => e.idOperasi).toList(), ['op-1-baru']);
    });

    test('perbaikan induk mengirim ulang turunan INDUK_DITOLAK saja', () async {
      await tambah('induk', 'lokal-a');
      await tambah('turunan-1', 'lokal-b', data: '{"berat_x100":7}');
      await tambah('sebab-lain', 'lokal-c');
      await tambah('turunan-2', 'lokal-d');
      const kode = {
        'induk': 'PELAYARAN_AKTIF_ADA',
        'turunan-1': 'INDUK_DITOLAK',
        'sebab-lain': 'STOK_TIDAK_CUKUP',
        'turunan-2': 'INDUK_DITOLAK',
      };
      await db.terapkanHasilSync([
        for (final MapEntry(:key, :value) in kode.entries)
          HasilSinkronOperasi.ditolak(
            key,
            kodePenolakan: value,
            pesanPenolakan: 'Ditolak.',
          ),
      ]);
      final sebelum = await db.select(db.antreanSinkron).get();

      // Daftar perbaikan pengguna tidak memuat turunan.
      expect(
        (await db.ambilAntreanDitolak(sesi: _sesi)).map((e) => e.idOperasi),
        ['induk', 'sebab-lain'],
      );
      expect(await db.ambilAntreanSiapKirim(), isEmpty);

      await db.perbaikiOperasiDitolak(
        idOperasiLama: 'induk',
        idOperasiBaru: 'induk-baru',
        waktuPerubahan: waktuDasar,
      );

      final siapKirim = await db.ambilAntreanSiapKirim();
      expect(siapKirim.map((e) => e.idLokal), [
        'lokal-a',
        'lokal-b',
        'lokal-d',
      ]);
      expect(siapKirim.first.idOperasi, 'induk-baru');
      expect(siapKirim.map((e) => e.idOperasi).toSet(), hasLength(3));
      final turunan = siapKirim[1];
      expect(turunan.idOperasi, isNot('turunan-1'));
      // Selain id, status, dan penolakan, semua kolom tetap.
      expect(
        turunan,
        sebelum[1].copyWith(
          idOperasi: turunan.idOperasi,
          status: StatusSinkron.menunggu,
          kodePenolakan: const Value(null),
          pesanPenolakan: const Value(null),
        ),
      );
      // Penolakan karena sebab lain tidak ikut berubah.
      expect((await db.ambilAntreanDitolak(sesi: _sesi)).single, sebelum[2]);
    });

    test('"ubah" pada "buat" yang ditolak melengkapi "buat" itu', () async {
      await tambah('buat', 'a', data: '{"berat_x100":0,"lokasi":"Banda"}');
      await tambah(
        'menunggu',
        'a',
        operasi: OperasiSinkron.ubah,
        data: '{"lokasi":"Seram"}',
      );
      await db.terapkanHasilSync(const [HasilSinkronOperasi.ditolak('buat')]);

      await db.tambahAntreanSinkron(
        idOperasi: 'baru',
        entitas: EntitasSinkron.tangkapan,
        operasi: OperasiSinkron.ubah,
        idLokal: 'a',
        waktuPerubahan: waktuDasar.add(const Duration(hours: 1)),
        data: '{"berat_x100":500}',
      );

      expect(await db.ambilAntreanDitolak(sesi: _sesi), isEmpty);
      final [buat, menunggu, baru] = await db.ambilAntreanSiapKirim();
      expect(buat.idOperasi, isNot('buat'));
      expect(buat.operasi, OperasiSinkron.buat);
      expect(buat.data, '{"berat_x100":500,"lokasi":"Banda"}');
      // Waktu lama: "ubah lokasi" yang sudah menunggu tidak kalah waktu.
      expect(buat.waktuPerubahan, waktuDasar);
      expect(menunggu.idOperasi, isNot('menunggu'));
      expect(menunggu.data, '{"lokasi":"Seram"}');
      expect(baru.idOperasi, 'baru');
      expect(baru.waktuPerubahan.isAfter(menunggu.waktuPerubahan), isTrue);
    });

    test('"buat" tanpa jawaban server tidak diganti saat diperbaiki', () async {
      await tambah('buat', 'a');
      await tambah('ubah', 'a', operasi: OperasiSinkron.ubah);
      await db.terapkanHasilSync(const [HasilSinkronOperasi.ditolak('ubah')]);

      await tambah(
        'baru',
        'a',
        operasi: OperasiSinkron.ubah,
        data: '{"berat_x100":500}',
      );

      final [buat, ubah, baru] = await db.ambilAntreanSiapKirim();
      expect([buat.idOperasi, buat.data], ['buat', '{"berat_x100":1000}']);
      expect(ubah.idOperasi, isNot('ubah'));
      expect([ubah.data, baru.data], [baru.data, '{"berat_x100":500}']);
    });

    test('"ubah" tidak mengganti "hapus" dan pelayaran yang ditolak', () async {
      for (final (entitas, operasi, kode) in [
        (EntitasSinkron.biaya, OperasiSinkron.hapus, 'MASIH_DIPAKAI'),
        (EntitasSinkron.pelayaran, OperasiSinkron.buat, 'PELAYARAN_AKTIF_ADA'),
      ]) {
        final id = '${entitas.nilai}-$kode';
        Future<int> antre(String idOperasi, OperasiSinkron jenis) =>
            db.tambahAntreanSinkron(
              idOperasi: idOperasi,
              entitas: entitas,
              operasi: jenis,
              idLokal: id,
              waktuPerubahan: waktuDasar,
              data: jenis == OperasiSinkron.hapus ? null : '{"catatan":"x"}',
            );
        await antre(id, operasi);
        await db.terapkanHasilSync([
          HasilSinkronOperasi.ditolak(id, kodePenolakan: kode),
        ]);
        await antre('ubah-$id', OperasiSinkron.ubah);

        final baris = await (db.select(
          db.antreanSinkron,
        )..where((t) => t.idLokal.equals(id))).get();
        expect(baris.map((b) => b.idOperasi), [id, 'ubah-$id']);
        expect(baris.first.status, StatusSinkron.ditolak);
      }
    });

    test(
      'turunan dilepas walau masih ada data yang harus diperbaiki',
      () async {
        await tambah('induk', 'lokal-a');
        await tambah('turunan', 'lokal-b');
        await db.terapkanHasilSync(const [
          HasilSinkronOperasi.ditolak(
            'induk',
            kodePenolakan: 'STOK_TIDAK_CUKUP',
          ),
          HasilSinkronOperasi.ditolak(
            'turunan',
            kodePenolakan: 'INDUK_DITOLAK',
          ),
        ]);
        await db.antreUlangTurunanTertahan();

        expect(
          (await db.ambilAntreanDitolak(sesi: _sesi)).single.idOperasi,
          'induk',
        );

        final siapKirim = await db.ambilAntreanSiapKirim();
        expect(siapKirim.single.idLokal, 'lokal-b');
        expect(siapKirim.single.idOperasi, isNot('turunan'));
      },
    );

    test('balasan ditolak untuk operasi yang sudah diterima tidak mengubah statusnya', () async {
      await tambah('op-1', 'lokal-a');
      await db.terapkanHasilSync([const HasilSinkronOperasi.diterima('op-1')]);
      await db.terapkanHasilSync([
        const HasilSinkronOperasi.ditolak(
          'op-1',
          kodePenolakan: 'STOK_TIDAK_CUKUP',
          pesanPenolakan: 'Stok kurang.',
        ),
      ]);

      final baris = await (db.select(
        db.antreanSinkron,
      )..where((t) => t.idOperasi.equals('op-1'))).getSingle();
      expect(baris.status, StatusSinkron.diterima);
      expect(baris.kodePenolakan, isNull);
      expect(baris.pesanPenolakan, isNull);
    });
  });
}
