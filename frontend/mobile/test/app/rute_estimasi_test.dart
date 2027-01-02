import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/tabel_pelayaran.dart' show JenisRiwayat;
import 'package:ui_kit/ui_kit.dart';

import '../fitur/pelayaran/bantuan_pelayaran.dart';

void main() {
  Future<ProviderContainer> buka(
    WidgetTester tester,
    String alamat, {
    Peran peran = Peran.nelayan,
    String status = 'Berlayar',
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.reset);
    final wadah = buatWadah();
    final db = wadah.read(databaseLokalProvider);
    final sekarang = DateTime.now();
    final berangkat = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day,
    ).subtract(const Duration(days: 5));
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p1',
            idKapal: 'kapal-1',
            status: status,
            tglRencanaBerangkat: berangkat.toIso8601String().substring(0, 10),
            waktuBerangkat: Value(berangkat.toUtc()),
            estimasiPulang: berangkat.add(const Duration(days: 15)).toUtc(),
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(peran);
    wadah.read(ruterProvider).go(alamat);
    await tester.pumpAndSettle();
    return wadah;
  }

  testWidgets('estimasi dibuka dari detail, simpan, dan tolak alasan kosong', (
    tester,
  ) async {
    final wadah = await buka(tester, '/nelayan/pelayaran/p1');
    final db = wadah.read(databaseLokalProvider);

    await tester.tap(find.widgetWithText(Tombol, 'Perbarui estimasi'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(BarAtas, 'Perbarui estimasi'), findsOneWidget);
    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsNothing);
    expect(find.text('Belum ada riwayat estimasi'), findsOneWidget);

    await tester.tap(find.widgetWithText(Tombol, 'Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Estimasi pulang wajib diisi.'), findsOneWidget);
    expect(find.text('Alasan perubahan wajib diisi.'), findsOneWidget);
    expect(await db.ambilAntreanMenunggu(), isEmpty);

    tester
        .widget<IsianTanggal>(find.byType(IsianTanggal))
        .onPilih(DateTime.now().add(const Duration(days: 10)));
    await tester.enterText(find.byType(TextField), 'Cuaca buruk');
    await tester.tap(find.widgetWithText(Tombol, 'Simpan'));
    await tester.pumpAndSettle();
    expect(await db.ambilAntreanMenunggu(), hasLength(1));
    expect(find.widgetWithText(BarAtas, 'Perbarui estimasi'), findsNothing);
    await tutupLayar(tester, wadah);
  });

  testWidgets('riwayat estimasi lokal tampil dan bertambah tanpa override', (
    tester,
  ) async {
    final wadah = await buka(tester, '/nelayan/pelayaran/p1/estimasi');
    final db = wadah.read(databaseLokalProvider);
    // Baris STATUS tidak boleh ikut tampil di riwayat estimasi.
    await db
        .into(db.riwayat)
        .insert(
          RiwayatCompanion.insert(
            idLokal: 'riw-status',
            idLokalPelayaran: 'p1',
            jenis: JenisRiwayat.status,
            nilaiBaru: 'Berlayar',
            alasan: const Value('Alasan status'),
            waktuPerubahan: DateTime.utc(2026, 12, 1),
            namaPelaku: 'Sutrisno',
            peranPelaku: 'NELAYAN',
            sumber: 'offline',
          ),
        );
    await tester.pumpAndSettle();
    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsNothing);
    expect(find.text('Belum ada riwayat estimasi'), findsOneWidget);
    expect(find.text('Alasan status'), findsNothing);

    final estimasiBaru = DateTime.now().add(const Duration(days: 10));
    tester
        .widget<IsianTanggal>(find.byType(IsianTanggal))
        .onPilih(estimasiBaru);
    await tester.enterText(find.byType(TextField), 'Cuaca buruk');
    await tester.tap(find.widgetWithText(Tombol, 'Simpan'));
    await tester.pumpAndSettle();
    wadah.read(ruterProvider).go('/nelayan/pelayaran/p1/estimasi');
    await tester.pumpAndSettle();
    expect(find.text('Cuaca buruk'), findsOneWidget);

    tester
        .widget<IsianTanggal>(find.byType(IsianTanggal))
        .onPilih(estimasiBaru.add(const Duration(days: 5)));
    await tester.enterText(find.byType(TextField), 'Ombak besar');
    await tester.tap(find.widgetWithText(Tombol, 'Simpan'));
    await tester.pumpAndSettle();
    wadah.read(ruterProvider).go('/nelayan/pelayaran/p1/estimasi');
    await tester.pumpAndSettle();
    expect(find.text('Ombak besar'), findsOneWidget);
    expect(find.text('Cuaca buruk'), findsOneWidget);
    expect(
      (await db.select(db.riwayat).get()).where(
        (r) => r.jenis == JenisRiwayat.estimasi,
      ),
      hasLength(2),
    );
    await tutupLayar(tester, wadah);
  });

  testWidgets('persinggahan tersimpan menawarkan perbarui estimasi', (
    tester,
  ) async {
    final wadah = await buka(tester, '/nelayan/pelayaran/p1/persinggahan');
    await tester.tap(find.byTooltip('Catat persinggahan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Pelabuhan Ambon');
    final sekarang = DateTime.now();
    final tiba = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day,
    ).subtract(const Duration(days: 2));
    tester
        .widgetList<IsianTanggal>(find.byType(IsianTanggal))
        .first
        .onPilih(tiba);
    await tester.tap(find.widgetWithText(Tombol, 'Catat persinggahan'));
    await tester.pumpAndSettle();
    expect(find.text('Perbarui estimasi pulang?'), findsOneWidget);

    await tester.tap(find.text('Perbarui'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(BarAtas, 'Perbarui estimasi'), findsOneWidget);
    await tutupLayar(tester, wadah);
  });

  testWidgets('non-Berlayar dan Pengelola ditolak', (tester) async {
    final w1 = await buka(
      tester,
      '/nelayan/pelayaran/p1/estimasi',
      status: 'Selesai',
    );
    expect(
      find.text('Pelayaran sudah Selesai/Dibatalkan dan hanya dapat dibaca.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(Tombol, 'Simpan'), findsNothing);
    await tutupLayar(tester, w1);

    final w2 = await buka(
      tester,
      '/nelayan/pelayaran/p1/estimasi',
      peran: Peran.pengelola,
    );
    expect(w2.read(ruterProvider).state.uri.path, '/pengelola/beranda');
    await tutupLayar(tester, w2);
  });
}
