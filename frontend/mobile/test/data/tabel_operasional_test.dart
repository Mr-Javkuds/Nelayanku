import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/data/database_lokal.dart';

void main() {
  late DatabaseLokal db;
  final waktu = DateTime(2027, 1, 10, 9, 30);

  setUp(() => db = DatabaseLokal.memori());
  tearDown(() async => db.close());

  final perbekalan = PerbekalanCompanion.insert(
    idLokal: 'pbk-1',
    namaItem: 'Solar',
    kategori: 'Bahan bakar',
    satuan: 'liter',
    stokMinimumX100: 5000,
    stokX100: 12550,
    diubahPada: Value(waktu.toUtc()),
  );
  final biaya = BiayaCompanion.insert(
    idLokal: 'bya-1',
    kategori: 'Perbekalan',
    tanggal: '2027-01-08',
    jumlah: 680000,
    idLokalPerbekalan: const Value('pbk-1'),
    kuantitasX100: const Value(10000),
  );
  final perawatan = PerawatanCompanion.insert(
    idLokal: 'prw-1',
    jenis: 'Rutin',
    tanggal: '2027-01-09',
    deskripsi: 'Ganti oli mesin',
    biaya: 250000,
    status: 'Terjadwal',
  );

  test('simpan, baca, dan CHECK tabel operasional', () async {
    await db.into(db.perbekalan).insert(perbekalan);
    await db.into(db.biaya).insert(biaya);
    await db.into(db.perawatan).insert(perawatan);

    final p = await db.select(db.perbekalan).getSingle();
    final b = await db.select(db.biaya).getSingle();
    final r = await db.select(db.perawatan).getSingle();
    expect(p.idPerbekalan ?? b.idBiaya ?? r.idPerawatan, isNull);
    expect([p.stokMinimumX100, p.stokX100], [5000, 12550]);
    expect(
      [b.tanggal, b.jumlah, b.kuantitasX100],
      ['2027-01-08', 680000, 10000],
    );
    expect([r.tanggal, r.biaya], ['2027-01-09', 250000]);
    expect(p.diubahPada, waktu.toUtc());
    expect(p.diubahPada!.isUtc, isTrue);

    const x = Value('x'); // nilai tidak sah, juga id baru agar tidak bentrok
    for (final tidakSah in [
      db.into(db.biaya).insert(biaya.copyWith(idLokal: x, kategori: x)),
      db.into(db.perawatan).insert(perawatan.copyWith(idLokal: x, jenis: x)),
      db.into(db.perawatan).insert(perawatan.copyWith(idLokal: x, status: x)),
    ]) {
      await expectLater(
        tidakSah,
        throwsA(predicate((e) => '$e'.contains('CHECK'))),
      );
    }
  });

  test('hapusPerbekalan patuh SYS-DATA-2 dan SYS-DATA-3', () async {
    await db.into(db.perbekalan).insert(perbekalan);
    await db.into(db.biaya).insert(biaya);
    Future<bool> hapus() =>
        db.hapusPerbekalan(idLokal: 'pbk-1', dihapusPada: waktu);

    expect(await hapus(), isFalse);
    await db
        .update(db.biaya)
        .write(BiayaCompanion(dihapusPada: Value(waktu.toUtc())));
    expect(await hapus(), isTrue);

    final p = await db.select(db.perbekalan).getSingle();
    expect(p.dihapusPada, waktu.toUtc());
    expect(p.dihapusPada!.isUtc, isTrue);
  });
}
