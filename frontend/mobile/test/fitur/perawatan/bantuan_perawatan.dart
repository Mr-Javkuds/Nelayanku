import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/perawatan/layanan_perawatan_tiruan.dart';
import 'package:nelayanku/fitur/perawatan/perawatan.dart';
import 'package:ui_kit/ui_kit.dart';

const idServis = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f4001';
const idImpeller = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f4002';

const PelayaranCatatan pelayaranDitutup = (
  idLokal: 'p1',
  kode: 'PLY-2026-013',
  ditutup: true,
);

/// Data tiruan tanpa jeda yang bisa ditahan dan digagalkan.
class LayananPerawatanPalsu extends LayananPerawatanTiruan {
  LayananPerawatanPalsu({super.isi}) : super(jeda: Duration.zero, rilis: false);

  /// Isi untuk menggagalkan pemuatan.
  Exception? galat;

  /// Isi untuk menahan penyimpanan sampai diselesaikan tes.
  Future<void>? tunggu;

  /// Isi untuk menggagalkan penyimpanan.
  Object? galatSimpan;

  @override
  Future<IsiPerawatan> muat() async {
    final galat = this.galat;
    if (galat != null) throw galat;
    return super.muat();
  }

  @override
  Future<void> catat(IsianPerawatan isian) async {
    await tunggu;
    final galat = galatSimpan;
    if (galat != null) throw galat;
    return super.catat(isian);
  }
}

IsianPerawatan buatIsian({
  String deskripsi = 'Ganti oli',
  DateTime? tanggal,
  int biaya = 0,
  StatusPerawatan status = StatusPerawatan.terjadwal,
  DateTime? jadwalBerikutnya,
  PelayaranCatatan? pelayaran,
}) => (
  jenis: JenisPerawatan.rutin,
  tanggal: tanggal ?? DateTime(2026, 12, 20),
  deskripsi: deskripsi,
  biaya: biaya,
  status: status,
  jadwalBerikutnya: jadwalBerikutnya,
  pelayaran: pelayaran,
);

/// Isi terakhir di [layanan], dibaca di luar waktu tiruan `testWidgets`.
Future<List<CatatanPerawatan>> bacaCatatan(
  WidgetTester tester,
  LayananPerawatan layanan,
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

/// Memilih hari yang sudah tertandai di kalender kolom [label].
Future<void> pilihTanggal(WidgetTester tester, String label) async {
  await tekan(
    tester,
    find.descendant(
      of: find.byWidgetPredicate(
        (widget) => widget is IsianTanggal && widget.label == label,
      ),
      matching: find.byType(InputDecorator),
    ),
  );
  await tester.tap(find.text('Pilih'));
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
  LayananPerawatan layanan,
  Widget halaman, {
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
      overrides: [layananPerawatanProvider.overrideWithValue(layanan)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaTerang(),
        home: halaman,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
