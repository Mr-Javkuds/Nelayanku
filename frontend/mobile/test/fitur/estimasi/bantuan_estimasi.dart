import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/estimasi/estimasi.dart';
import 'package:nelayanku/fitur/estimasi/layanan_estimasi_tiruan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../pantauan/bantuan_pantauan.dart';

export '../pantauan/bantuan_pantauan.dart'
    show LayananPantauanPalsu, buatDetail, idBerlayar, idSelesai, sekarang;

/// Data tiruan yang mencatat isian terakhir dan bisa digagalkan.
class LayananEstimasiPalsu extends LayananEstimasiTiruan {
  LayananEstimasiPalsu(super.pantauan) : super(rilis: false);

  Exception? galat;
  final List<IsianEstimasi> diterima = [];

  @override
  Future<bool> perbarui(String idPelayaran, IsianEstimasi isian) async {
    diterima.add(isian);
    final galat = this.galat;
    if (galat != null) throw galat;
    return super.perbarui(idPelayaran, isian);
  }
}

/// Menunggu semua data selesai dimuat. Datanya dimuat berurutan, dan jeda di
/// antaranya tidak menjadwalkan frame.
Future<void> tungguMuat(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 1));
  }
  await tester.pumpAndSettle();
}

Future<void> tekan(WidgetTester tester, Finder tombol) async {
  await tester.ensureVisible(tombol);
  await tester.pumpAndSettle();
  await tester.tap(tombol);
  await tungguMuat(tester);
}

/// Memilih waktu yang ditawarkan kalender dan jam apa adanya.
Future<void> pilihEstimasi(WidgetTester tester) async {
  await tekan(tester, find.text('Pilih tanggal dan jam'));
  await tekan(tester, find.text('Pilih'));
  await tekan(tester, find.text('Pilih'));
}

/// Membuka [halaman] di layar HP dengan layanan palsu.
Future<void> bukaEstimasi(
  WidgetTester tester,
  Widget halaman, {
  required LayananPantauanPalsu pantauan,
  LayananEstimasi? estimasi,
  bool terhubung = true,
  Size layar = const Size(390, 844),
  double skalaHuruf = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = layar;
  tester.platformDispatcher.textScaleFactorTestValue = skalaHuruf;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        layananPantauanProvider.overrideWithValue(pantauan),
        layananEstimasiProvider.overrideWithValue(
          estimasi ?? LayananEstimasiPalsu(pantauan),
        ),
        adaKoneksiProvider.overrideWithValue(terhubung),
        sekarangProvider.overrideWithValue(() => sekarang),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaTerang(),
        // Halaman asal, tempat kembali setelah tersimpan.
        home: const Scaffold(),
      ),
    ),
  );
  unawaited(
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => halaman)),
  );
  await tungguMuat(tester);
}
