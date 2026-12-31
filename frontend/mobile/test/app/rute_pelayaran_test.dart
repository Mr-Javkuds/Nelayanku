import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/fitur/pelayaran/dialog_mulai_berlayar.dart';
import 'package:ui_kit/ui_kit.dart';

import '../fitur/pelayaran/bantuan_pelayaran.dart';

void main() {
  /// Membuka aplikasi sebagai [peran], lalu membuka [alamat].
  Future<ProviderContainer> buka(
    WidgetTester tester,
    Peran peran,
    String alamat,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final wadah = buatWadah();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(peran);
    wadah.read(ruterProvider).go(alamat);
    await tester.pumpAndSettle();
    return wadah;
  }

  Future<void> tekan(WidgetTester tester, Finder tombol) async {
    await tester.ensureVisible(tombol);
    await tester.pumpAndSettle();
    await tester.tap(tombol);
    await tester.pumpAndSettle();
  }

  Finder judul(String teks) => find.widgetWithText(BarAtas, teks);

  testWidgets('dari tab Pelayaran sampai Selesai', (tester) async {
    final wadah = await buka(tester, Peran.nelayan, '/nelayan/beranda');
    await tekan(tester, find.text('Pelayaran'));

    // Buka pelayaran, lalu kembali ke daftar.
    await tekan(tester, find.text('Buka pelayaran'));
    final kolom = tester.widgetList<IsianTanggal>(find.byType(IsianTanggal));
    kolom.first.onPilih(DateTime(2027, 1, 5));
    kolom.last.onPilih(DateTime(2027, 6, 30, 12));
    await tekan(tester, find.widgetWithText(Tombol, 'Buka pelayaran'));
    expect(judul('Pelayaran'), findsOneWidget);

    // Tunggu pesan singkat hilang supaya tidak menutupi tombol.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Kartu membuka detail, lalu semua item checklist ditandai siap.
    await tekan(tester, find.text('Pelayaran baru (belum sinkron)'));
    expect(find.byType(LencanaSinkron), findsOneWidget);
    await tekan(tester, find.text('Buka checklist'));
    final siap = find.text('Siap');
    final jumlah = siap.evaluate().length;
    expect(jumlah, greaterThan(0));
    for (var i = 0; i < jumlah; i++) {
      await tekan(tester, siap.at(i));
    }
    expect(find.text('Semua item siap atau dikecualikan.'), findsOneWidget);
    await tekan(tester, find.byTooltip('Kembali'));

    // Mulai berlayar dengan waktu bawaan, yaitu sekarang.
    final mulai = find.widgetWithText(Tombol, 'Mulai berlayar');
    await tekan(tester, mulai);
    await tekan(
      tester,
      find.descendant(of: find.byType(DialogMulaiBerlayar), matching: mulai),
    );
    expect(find.text('Berlayar'), findsOneWidget);

    // Tutup pelayaran dari detail, lalu kembali ke detail yang hanya-baca.
    final tutup = find.widgetWithText(Tombol, 'Tutup pelayaran');
    await tekan(tester, tutup);
    expect(judul('Tutup pelayaran'), findsOneWidget);
    tester
        .widget<IsianTanggal>(find.byType(IsianTanggal))
        .onPilih(DateTime.now());
    await tekan(tester, tutup);
    await tekan(
      tester,
      find.descendant(of: find.byType(DialogKonfirmasi), matching: tutup),
    );
    expect(
      find.text('Pelayaran sudah Selesai dan hanya dapat dibaca.'),
      findsOneWidget,
    );
    expect(tutup, findsNothing);

    await tekan(tester, find.byTooltip('Kembali'));
    expect(judul('Pelayaran'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
    await tutupLayar(tester, wadah);
  });

  testWidgets('Pengelola tidak bisa membuka layar pelayaran', (tester) async {
    for (final alamat in ['', '/buka', '/p1', '/p1/checklist', '/p1/tutup']) {
      final wadah = await buka(
        tester,
        Peran.pengelola,
        '/nelayan/pelayaran$alamat',
      );
      expect(
        wadah.read(ruterProvider).state.uri.path,
        '/pengelola/beranda',
        reason: alamat,
      );
      await tutupLayar(tester, wadah);
    }
  });
}
