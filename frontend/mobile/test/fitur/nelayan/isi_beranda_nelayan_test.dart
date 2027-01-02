import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/fitur/nelayan/isi_beranda_nelayan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../pelayaran/bantuan_pelayaran.dart';

void main() {
  Future<({List<String> dibuka, DatabaseLokal db})> buka(
    WidgetTester tester, {
    String? status,
    String? kode = 'PLY-2026-014',
    DateTime? estimasiPulang,
    bool tanpaWaktuBerangkat = false,
    double? skalaHuruf,
    double tinggi = 1400,
  }) async {
    final dibuka = <String>[];
    final wadah = buatWadah();
    final db = wadah.read(databaseLokalProvider);
    addTearDown(() => tutupLayar(tester, wadah));
    if (status != null) {
      final berangkat = DateTime.now().subtract(const Duration(days: 10));
      await db
          .into(db.pelayaran)
          .insert(
            PelayaranCompanion.insert(
              idLokal: 'p1',
              idKapal: 'kapal-1',
              kode: Value(kode),
              status: status,
              tglRencanaBerangkat: berangkat.toIso8601String().substring(0, 10),
              waktuBerangkat: status == 'Persiapan' || tanpaWaktuBerangkat
                  ? const Value.absent()
                  : Value(berangkat.toUtc()),
              estimasiPulang:
                  (estimasiPulang ??
                          DateTime.now().add(const Duration(days: 7)))
                      .toUtc(),
            ),
          );
      if (status == 'Persiapan') {
        await db
            .into(db.checklist)
            .insert(
              ChecklistCompanion.insert(
                idLokal: 'c1',
                idLokalPelayaran: 'p1',
                namaItem: 'Solar',
                kategori: 'BBM',
                status: 'Belum siap',
              ),
            );
      }
    }
    await bukaLayar(
      tester,
      wadah,
      Scaffold(
        body: IsiBerandaNelayan(
          onBuka: (alamat) async {
            dibuka.add(alamat);
            return null;
          },
        ),
      ),
      tinggi: tinggi,
      skalaHuruf: skalaHuruf,
    );
    return (dibuka: dibuka, db: db);
  }

  testWidgets('kosong: banner D05 dan tombol Buka pelayaran', (tester) async {
    final hasil = await buka(tester);
    expect(find.byType(BannerBatasFungsi), findsOneWidget);
    expect(find.text('Belum ada pelayaran aktif'), findsOneWidget);
    expect(find.text('Stok ikan di kapal'), findsNothing);
    expect(find.text('Catat cepat'), findsNothing);
    expect(find.byType(BilahProgresPelayaran), findsNothing);
    await tester.tap(find.text('Buka pelayaran'));
    await tester.pumpAndSettle();
    expect(hasil.dibuka, ['/nelayan/pelayaran/buka']);
  });

  testWidgets('Persiapan: checklist belum siap dan Mulai berlayar', (
    tester,
  ) async {
    final hasil = await buka(tester, status: 'Persiapan');
    expect(find.byType(BannerBatasFungsi), findsOneWidget);
    expect(find.text('PLY-2026-014'), findsOneWidget);
    expect(find.text('1 item checklist belum siap'), findsOneWidget);
    expect(find.text('+ Tangkapan'), findsNothing);
    expect(find.text('Stok ikan di kapal'), findsNothing);
    expect(find.text('Catat cepat'), findsNothing);
    expect(find.byType(BilahProgresPelayaran), findsNothing);

    await tester.tap(find.text('Buka checklist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mulai berlayar'));
    await tester.pumpAndSettle();
    expect(hasil.dibuka, [
      '/nelayan/pelayaran/p1/checklist',
      '/nelayan/pelayaran/p1',
    ]);
  });

  testWidgets('Berlayar: pintasan dan kartu keuangan membuka NEL-15', (
    tester,
  ) async {
    final hasil = await buka(tester, status: 'Berlayar');
    expect(find.byType(BannerBatasFungsi), findsOneWidget);
    expect(find.text('Stok ikan di kapal'), findsOneWidget);
    expect(find.text('Catat cepat'), findsOneWidget);
    expect(find.textContaining('Hari ke-'), findsOneWidget);
    expect(find.byType(BilahProgresPelayaran), findsOneWidget);
    expect(
      tester
          .widget<BilahProgresPelayaran>(find.byType(BilahProgresPelayaran))
          .terlambat,
      isFalse,
    );
    final isiBilah = tester.widget<FractionallySizedBox>(
      find.descendant(
        of: find.byType(BilahProgresPelayaran),
        matching: find.byType(FractionallySizedBox),
      ),
    );
    expect(isiBilah.widthFactor, closeTo(10 / 17, 0.02));
    expect(find.text('+ Tangkapan'), findsOneWidget);
    expect(find.text('+ Penjualan'), findsOneWidget);
    expect(find.text('+ Persinggahan'), findsOneWidget);
    expect(find.text('+ Biaya'), findsOneWidget);
    // Pada ukuran huruf normal, tombol tersusun grid 2x2.
    expect(
      tester.getCenter(find.widgetWithText(TombolAksiCepat, '+ Tangkapan')).dy,
      tester.getCenter(find.widgetWithText(TombolAksiCepat, '+ Penjualan')).dy,
    );
    expect(
      tester
          .getCenter(find.widgetWithText(TombolAksiCepat, '+ Persinggahan'))
          .dy,
      tester.getCenter(find.widgetWithText(TombolAksiCepat, '+ Biaya')).dy,
    );

    await tester.tap(find.text('Perbarui estimasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat rincian'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Penjualan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Persinggahan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Biaya'));
    await tester.pumpAndSettle();
    expect(hasil.dibuka, [
      '/nelayan/pelayaran/p1/estimasi',
      '/nelayan/laba-rugi/p1',
      '/nelayan/tangkapan',
      '/nelayan/pelayaran/p1/persinggahan',
      '/nelayan/biaya/tambah',
    ]);
  });

  testWidgets('estimasi terlewat: banner peringatan kuning tanpa kata bahaya', (
    tester,
  ) async {
    final hasil = await buka(
      tester,
      status: 'Berlayar',
      estimasiPulang: DateTime.now().subtract(const Duration(days: 3)),
    );
    expect(find.byType(BannerBatasFungsi), findsOneWidget);
    expect(
      find.textContaining('Estimasi pulang sudah terlewat'),
      findsOneWidget,
    );
    expect(find.textContaining('bahaya'), findsNothing);
    expect(
      tester
          .widget<BilahProgresPelayaran>(find.byType(BilahProgresPelayaran))
          .terlambat,
      isTrue,
    );
    final isiBilah = tester.widget<FractionallySizedBox>(
      find.descendant(
        of: find.byType(BilahProgresPelayaran),
        matching: find.byType(FractionallySizedBox),
      ),
    );
    expect(isiBilah.widthFactor, 1.0);
    await tester.tap(find.text('Perbarui'));
    await tester.pumpAndSettle();
    expect(hasil.dibuka, ['/nelayan/pelayaran/p1/estimasi']);
  });

  testWidgets('estimasi terlewat hari ini tidak menampilkan 0 hari', (
    tester,
  ) async {
    final kini = DateTime.now();
    await buka(
      tester,
      status: 'Berlayar',
      estimasiPulang: DateTime(kini.year, kini.month, kini.day),
    );
    expect(
      find.text(
        'Estimasi pulang sudah terlewat hari ini. '
        'Perbarui estimasi bila ada sinyal.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('0 hari'), findsNothing);
  });

  testWidgets('Berlayar tanpa waktuBerangkat menyembunyikan baris Berangkat', (
    tester,
  ) async {
    await buka(tester, status: 'Berlayar', tanpaWaktuBerangkat: true);
    expect(find.textContaining('Berangkat '), findsNothing);
    expect(find.textContaining('Estimasi pulang '), findsOneWidget);
    expect(find.byType(BilahProgresPelayaran), findsNothing);
  });

  testWidgets(
    'estimasi terlewat tanpa waktuBerangkat tetap tampilkan banner tanpa bilah',
    (tester) async {
      await buka(
        tester,
        status: 'Berlayar',
        estimasiPulang: DateTime.now().subtract(const Duration(days: 3)),
        tanpaWaktuBerangkat: true,
      );
      expect(
        find.textContaining('Estimasi pulang sudah terlewat'),
        findsOneWidget,
      );
      expect(find.textContaining('Hari ke-'), findsNothing);
      expect(find.textContaining('Berangkat '), findsNothing);
      expect(find.byType(BilahProgresPelayaran), findsNothing);
    },
  );

  testWidgets('huruf besar menumpuk tombol Catat cepat dalam satu kolom', (
    tester,
  ) async {
    final hasil = await buka(
      tester,
      status: 'Berlayar',
      tanpaWaktuBerangkat: true,
      skalaHuruf: 1.5,
      tinggi: 1800,
    );
    final tangkapan = tester.getRect(
      find.widgetWithText(TombolAksiCepat, '+ Tangkapan'),
    );
    final penjualan = tester.getRect(
      find.widgetWithText(TombolAksiCepat, '+ Penjualan'),
    );
    final persinggahan = tester.getRect(
      find.widgetWithText(TombolAksiCepat, '+ Persinggahan'),
    );
    final biaya = tester.getRect(
      find.widgetWithText(TombolAksiCepat, '+ Biaya'),
    );
    expect(tangkapan.left, penjualan.left);
    expect(penjualan.left, persinggahan.left);
    expect(persinggahan.left, biaya.left);
    expect(tangkapan.bottom, lessThanOrEqualTo(penjualan.top));
    expect(penjualan.bottom, lessThanOrEqualTo(persinggahan.top));
    expect(persinggahan.bottom, lessThanOrEqualTo(biaya.top));

    await tester.tap(find.text('+ Persinggahan'));
    await tester.pumpAndSettle();
    expect(hasil.dibuka, ['/nelayan/pelayaran/p1/persinggahan']);
  });

  testWidgets('tangkapan baru tampil tanpa memuat ulang manual', (
    tester,
  ) async {
    final hasil = await buka(tester, status: 'Berlayar');
    expect(find.text('Belum ada stok ikan.'), findsOneWidget);

    await tester.tap(find.text('+ Tangkapan'));
    await tester.pumpAndSettle();
    expect(hasil.dibuka, ['/nelayan/tangkapan']);

    await hasil.db
        .into(hasil.db.jenisIkan)
        .insert(JenisIkanCompanion.insert(idLokal: 'j1', namaIkan: 'Tongkol'));
    await hasil.db
        .into(hasil.db.tangkapan)
        .insert(
          TangkapanCompanion.insert(
            idLokal: 't1',
            idLokalPelayaran: 'p1',
            idLokalJenis: 'j1',
            tanggal: '2027-01-02',
            beratX100: 1200,
            namaIkan: 'Tongkol',
          ),
        );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada stok ikan.'), findsNothing);
    expect(find.textContaining('Tongkol'), findsOneWidget);
  });

  testWidgets(
    'kode pelayaran yang terisi saat Beranda terbuka langsung tampil',
    (tester) async {
      final hasil = await buka(tester, status: 'Berlayar', kode: null);
      expect(find.text('Pelayaran baru · belum sinkron'), findsOneWidget);

      await (hasil.db.update(hasil.db.pelayaran)
            ..where((t) => t.idLokal.equals('p1')))
          .write(const PelayaranCompanion(kode: Value('PLY-2026-099')));
      await tester.pumpAndSettle();

      expect(find.text('Pelayaran baru · belum sinkron'), findsNothing);
      expect(find.text('PLY-2026-099'), findsOneWidget);
    },
  );
}
