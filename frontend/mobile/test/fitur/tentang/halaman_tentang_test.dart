import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/tentang/halaman_tentang.dart';
import 'package:ui_kit/ui_kit.dart';

class _SesiPalsu extends SesiNotifier {
  int jumlahKeluar = 0;
  Completer<void>? tahan;

  @override
  Sesi? build() => null;

  @override
  Future<void> keluar({String? idPengguna, String? token}) async {
    jumlahKeluar++;
    await tahan?.future;
  }
}

void main() {
  Future<_SesiPalsu> buka(
    WidgetTester tester, {
    Peran peran = Peran.nelayan,
    int? jumlahAntrean,
    IsiSinkron? isiSinkron,
    Stream<IsiSinkron>? aliranSinkron,
    Completer<void>? tahanKeluar,
  }) async {
    final sesi = _SesiPalsu()..tahan = tahanKeluar;
    final aliran =
        aliranSinkron ?? (isiSinkron == null ? null : Stream.value(isiSinkron));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sesiProvider.overrideWith(() => sesi),
          if (aliran != null) isiSinkronProvider.overrideWith((_) => aliran),
        ],
        child: MaterialApp(
          theme: temaTerang(),
          home: HalamanTentang(peran: peran, jumlahAntrean: jumlahAntrean),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return sesi;
  }

  testWidgets('menampilkan empat butir D05 dan versi', (tester) async {
    await buka(tester, jumlahAntrean: 0);
    for (final butir in [
      'bukan pelacak GPS',
      'tidak mendeteksi darurat',
      'tidak menjamin keselamatan',
      'bukan pengganti logbook atau pelaporan resmi',
    ]) {
      expect(find.textContaining(butir), findsOneWidget);
    }
    expect(find.text('Versi 1.0.0'), findsOneWidget);
  });

  testWidgets('keluar tanpa antrean langsung memanggil keluar', (tester) async {
    final sesi = await buka(tester, jumlahAntrean: 0);
    await tester.tap(find.widgetWithText(Tombol, 'Keluar'));
    await tester.pumpAndSettle();
    expect(find.byType(DialogKonfirmasi), findsNothing);
    expect(sesi.jumlahKeluar, 1);
  });

  testWidgets('pengelola langsung keluar tanpa peringatan', (tester) async {
    final sesi = await buka(tester, peran: Peran.pengelola, jumlahAntrean: 3);
    await tester.tap(find.widgetWithText(Tombol, 'Keluar'));
    await tester.pumpAndSettle();
    expect(find.byType(DialogKonfirmasi), findsNothing);
    expect(sesi.jumlahKeluar, 1);
  });

  testWidgets('nelayan dengan antrean diberi peringatan dan bisa batal', (
    tester,
  ) async {
    final sesi = await buka(
      tester,
      isiSinkron: (
        belumTerkirim: {EntitasSinkron.pelayaran: 3},
        perluDiperbaiki: const [],
        bisaDibuang: const {},
      ),
    );
    await tester.tap(find.widgetWithText(Tombol, 'Keluar'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Masih ada 3 data belum terkirim. '
        'Keluar sekarang dapat menunda pengiriman.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(Tombol, 'Kembali'));
    await tester.pumpAndSettle();
    expect(sesi.jumlahKeluar, 0);

    await tester.tap(find.widgetWithText(Tombol, 'Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(DialogKonfirmasi),
        matching: find.widgetWithText(Tombol, 'Keluar'),
      ),
    );
    await tester.pumpAndSettle();
    expect(sesi.jumlahKeluar, 1);
  });

  for (final (nama, aliran) in [
    ('loading', () => const Stream<IsiSinkron>.empty()),
    ('galat', () => Stream<IsiSinkron>.error('gagal')),
  ]) {
    testWidgets('nelayan saat antrean $nama tetap diberi peringatan', (
      tester,
    ) async {
      final sesi = await buka(tester, aliranSinkron: aliran());
      await tester.tap(find.widgetWithText(Tombol, 'Keluar'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Jumlah data belum terkirim belum bisa diperiksa. '
          'Keluar sekarang dapat menunda pengiriman.',
        ),
        findsOneWidget,
      );
      expect(sesi.jumlahKeluar, 0);
    });
  }

  testWidgets('ketuk Keluar dua kali hanya satu dialog dan satu keluar', (
    tester,
  ) async {
    await buka(tester, jumlahAntrean: 2);
    final tombol = find.widgetWithText(Tombol, 'Keluar');
    await tester.tap(tombol);
    await tester.tap(tombol, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(DialogKonfirmasi), findsOneWidget);
    await tester.tap(find.widgetWithText(Tombol, 'Kembali'));
    await tester.pumpAndSettle();

    final tahan = Completer<void>();
    final sesi = await buka(tester, jumlahAntrean: 0, tahanKeluar: tahan);
    await tester.tap(tombol);
    await tester.tap(tombol);
    await tester.pump();
    expect(sesi.jumlahKeluar, 1);
    tahan.complete();
    await tester.pumpAndSettle();
  });
}
