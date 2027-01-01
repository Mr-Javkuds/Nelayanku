import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/sesi.dart';

final _sesi = Sesi(
  token: 'tok-1',
  peran: Peran.nelayan,
  idPengguna: 'u-1',
  namaLengkap: 'Budi',
  idKapal: 'k-1',
  kedaluwarsa: DateTime.utc(2028),
);

void main() {
  group('tabel hasil laut', () {
    late DatabaseLokal db;
    final t = DateTime(2027, 1, 10, 9, 30);
    final tUtc = t.toUtc();

    setUp(() => db = DatabaseLokal.memori());
    tearDown(() async => db.close());

    Future<void> isiDasar() => db.batch((b) {
      b.insert(
        db.pelayaran,
        PelayaranCompanion.insert(
          idLokal: 'ply-1',
          idKapal: 'k-1',
          status: 'Berlayar',
          tglRencanaBerangkat: '2027-01-05',
          waktuBerangkat: Value(DateTime.utc(2027, 1, 5)),
          estimasiPulang: DateTime.utc(2027, 1, 20),
        ),
      );
      b.insert(
        db.persinggahan,
        PersinggahanCompanion.insert(
          idLokal: 'sgh-1',
          idLokalPelayaran: 'ply-1',
          lokasi: 'Pelabuhan Juwana',
          tglTiba: '2027-01-08',
        ),
      );
      b.insert(
        db.jenisIkan,
        JenisIkanCompanion.insert(idLokal: 'ikn-1', namaIkan: 'Tongkol'),
      );
      b.insert(
        db.tangkapan,
        TangkapanCompanion.insert(
          idLokal: 'tgp-1',
          idLokalPelayaran: 'ply-1',
          idLokalJenis: 'ikn-1',
          tanggal: '2027-01-07',
          beratX100: 40000,
          namaIkan: 'Tongkol',
        ),
      );
      b.insert(
        db.penjualan,
        PenjualanCompanion.insert(
          idLokal: 'pjl-1',
          idLokalPelayaran: 'ply-1',
          idLokalJenis: 'ikn-1',
          idLokalPersinggahan: const Value('sgh-1'),
          tanggal: '2027-01-08',
          lokasi: 'TPI Juwana',
          jumlahX100: 12550,
          hargaPerKg: 32000,
          namaIkan: 'Tongkol',
        ),
      );
    });

    Future<bool> hapusIkan([String id = 'ikn-1']) =>
        db.hapusJenisIkan(idLokal: id, dihapusPada: t);
    Future<String?> hapusSinggah([String id = 'sgh-1']) async =>
        (await db.hapusPersinggahan(
          idLokal: id,
          dihapusPada: t,
          sesi: _sesi,
        ))?.kode;

    test('simpan dan baca 4 tabel hasil laut', () async {
      await isiDasar();
      final s = await db.select(db.persinggahan).getSingle();
      final j = await db.select(db.jenisIkan).getSingle();
      final tk = await db.select(db.tangkapan).getSingle();
      final pj = await db.select(db.penjualan).getSingle();
      expect(
        s.idPersinggahan ?? j.idJenis ?? tk.idTangkapan ?? pj.idPenjualan,
        isNull,
      );
      expect(
        [s.tglTiba, tk.beratX100, pj.jumlahX100, pj.hargaPerKg],
        ['2027-01-08', 40000, 12550, 32000],
      );
      expect(
        pj.totalHarga ??
            s.dihapusPada ??
            j.dihapusPada ??
            tk.dihapusPada ??
            pj.dihapusPada,
        isNull,
      );
    });

    test('hapusJenisIkan patuh SYS-DATA-2 dan SYS-DATA-3', () async {
      await isiDasar();
      expect(await hapusIkan(), isFalse);
      await (db.update(db.tangkapan)..where((r) => r.idLokal.equals('tgp-1')))
          .write(TangkapanCompanion(dihapusPada: Value(tUtc)));
      expect(await hapusIkan(), isFalse);
      await (db.update(db.penjualan)..where((r) => r.idLokal.equals('pjl-1')))
          .write(PenjualanCompanion(dihapusPada: Value(tUtc)));
      expect(await hapusIkan(), isTrue);
      expect(await hapusIkan(), isFalse);
      final j = await db.select(db.jenisIkan).getSingle();
      expect(j.dihapusPada, tUtc);
      expect(j.dihapusPada!.isUtc, isTrue);
    });

    test('hapusJenisIkan ditolak bila hanya dipakai tangkapan', () async {
      await db.batch((b) {
        b.insert(
          db.jenisIkan,
          JenisIkanCompanion.insert(idLokal: 'ikn-1', namaIkan: 'Tongkol'),
        );
        b.insert(
          db.tangkapan,
          TangkapanCompanion.insert(
            idLokal: 'tgp-1',
            idLokalPelayaran: 'ply-1',
            idLokalJenis: 'ikn-1',
            tanggal: '2027-01-07',
            beratX100: 40000,
            namaIkan: 'Tongkol',
          ),
        );
      });
      expect(await hapusIkan(), isFalse);
      final j = await db.select(db.jenisIkan).getSingle();
      expect(j.dihapusPada, isNull);
    });

    test('hapusPersinggahan patuh SYS-DATA-2 dan SYS-DATA-3', () async {
      await isiDasar();
      expect(await hapusSinggah(), 'MASIH_DIPAKAI');
      await (db.update(db.penjualan)..where((r) => r.idLokal.equals('pjl-1')))
          .write(PenjualanCompanion(dihapusPada: Value(tUtc)));
      expect(await hapusSinggah(), isNull);
      expect(await hapusSinggah('tidak-ada'), 'TIDAK_DITEMUKAN');
      final s = await db.select(db.persinggahan).getSingle();
      expect(s.dihapusPada, tUtc);
      expect(s.dihapusPada!.isUtc, isTrue);
    });
  });
}
