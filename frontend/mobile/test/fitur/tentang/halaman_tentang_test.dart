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

  @override
  Sesi? build() => null;

  @override
  Future<void> keluar() async => jumlahKeluar++;
}

void main() {
  Future<_SesiPalsu> buka(
    WidgetTester tester, {
    Peran peran = Peran.nelayan,
    int? jumlahAntrean,
    IsiSinkron? isiSinkron,
  }) async {
    final sesi = _SesiPalsu();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sesiProvider.overrideWith(() => sesi),
          if (isiSinkron != null)
            isiSinkronProvider.overrideWith((_) => Stream.value(isiSinkron)),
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
}
