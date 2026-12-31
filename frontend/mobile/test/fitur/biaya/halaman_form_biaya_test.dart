import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/biaya/biaya.dart';
import 'package:nelayanku/fitur/biaya/halaman_form_biaya.dart';
import 'package:ui_kit/ui_kit.dart';

import '../perbekalan/bantuan_perbekalan.dart' show idPembelian;
import 'bantuan_biaya.dart';

void main() {
  late LayananBiayaPalsu layanan;
  late ValueNotifier<bool> terbuka;

  setUp(() {
    layanan = LayananBiayaPalsu();
    terbuka = ValueNotifier(true);
    addTearDown(terbuka.dispose);
  });

  Future<void> buka(
    WidgetTester tester, {
    String? id,
    Size layar = const Size(390, 844),
    double skalaHuruf = 1,
  }) => bukaLayar(
    tester,
    layanan,
    // Kembali benar-benar menutup halaman, seperti di aplikasi.
    ValueListenableBuilder(
      valueListenable: terbuka,
      builder: (_, masihTerbuka, _) => masihTerbuka
          ? HalamanFormBiaya(id: id, onKembali: () => terbuka.value = false)
          : const Scaffold(body: Text('Daftar biaya')),
    ),
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  final catat = find.widgetWithText(Tombol, 'Catat biaya');
  final simpan = find.widgetWithText(Tombol, 'Simpan');
  final hariIni = DateUtils.dateOnly(DateTime.now());

  Future<void> isiFormulir(WidgetTester tester) async {
    await pilih(tester, 'Pilih kategori', 'Pelabuhan');
    await tester.enterText(kolom('Jumlah (Rp)'), '1250000');
    await tester.pump();
  }

  testWidgets('mencatat biaya lengkap', (tester) async {
    await buka(tester);
    expect(find.text(formatTanggal(hariIni)), findsOneWidget);
    expect(find.text('PLY-2026-014'), findsOneWidget);

    await isiFormulir(tester);
    expect(find.text('1.250.000'), findsOneWidget);
    await tester.enterText(kolom('Keterangan'), ' Retribusi tambat ');
    await tekan(tester, catat);

    expect(terbuka.value, isFalse);
    final baru = (await bacaCatatan(tester, layanan)).last;
    expect(baru.isian, (
      kategori: KategoriBiaya.pelabuhan,
      tanggal: hariIni,
      jumlah: 1250000,
      keterangan: 'Retribusi tambat',
      pelayaran: (
        idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f2001',
        kode: 'PLY-2026-014',
        ditutup: false,
      ),
    ));
  });

  testWidgets('kategori kosong dan jumlah 0 ditolak', (tester) async {
    await buka(tester);
    await tester.enterText(kolom('Jumlah (Rp)'), '0');
    await tekan(tester, catat);

    expect(find.text('Kategori wajib dipilih.'), findsOneWidget);
    expect(find.text('Jumlah harus lebih dari 0.'), findsOneWidget);
    expect(await bacaCatatan(tester, layanan), hasLength(3));

    await isiFormulir(tester);
    expect(find.text('Kategori wajib dipilih.'), findsNothing);
    expect(find.text('Jumlah harus lebih dari 0.'), findsNothing);
  });

  testWidgets('tanpa pelayaran menjadi biaya umum', (tester) async {
    await buka(tester);
    await isiFormulir(tester);
    await pilih(tester, 'PLY-2026-014', 'Tanpa pelayaran (biaya umum)');
    await tekan(tester, catat);

    final baru = (await bacaCatatan(tester, layanan)).last.isian;
    expect(baru.pelayaran, isNull);
    expect(baru.keterangan, isNull);
  });

  testWidgets('kategori Perbekalan mengingatkan soal stok', (tester) async {
    await buka(tester);
    final pengingat = find.textContaining('Stok tidak ikut bertambah.');
    expect(pengingat, findsNothing);

    await pilih(tester, 'Pilih kategori', 'Perbekalan');
    expect(pengingat, findsOneWidget);
  });

  testWidgets('mengubah biaya', (tester) async {
    await buka(tester, id: idSolar);
    expect(find.text('18.500.000'), findsOneWidget);
    expect(find.text('14 Jul 2026'), findsOneWidget);

    await tester.enterText(kolom('Jumlah (Rp)'), '19000000');
    await tekan(tester, simpan);

    expect(terbuka.value, isFalse);
    final semua = await bacaCatatan(tester, layanan);
    expect(semua, hasLength(3));
    expect(semua.first.isian.jumlah, 19000000);
    expect(semua.first.isian.kategori, KategoriBiaya.bahanBakar);
    expect(semua.first.isian.keterangan, 'Isi solar di Benoa');
  });

  testWidgets('menghapus setelah konfirmasi', (tester) async {
    await buka(tester, id: idSolar);
    await tekan(tester, find.text('Hapus biaya'));
    expect(find.text('Hapus biaya ini?'), findsOneWidget);
    await tekan(tester, find.text('Hapus'));

    expect(terbuka.value, isFalse);
    expect(await bacaCatatan(tester, layanan), hasLength(2));
  });

  testWidgets('pesan tidak ditemukan tidak berkedip setelah dihapus', (
    tester,
  ) async {
    await bukaLayar(
      tester,
      layanan,
      HalamanFormBiaya(id: idSolar, onKembali: () {}),
    );
    await tekan(tester, find.text('Hapus biaya'));
    await tester.tap(find.text('Hapus'));
    // Tombolnya masih memuat, jadi pumpAndSettle tidak akan selesai.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('Terhapus'), findsOneWidget);
    expect(find.text('Data tidak ditemukan.'), findsNothing);
  });

  testWidgets('dua ketukan cepat hanya menyimpan sekali', (tester) async {
    await buka(tester);
    await isiFormulir(tester);
    // Tanpa pump di antaranya, jadi tombolnya belum sempat dimatikan.
    await tester.tap(catat);
    await tester.tap(catat);
    await tester.pumpAndSettle();

    expect(await bacaCatatan(tester, layanan), hasLength(4));
  });

  testWidgets('kembali saat menyimpan hanya menutup satu layar', (
    tester,
  ) async {
    final selesai = Completer<void>();
    layanan.tunggu = selesai.future;
    await bukaLayar(
      tester,
      layanan,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) =>
                    HalamanFormBiaya(onKembali: () => Navigator.pop(context)),
              ),
            ),
            child: const Text('Buka formulir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka formulir'));
    await tester.pumpAndSettle();
    await isiFormulir(tester);
    await tester.tap(catat);
    await tester.pump();

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pump(const Duration(milliseconds: 50));
    selesai.complete();
    await tester.pumpAndSettle();

    expect(find.text('Buka formulir'), findsOneWidget);
    expect(await bacaCatatan(tester, layanan), hasLength(4));
  });

  testWidgets('kegagalan tak terduga tetap memberi pesan', (tester) async {
    layanan.galatSimpan = StateError('rusak');
    await buka(tester);
    await isiFormulir(tester);
    await tekan(tester, catat);

    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);
    expect(tester.widget<Tombol>(catat).memuat, isFalse);
  });

  testWidgets('pelayaran yang sudah ditutup hanya bisa dibaca', (tester) async {
    layanan = LayananBiayaPalsu(
      isi: (
        catatan: [buatBiaya(idSolar, pelayaran: pelayaranDitutup)],
        pelayaranAktif: null,
      ),
    );
    await buka(tester, id: idSolar);

    expect(
      find.text('Pelayaran sudah ditutup, datanya tidak dapat diubah.'),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(kolom('Keterangan')).enabled, isFalse);
    expect(find.byType(Tombol), findsNothing);
  });

  testWidgets('pembelian perbekalan tidak dibuka di formulir ini', (
    tester,
  ) async {
    await buka(tester, id: idPembelian);
    expect(find.text('Data tidak ditemukan.'), findsOneWidget);
  });

  testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
    await buka(tester, id: idSolar, layar: const Size(360, 640), skalaHuruf: 2);
    await tekan(tester, find.text('Hapus biaya'));

    expect(find.text('Hapus biaya ini?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
