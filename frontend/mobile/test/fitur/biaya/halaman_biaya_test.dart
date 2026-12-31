import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/biaya/halaman_biaya.dart';
import 'package:nelayanku/fitur/perbekalan/perbekalan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../perbekalan/bantuan_perbekalan.dart'
    show LayananPerbekalanPalsu, idPembelian, isiKosong;
import 'bantuan_biaya.dart';

void main() {
  late LayananBiayaPalsu layanan;
  late LayananPerbekalanPalsu perbekalan;
  late List<String> aksi;

  setUp(() {
    layanan = LayananBiayaPalsu();
    perbekalan = LayananPerbekalanPalsu();
    aksi = [];
  });

  Future<void> buka(
    WidgetTester tester, {
    Size layar = const Size(390, 844),
    double skalaHuruf = 1,
  }) => bukaLayar(
    tester,
    layanan,
    HalamanBiaya(
      onKembali: () => aksi.add('kembali'),
      onCatat: () => aksi.add('catat'),
      onBuka: (id) => aksi.add(id),
      onBukaPembelian: (id) => aksi.add('pembelian $id'),
    ),
    perbekalan: perbekalan,
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  testWidgets('uji 2: biaya umum terpisah dan tidak ikut total', (
    tester,
  ) async {
    await buka(tester);

    expect(find.text('Rp20.500.000'), findsOneWidget);
    expect(find.text('Total biaya operasional PLY-2026-014'), findsOneWidget);
    expect(find.text('14 Jul 2026 · Bahan bakar'), findsOneWidget);
    expect(find.text('Rp18.500.000'), findsOneWidget);

    final umum = find.text('Biaya umum · belum dialokasikan');
    expect(
      tester.getTopLeft(find.text('Perpanjangan izin kapal')).dy,
      greaterThan(tester.getTopLeft(umum).dy),
    );
    expect(
      tester.getTopLeft(find.text('Isi solar di Benoa')).dy,
      lessThan(tester.getTopLeft(umum).dy),
    );
    expect(find.text('Biaya pelayaran sebelumnya'), findsNothing);
  });

  testWidgets('pembelian dibuka di formulirnya sendiri', (tester) async {
    await buka(tester);
    await tekan(tester, find.text('Isi solar di Benoa'));
    await tekan(tester, find.text('Beli Es balok 30 balok'));
    await tester.tap(find.byTooltip('Catat biaya'));
    await tester.tap(find.byTooltip('Kembali'));

    expect(aksi, [idSolar, 'pembelian $idPembelian', 'catat', 'kembali']);
  });

  testWidgets('ikut berubah setelah pembelian dihapus', (tester) async {
    await buka(tester);
    final wadah = ProviderScope.containerOf(
      tester.element(find.byType(HalamanBiaya)),
    );
    await tester.runAsync(() => perbekalan.hapusPembelian(idPembelian));
    wadah.invalidate(isiPerbekalanProvider);
    await tester.pumpAndSettle();

    expect(find.text('Beli Es balok 30 balok'), findsNothing);
    expect(find.text('Rp19.750.000'), findsOneWidget);
  });

  testWidgets('biaya pelayaran sebelumnya menyebut kodenya', (tester) async {
    layanan = LayananBiayaPalsu(
      isi: (
        catatan: [buatBiaya('a', pelayaran: pelayaranDitutup)],
        pelayaranAktif: null,
      ),
    );
    perbekalan = LayananPerbekalanPalsu(isi: isiKosong);
    await buka(tester);

    expect(find.text('Biaya pelayaran sebelumnya'), findsOneWidget);
    // Tanpa keterangan, judulnya memakai kategori.
    expect(find.text('Pelabuhan'), findsOneWidget);
    expect(find.text('20 Des 2026 · PLY-2026-013'), findsOneWidget);
    expect(find.byType(KartuAngka), findsNothing);
  });

  testWidgets('belum ada biaya', (tester) async {
    layanan = LayananBiayaPalsu(isi: (catatan: const [], pelayaranAktif: null));
    perbekalan = LayananPerbekalanPalsu(isi: isiKosong);
    await buka(tester);

    expect(find.text('Belum ada biaya'), findsOneWidget);
    await tester.tap(find.byTooltip('Catat biaya'));
    expect(aksi, ['catat']);
  });

  testWidgets('gagal dimuat bisa dicoba lagi', (tester) async {
    layanan.galat = const FormatException('berkas rusak');
    await buka(tester);
    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);

    layanan.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Isi solar di Benoa'), findsOneWidget);
  });

  testWidgets('pembelian yang gagal dimuat juga bisa dicoba lagi', (
    tester,
  ) async {
    perbekalan.galat = const FormatException('berkas rusak');
    await buka(tester);
    // Totalnya akan salah bila pembeliannya diam-diam dilewati.
    expect(find.byType(KartuAngka), findsNothing);

    perbekalan.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Rp20.500.000'), findsOneWidget);
  });

  testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
    await buka(tester, layar: const Size(360, 640), skalaHuruf: 2);
    expect(tester.takeException(), isNull);
  });
}
