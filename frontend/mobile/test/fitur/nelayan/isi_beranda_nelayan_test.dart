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
    DateTime? estimasiPulang,
    bool tanpaWaktuBerangkat = false,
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
              kode: const Value('PLY-2026-014'),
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
      tinggi: 1400,
    );
    return (dibuka: dibuka, db: db);
  }

  testWidgets('kosong: banner D05 dan tombol Buka pelayaran', (tester) async {
    final hasil = await buka(tester);
    expect(find.byType(BannerBatasFungsi), findsOneWidget);
    expect(find.text('Belum ada pelayaran aktif'), findsOneWidget);
    expect(find.text('Stok ikan'), findsNothing);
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
    expect(find.text('Stok ikan'), findsNothing);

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
    expect(find.text('Stok ikan'), findsOneWidget);
    expect(find.text('+ Tangkapan'), findsOneWidget);
    expect(find.text('+ Penjualan'), findsOneWidget);
    expect(find.text('+ Persinggahan'), findsOneWidget);
    expect(find.text('+ Biaya'), findsOneWidget);

    await tester.tap(find.text('Perbarui estimasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat rincian'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Persinggahan'));
    await tester.pumpAndSettle();
    expect(hasil.dibuka, [
      '/nelayan/pelayaran/p1/estimasi',
      '/nelayan/laba-rugi/p1',
      '/nelayan/pelayaran/p1/persinggahan',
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
  });
}
