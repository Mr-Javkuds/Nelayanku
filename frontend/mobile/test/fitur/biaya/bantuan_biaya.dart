import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/biaya/biaya.dart';
import 'package:nelayanku/fitur/biaya/layanan_biaya_tiruan.dart';
import 'package:nelayanku/fitur/perbekalan/perbekalan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../perbekalan/bantuan_perbekalan.dart' show LayananPerbekalanPalsu;

const idSolar = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f5001';

const PelayaranCatatan pelayaranDitutup = (
  idLokal: 'p1',
  kode: 'PLY-2026-013',
  ditutup: true,
);

/// Data tiruan tanpa jeda yang bisa ditahan dan digagalkan.
class LayananBiayaPalsu extends LayananBiayaTiruan {
  LayananBiayaPalsu({super.isi}) : super(jeda: Duration.zero, rilis: false);

  /// Isi untuk menggagalkan pemuatan.
  Exception? galat;

  /// Isi untuk menahan penyimpanan sampai diselesaikan tes.
  Future<void>? tunggu;

  /// Isi untuk menggagalkan penyimpanan.
  Object? galatSimpan;

  @override
  Future<IsiBiaya> muat() async {
    final galat = this.galat;
    if (galat != null) throw galat;
    return super.muat();
  }

  @override
  Future<void> catat(IsianBiaya isian) async {
    await tunggu;
    final galat = galatSimpan;
    if (galat != null) throw galat;
    return super.catat(isian);
  }
}

CatatanBiaya buatBiaya(
  String idLokal, {
  KategoriBiaya kategori = KategoriBiaya.pelabuhan,
  DateTime? tanggal,
  int jumlah = 100000,
  String? keterangan,
  PelayaranCatatan? pelayaran,
}) => (
  idLokal: idLokal,
  isian: (
    kategori: kategori,
    tanggal: tanggal ?? DateTime(2026, 12, 20),
    jumlah: jumlah,
    keterangan: keterangan,
    pelayaran: pelayaran,
  ),
  pembelian: false,
);

/// Isi terakhir di [layanan], dibaca di luar waktu tiruan `testWidgets`.
Future<List<CatatanBiaya>> bacaCatatan(
  WidgetTester tester,
  LayananBiaya layanan,
) async => (await tester.runAsync(layanan.muat))!.catatan;

/// Kolom isian dengan [label] tertentu, tanpa bintang.
Finder kolom(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) =>
        (widget is IsianTeks && widget.label == label) ||
        (widget is IsianAngka && widget.label == label),
  ),
  matching: find.byType(TextField),
);

/// Memilih [pilihan] di kolom pilihan yang sekarang bertuliskan [sekarang].
Future<void> pilih(WidgetTester tester, String sekarang, String pilihan) async {
  await tekan(
    tester,
    find.ancestor(
      of: find.text(sekarang),
      matching: find.byType(InputDecorator),
    ),
  );
  await tester.tap(find.text(pilihan).last);
  await tester.pumpAndSettle();
}

Future<void> tekan(WidgetTester tester, Finder tombol) async {
  await tester.ensureVisible(tombol);
  await tester.pumpAndSettle();
  await tester.tap(tombol);
  await tester.pumpAndSettle();
}

/// Membuka [halaman] di layar HP dengan [layanan] palsu.
Future<void> bukaLayar(
  WidgetTester tester,
  LayananBiaya layanan,
  Widget halaman, {
  LayananPerbekalan? perbekalan,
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
        layananBiayaProvider.overrideWithValue(layanan),
        layananPerbekalanProvider.overrideWithValue(
          perbekalan ?? LayananPerbekalanPalsu(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaTerang(),
        home: halaman,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
