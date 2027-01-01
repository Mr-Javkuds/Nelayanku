import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/stok_ikan_lokal.dart';

void main() {
  late DatabaseLokal db;

  Future<void> tangkap(
    String id,
    String jenis,
    String nama,
    int beratX100, {
    DateTime? dihapus,
  }) => db
      .into(db.tangkapan)
      .insert(
        TangkapanCompanion.insert(
          idLokal: id,
          idLokalPelayaran: 'pelayaran-1',
          idLokalJenis: jenis,
          namaIkan: nama,
          tanggal: '2026-12-01',
          beratX100: beratX100,
          dihapusPada: Value(dihapus),
        ),
      );

  Future<void> jual(
    String id,
    String jenis,
    String nama,
    int jumlahX100, {
    DateTime? dihapus,
  }) => db
      .into(db.penjualan)
      .insert(
        PenjualanCompanion.insert(
          idLokal: id,
          idLokalPelayaran: 'pelayaran-1',
          idLokalJenis: jenis,
          namaIkan: nama,
          tanggal: '2026-12-02',
          lokasi: 'TPI',
          jumlahX100: jumlahX100,
          hargaPerKg: 20000,
          dihapusPada: Value(dihapus),
        ),
      );

  setUp(() async {
    db = DatabaseLokal.memori();
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'pelayaran-1',
            idKapal: 'kapal-1',
            status: 'Berlayar',
            tglRencanaBerangkat: '2026-12-01',
            estimasiPulang: DateTime.utc(2026, 12, 10),
          ),
        );
  });

  tearDown(() => db.close());

  test('tangkapan dikurangi penjualan per jenis, urut nama ikan', () async {
    final dihapus = DateTime.utc(2026, 12, 3);
    await tangkap('t1', 'j-tuna', 'Tuna', 1000);
    await tangkap('t2', 'j-tuna', 'Tuna', 500);
    await tangkap('t3', 'j-kakap', 'Kakap', 700);
    await tangkap('t4', 'j-kakap', 'Kakap', 900, dihapus: dihapus);
    await jual('p1', 'j-tuna', 'Tuna', 600);
    await jual('p2', 'j-kakap', 'Kakap', 700);
    await jual('p3', 'j-tuna', 'Tuna', 100, dihapus: dihapus);

    expect(await bacaStokIkan(db, 'kapal-1', 'pelayaran-1'), [
      (namaIkan: 'Kakap', stokX100: 0),
      (namaIkan: 'Tuna', stokX100: 900),
    ]);
  });

  test('pelayaran kapal lain menghasilkan daftar kosong', () async {
    await tangkap('t1', 'j-tuna', 'Tuna', 1000);

    expect(await bacaStokIkan(db, 'kapal-2', 'pelayaran-1'), isEmpty);
  });
}
