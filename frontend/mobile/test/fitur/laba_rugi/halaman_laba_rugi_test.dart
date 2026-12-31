import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/biaya/biaya.dart';
import 'package:nelayanku/fitur/laba_rugi/halaman_laba_rugi.dart';
import 'package:nelayanku/fitur/laba_rugi/laba_rugi.dart';
import 'package:nelayanku/fitur/laba_rugi/layanan_laba_rugi_tiruan.dart';
import 'package:nelayanku/fitur/perawatan/perawatan.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_laba_rugi.dart';

/// Nomor uji mengikuti SRS-F11 dan SRS-F07.
void main() {
  late LayananBiayaPalsu biaya;
  late LayananPerawatanPalsu perawatan;

  setUp(() {
    biaya = LayananBiayaPalsu();
    perawatan = LayananPerawatanPalsu();
  });

  Future<void> buka(
    WidgetTester tester, {
    PenjualanPelayaran? penjualan,
    String id = LayananLabaRugiTiruan.idContoh,
    VoidCallback? onKembali,
    Size layar = const Size(390, 844),
    double skalaHuruf = 1,
  }) => bukaLabaRugi(
    tester,
    HalamanLabaRugi(id: id, onKembali: onKembali ?? () {}),
    penjualan: penjualan,
    biaya: biaya,
    perawatan: perawatan,
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  testWidgets('uji 1 dan 2: dihitung dari catatan pelayaran ini', (
    tester,
  ) async {
    var kembali = 0;
    await buka(tester, onKembali: () => kembali++);

    expect(find.text('Pelayaran PLY-2026-014'), findsOneWidget);
    expect(find.text('Rp53.000.000'), findsOneWidget);
    expect(
      find.text('Pendapatan Rp53.000.000 − Biaya Rp23.250.000'),
      findsOneWidget,
    );
    // Solar, retribusi, dan pembelian es balok.
    expect(find.text('−Rp20.500.000'), findsOneWidget);
    // Hasilnya tampil di atas dan di baris terakhir rincian.
    expect(find.text('Rp29.750.000'), findsNWidgets(2));
    expect(
      find.text(
        'Biaya umum belum dialokasikan: Rp3.200.000 '
        '(tidak masuk perhitungan ini).',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Kembali'));
    expect(kembali, 1);
  });

  testWidgets('SRS-F07 uji 3: biaya perawatan bertaut masuk rekap', (
    tester,
  ) async {
    await buka(tester);
    expect(find.text('Biaya perawatan'), findsOneWidget);
    expect(find.text('−Rp2.750.000'), findsOneWidget);
  });

  testWidgets('uji 3: sementara selama belum ditutup', (tester) async {
    await buka(tester);
    expect(find.widgetWithText(ChipLabel, 'sementara'), findsOneWidget);
    expect(find.text('Laba sementara'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await buka(
      tester,
      penjualan: buatPenjualan(status: StatusPelayaran.selesai),
    );
    expect(find.widgetWithText(ChipLabel, 'final'), findsOneWidget);
    expect(find.text('Laba pelayaran ini'), findsOneWidget);
    expect(
      find.text('Pelayaran sudah ditutup. Angka ini final.'),
      findsOneWidget,
    );
  });

  testWidgets('rugi ditulis dengan kata dan tanda minus', (tester) async {
    await buka(tester, penjualan: buatPenjualan(penjualan: const []));

    expect(find.text('Rugi sementara'), findsOneWidget);
    expect(find.text('Rugi'), findsOneWidget);
    expect(find.text('−Rp23.250.000'), findsNWidgets(2));
    expect(find.textContaining('Laba'), findsNothing);
  });

  testWidgets('penjualan yang totalnya tidak cocok ditandai', (tester) async {
    await buka(tester);
    expect(find.textContaining('Data perlu dicek'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await buka(
      tester,
      penjualan: buatPenjualan(
        penjualan: const [
          (jumlahX100: 250000, hargaPerKg: 20000, total: 40000000),
        ],
      ),
    );
    expect(find.textContaining('Data perlu dicek'), findsOneWidget);
    expect(find.text('Rp50.000.000'), findsOneWidget);
  });

  testWidgets('dibatalkan juga final, dan belum tersinkron', (tester) async {
    await buka(
      tester,
      penjualan: (
        kode: null,
        status: StatusPelayaran.dibatalkan,
        penjualan: const [],
      ),
    );
    expect(find.text('Pelayaran baru · belum sinkron'), findsOneWidget);
    expect(find.widgetWithText(ChipLabel, 'dibatalkan'), findsOneWidget);
    expect(find.text('Rugi pelayaran ini'), findsOneWidget);
    expect(find.text('Pelayaran dibatalkan. Angka ini final.'), findsOneWidget);
    expect(find.textContaining('sementara'), findsNothing);
  });

  testWidgets('dihitung ulang setelah biaya dan perawatan berubah', (
    tester,
  ) async {
    await buka(tester);
    final wadah = ProviderScope.containerOf(
      tester.element(find.byType(HalamanLabaRugi)),
    );

    await tester.runAsync(() => biaya.hapus(idSolar));
    wadah.invalidate(isiBiayaProvider);
    await tungguMuat(tester);
    expect(find.text('Rp48.250.000'), findsNWidgets(2));

    await tester.runAsync(() => perawatan.hapus(idImpeller));
    wadah.invalidate(isiPerawatanProvider);
    await tungguMuat(tester);
    expect(find.text('Rp51.000.000'), findsNWidgets(2));
  });

  testWidgets('gagal memuat catatan: tidak menampilkan angka yang salah', (
    tester,
  ) async {
    const rusak = FormatException('berkas rusak');
    biaya.galat = rusak;
    perawatan.galat = rusak;
    await buka(tester);
    expect(find.textContaining('Laba'), findsNothing);
    expect(find.byType(KartuRekap), findsNothing);

    // Biaya sudah terbaca, tetapi perawatannya belum.
    biaya.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tungguMuat(tester);
    expect(find.byType(KartuRekap), findsNothing);

    perawatan.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tungguMuat(tester);
    expect(find.text('Rp29.750.000'), findsNWidgets(2));
  });

  testWidgets('pelayaran yang tidak ada', (tester) async {
    await buka(tester, id: 'tidak-ada');
    expect(find.text('Data tidak ditemukan.'), findsOneWidget);
  });

  testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
    await buka(tester, layar: const Size(360, 640), skalaHuruf: 2);
    expect(tester.takeException(), isNull);
  });

  test('ditolak di build rilis', () async {
    final layanan = LayananLabaRugiTiruan(jeda: Duration.zero, rilis: true);
    await expectLater(
      layanan.muat(LayananLabaRugiTiruan.idContoh),
      throwsA(isA<GalatCatatan>()),
    );
  });
}
