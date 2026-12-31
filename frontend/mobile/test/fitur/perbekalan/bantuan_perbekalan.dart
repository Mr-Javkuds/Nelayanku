import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/perbekalan/layanan_perbekalan_tiruan.dart';
import 'package:nelayanku/fitur/perbekalan/perbekalan.dart';
import 'package:ui_kit/ui_kit.dart';

const idSolar = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f1001';
const idEsBalok = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f1002';
const idPembelian = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f3001';

const IsiPerbekalan isiKosong = (item: [], pembelian: [], pelayaranAktif: null);

/// Data tiruan tanpa jeda yang bisa digagalkan.
class LayananPerbekalanPalsu extends LayananPerbekalanTiruan {
  LayananPerbekalanPalsu({super.isi})
    : super(jeda: Duration.zero, rilis: false);

  /// Isi untuk menggagalkan pemuatan.
  Exception? galat;

  /// Isi untuk menahan penyimpanan sampai diselesaikan tes.
  Future<void>? tunggu;

  /// Isi untuk menggagalkan penyimpanan.
  Object? galatSimpan;
  int jumlahTambah = 0;

  Future<void> _tahan() async {
    await tunggu;
    final galat = galatSimpan;
    if (galat != null) throw galat;
  }

  @override
  Future<IsiPerbekalan> muat() async {
    final galat = this.galat;
    if (galat != null) throw galat;
    return super.muat();
  }

  @override
  Future<void> tambahItem(IsianItem isian, {required int stokAwalX100}) async {
    jumlahTambah++;
    await _tahan();
    return super.tambahItem(isian, stokAwalX100: stokAwalX100);
  }

  @override
  Future<void> sesuaikanStok(
    String idLokal, {
    required int stokBaruX100,
    required String alasan,
  }) async {
    await _tahan();
    return super.sesuaikanStok(
      idLokal,
      stokBaruX100: stokBaruX100,
      alasan: alasan,
    );
  }

  @override
  Future<void> catatPembelian(IsianPembelian isian) async {
    await _tahan();
    return super.catatPembelian(isian);
  }
}

ItemPerbekalan buatItem({
  String id = idSolar,
  String nama = 'Solar',
  int stokX100 = 5000,
  int minimumX100 = 0,
}) => (
  idLokal: id,
  isian: (
    nama: nama,
    kategori: 'BBM',
    satuan: 'liter',
    minimumX100: minimumX100,
  ),
  stokX100: stokX100,
  diubahOleh: null,
  diubahPada: null,
);

IsianPembelian buatIsian({
  String idItem = idSolar,
  int kuantitasX100 = 10000,
  int hargaSatuan = 10000,
  PelayaranPembelian? pelayaran,
}) => (
  idItem: idItem,
  pemasok: null,
  kuantitasX100: kuantitasX100,
  hargaSatuan: hargaSatuan,
  tanggal: DateTime(2026, 12, 20),
  pelayaran: pelayaran,
);

/// Memajukan waktu sedikit demi sedikit. Untuk layar yang tombolnya masih
/// memuat, karena `pumpAndSettle` tidak akan pernah selesai.
Future<void> majukan(WidgetTester tester, {int kali = 10}) async {
  for (var i = 0; i < kali; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Isi terakhir di [layanan], dibaca di luar waktu tiruan `testWidgets`.
Future<IsiPerbekalan> bacaIsi(
  WidgetTester tester,
  LayananPerbekalan layanan,
) async => (await tester.runAsync(layanan.muat))!;

/// Kolom isian dengan [label] tertentu, tanpa bintang.
Finder kolom(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) =>
        (widget is IsianTeks && widget.label == label) ||
        (widget is IsianAngka && widget.label == label),
  ),
  matching: find.byType(TextField),
);

Future<void> pilih(WidgetTester tester, String label, String nilai) async {
  final pilihan = find.byWidgetPredicate(
    (widget) => widget is IsianPilihan<String> && widget.label == label,
  );
  await tester.ensureVisible(pilihan);
  await tester.tap(
    find.descendant(
      of: pilihan,
      matching: find.byType(DropdownButtonFormField<String>),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(nilai).last);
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
  LayananPerbekalan layanan,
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
      overrides: [layananPerbekalanProvider.overrideWithValue(layanan)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaTerang(),
        home: halaman,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
