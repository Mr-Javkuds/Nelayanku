import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/biaya/biaya.dart';
import 'package:nelayanku/fitur/laba_rugi/laba_rugi.dart';
import 'package:nelayanku/fitur/laba_rugi/layanan_laba_rugi_tiruan.dart';
import 'package:nelayanku/fitur/perawatan/perawatan.dart';
import 'package:nelayanku/fitur/perbekalan/perbekalan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../biaya/bantuan_biaya.dart' show LayananBiayaPalsu;
import '../perawatan/bantuan_perawatan.dart' show LayananPerawatanPalsu;
import '../perbekalan/bantuan_perbekalan.dart' show LayananPerbekalanPalsu;

export '../biaya/bantuan_biaya.dart' show LayananBiayaPalsu, idSolar;
export '../perawatan/bantuan_perawatan.dart'
    show LayananPerawatanPalsu, idImpeller;

/// Penjualan di pelayaran contoh dengan sebagian isinya diganti.
PenjualanPelayaran buatPenjualan({
  StatusPelayaran status = StatusPelayaran.berlayar,
  List<PenjualanDihitung>? penjualan,
}) {
  final contoh = LayananLabaRugiTiruan.contoh.values.single;
  return (
    kode: contoh.kode,
    status: status,
    penjualan: penjualan ?? contoh.penjualan,
  );
}

/// Menunggu semua data selesai dimuat. Datanya dimuat berurutan, dan jeda di
/// antaranya tidak menjadwalkan frame.
Future<void> tungguMuat(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 1));
  }
  await tester.pumpAndSettle();
}

/// Membuka [halaman] di layar HP dengan layanan palsu. [penjualan] menggantikan
/// isi pelayaran contoh.
Future<void> bukaLabaRugi(
  WidgetTester tester,
  Widget halaman, {
  PenjualanPelayaran? penjualan,
  LayananBiaya? biaya,
  LayananPerawatan? perawatan,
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
        layananLabaRugiProvider.overrideWithValue(
          LayananLabaRugiTiruan(
            jeda: Duration.zero,
            rilis: false,
            isi: penjualan == null
                ? null
                : {LayananLabaRugiTiruan.idContoh: penjualan},
          ),
        ),
        layananBiayaProvider.overrideWithValue(biaya ?? LayananBiayaPalsu()),
        layananPerawatanProvider.overrideWithValue(
          perawatan ?? LayananPerawatanPalsu(),
        ),
        layananPerbekalanProvider.overrideWithValue(LayananPerbekalanPalsu()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaTerang(),
        home: halaman,
      ),
    ),
  );
  await tungguMuat(tester);
}
