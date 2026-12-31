import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/perbekalan/halaman_perbekalan.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_perbekalan.dart';

void main() {
  late LayananPerbekalanPalsu layanan;
  late List<String> aksi;

  setUp(() {
    layanan = LayananPerbekalanPalsu();
    aksi = [];
  });

  Future<void> buka(
    WidgetTester tester, {
    Size layar = const Size(390, 844),
    double skalaHuruf = 1,
  }) => bukaLayar(
    tester,
    layanan,
    HalamanPerbekalan(
      onKembali: () => aksi.add('kembali'),
      onTambahItem: () => aksi.add('tambah'),
      onUbahItem: (id) => aksi.add('ubah $id'),
      onCatatPembelian: () => aksi.add('catat'),
      onBukaPembelian: (id) => aksi.add('pembelian $id'),
    ),
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  final sesuaikan = find.widgetWithText(Tombol, 'Sesuaikan stok');

  group('stok', () {
    testWidgets('menampilkan stok dan tanda stok rendah', (tester) async {
      await buka(tester);

      expect(find.text('BBM · 1.200 / min 1.500 liter'), findsOneWidget);
      expect(find.text('Es/Freezer · 40 / min 60 balok'), findsOneWidget);
      expect(find.text('Makanan · 180 / min 100 kg'), findsOneWidget);
      expect(find.widgetWithText(ChipLabel, 'stok rendah'), findsNWidgets(2));
    });

    testWidgets('yang stoknya rendah tampil lebih dulu', (tester) async {
      layanan = LayananPerbekalanPalsu(
        isi: (
          item: [
            buatItem(nama: 'Beras', stokX100: 200, minimumX100: 100),
            buatItem(nama: 'Solar', stokX100: 50, minimumX100: 100),
          ],
          pembelian: const [],
          pelayaranAktif: null,
        ),
      );
      await buka(tester);

      expect(
        tester.getTopLeft(find.text('Solar')).dy,
        lessThan(tester.getTopLeft(find.text('Beras')).dy),
      );
    });

    testWidgets('tombol tambah membuka formulir item', (tester) async {
      await buka(tester);
      await tester.tap(find.byTooltip('Tambah perbekalan'));
      expect(aksi, ['tambah']);
    });

    testWidgets('belum ada perbekalan', (tester) async {
      layanan = LayananPerbekalanPalsu(isi: isiKosong);
      await buka(tester);

      expect(find.text('Belum ada perbekalan'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      await tester.tap(find.text('Tambah perbekalan'));
      expect(aksi, ['tambah']);
    });
  });

  group('sesuaikan stok', () {
    testWidgets('stok berubah di daftar', (tester) async {
      await buka(tester);
      await tester.tap(find.text('Solar'));
      await tester.pumpAndSettle();
      expect(find.text('Sesuaikan stok · Solar'), findsOneWidget);
      expect(
        find.text('Stok saat ini 1.200 liter · minimum 1.500 liter'),
        findsOneWidget,
      );
      expect(
        find.text('Terakhir diubah Sutrisno, 20 Des 2026'),
        findsOneWidget,
      );

      await tester.enterText(kolom('Stok baru'), '1150,5');
      await tester.enterText(kolom('Alasan'), 'Hitung ulang tangki');
      await tekan(tester, sesuaikan);

      expect(find.text('Sesuaikan stok · Solar'), findsNothing);
      expect(find.text('Stok disesuaikan'), findsOneWidget);
      expect(find.text('BBM · 1.150,5 / min 1.500 liter'), findsOneWidget);
    });

    testWidgets('tanpa isian ditolak dan stok tetap', (tester) async {
      await buka(tester);
      await tester.tap(find.text('Solar'));
      await tester.pumpAndSettle();
      await tekan(tester, sesuaikan);

      expect(find.text('Stok baru wajib diisi.'), findsOneWidget);
      expect(find.text('Alasan penyesuaian wajib diisi.'), findsOneWidget);
      final isi = await bacaIsi(tester, layanan);
      expect(isi.item.first.stokX100, 120000);
    });

    testWidgets('stok boleh nol', (tester) async {
      await buka(tester);
      await tester.tap(find.text('Solar'));
      await tester.pumpAndSettle();
      await tester.enterText(kolom('Stok baru'), '0');
      await tester.enterText(kolom('Alasan'), 'Habis dipakai');
      await tekan(tester, sesuaikan);

      expect(find.text('BBM · 0 / min 1.500 liter'), findsOneWidget);
    });

    testWidgets('ditutup saat menyimpan tidak ikut menutup halaman', (
      tester,
    ) async {
      final selesai = Completer<void>();
      layanan.tunggu = selesai.future;
      await buka(tester);
      await tester.tap(find.text('Solar'));
      await tester.pumpAndSettle();
      await tester.enterText(kolom('Stok baru'), '1150');
      await tester.enterText(kolom('Alasan'), 'Dipakai');
      await tester.ensureVisible(sesuaikan);
      await tester.tap(sesuaikan);
      await tester.pump();

      // Ketuk di luar lembar, lalu simpan selesai selagi lembarnya turun.
      await tester.tapAt(const Offset(200, 20));
      await majukan(tester, kali: 1);
      expect(find.text('Sesuaikan stok · Solar'), findsOneWidget);
      selesai.complete();
      await tester.pumpAndSettle();

      expect(find.text('Sesuaikan stok · Solar'), findsNothing);
      expect(find.text('BBM · 1.150 / min 1.500 liter'), findsOneWidget);
    });

    testWidgets('ubah item membuka formulirnya', (tester) async {
      await buka(tester);
      await tester.tap(find.text('Solar'));
      await tester.pumpAndSettle();
      await tekan(tester, find.text('Ubah item'));

      expect(aksi, ['ubah $idSolar']);
    });
  });

  group('pembelian', () {
    Future<void> bukaTab(WidgetTester tester) async {
      await tester.tap(find.text('Pembelian'));
      await tester.pumpAndSettle();
    }

    testWidgets('menampilkan pembelian dan totalnya', (tester) async {
      await buka(tester);
      await bukaTab(tester);

      expect(find.text('Es balok'), findsOneWidget);
      expect(
        find.text('30 balok · CV Es Kristal Ambon\n20 Des 2026 · PLY-2026-014'),
        findsOneWidget,
      );
      expect(find.text('Rp750.000'), findsOneWidget);

      await tester.tap(find.text('Es balok'));
      await tester.tap(find.byTooltip('Catat pembelian'));
      expect(aksi, ['pembelian $idPembelian', 'catat']);
    });

    testWidgets('belum ada pembelian', (tester) async {
      layanan = LayananPerbekalanPalsu(isi: isiKosong);
      await buka(tester);
      await bukaTab(tester);

      expect(find.text('Belum ada pembelian'), findsOneWidget);
      await tester.tap(find.text('Catat pembelian'));
      expect(aksi, ['catat']);
    });
  });

  testWidgets('gagal dimuat bisa dicoba lagi', (tester) async {
    layanan.galat = const FormatException('berkas rusak');
    await buka(tester);
    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);

    layanan.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Solar'), findsOneWidget);
  });

  testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
    await buka(tester, layar: const Size(360, 640), skalaHuruf: 2);

    // Tandanya pindah ke bawah tulisan karena tidak muat di samping.
    expect(find.byType(ChipLabel), findsNothing);
    expect(find.textContaining('stok rendah'), findsNWidgets(2));

    await tekan(tester, find.text('Solar'));
    expect(find.text('Sesuaikan stok · Solar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
