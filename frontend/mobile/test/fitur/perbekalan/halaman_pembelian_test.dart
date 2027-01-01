import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/perbekalan/halaman_pembelian.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_perbekalan.dart';

void main() {
  late LayananPerbekalanPalsu layanan;
  late ValueNotifier<bool> terbuka;
  late int jumlahTambahItem;

  setUp(() {
    layanan = LayananPerbekalanPalsu();
    jumlahTambahItem = 0;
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
    ValueListenableBuilder(
      valueListenable: terbuka,
      builder: (_, masihTerbuka, _) => masihTerbuka
          ? HalamanPembelian(
              id: id,
              onKembali: () => terbuka.value = false,
              onTambahItem: () => jumlahTambahItem++,
            )
          : const Scaffold(body: Text('Daftar perbekalan')),
    ),
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  final catat = find.widgetWithText(Tombol, 'Catat pembelian');
  final simpan = find.widgetWithText(Tombol, 'Simpan');

  testWidgets('mencatat pembelian menambah stok', (tester) async {
    await buka(tester);
    expect(find.text('PLY-2026-014'), findsOneWidget);

    await pilih(tester, 'Item', 'Solar');
    await tester.enterText(kolom('Pemasok'), ' SPBN Juwana ');
    await tester.enterText(kolom('Jumlah'), '100');
    await tester.enterText(kolom('Harga satuan (Rp)'), '10000');
    await tester.pump();
    expect(find.text('liter'), findsOneWidget);
    expect(find.text('Rp1.000.000'), findsOneWidget);
    await tekan(tester, catat);

    expect(terbuka.value, isFalse);
    final isi = await bacaIsi(tester, layanan);
    expect(isi.item.first.stokX100, 130000);
    final baru = isi.pembelian.last.isian;
    expect(baru.idItem, idSolar);
    expect(baru.pemasok, 'SPBN Juwana');
    expect(baru.kuantitasX100, 10000);
    expect(baru.hargaSatuan, 10000);
    expect(baru.tanggal, DateUtils.dateOnly(DateTime.now()));
    expect(baru.pelayaran?.kode, 'PLY-2026-014');
  });

  Future<void> isiFormulir(WidgetTester tester) async {
    await pilih(tester, 'Item', 'Solar');
    await tester.enterText(kolom('Jumlah'), '100');
    await tester.enterText(kolom('Harga satuan (Rp)'), '10000');
    await tester.pump();
  }

  testWidgets('dua ketukan cepat hanya menyimpan sekali', (tester) async {
    await buka(tester);
    await isiFormulir(tester);
    // Tanpa pump di antaranya, jadi tombolnya belum sempat dimatikan.
    await tester.tap(catat);
    await tester.tap(catat);
    await tester.pumpAndSettle();

    final isi = await bacaIsi(tester, layanan);
    expect(isi.pembelian, hasLength(2));
    expect(isi.item.first.stokX100, 130000);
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
                builder: (context) => HalamanPembelian(
                  onKembali: () => Navigator.pop(context),
                  onTambahItem: () {},
                ),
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
    await majukan(tester, kali: 1);
    selesai.complete();
    await tester.pumpAndSettle();

    expect(find.text('Buka formulir'), findsOneWidget);
    expect((await bacaIsi(tester, layanan)).pembelian, hasLength(2));
  });

  testWidgets('kegagalan tak terduga tetap memberi pesan', (tester) async {
    layanan.galatSimpan = StateError('rusak');
    await buka(tester);
    await isiFormulir(tester);
    await tekan(tester, catat);

    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);
    expect(tester.widget<Tombol>(catat).memuat, isFalse);

    layanan.galatSimpan = null;
    await tekan(tester, catat);
    expect(terbuka.value, isFalse);
  });

  testWidgets('pelayaran yang belum tersinkron belum punya kode', (
    tester,
  ) async {
    layanan = LayananPerbekalanPalsu(
      isi: (
        item: [buatItem()],
        pembelian: const [],
        pelayaranAktif: (idLokal: 'p1', kode: null, ditutup: false),
      ),
    );
    await buka(tester);
    expect(find.text('Pelayaran baru · belum sinkron'), findsOneWidget);

    await isiFormulir(tester);
    await tekan(tester, catat);
    final baru = (await bacaIsi(tester, layanan)).pembelian.single.isian;
    expect(baru.pelayaran?.idLokal, 'p1');
  });

  testWidgets('tanpa pelayaran menjadi biaya umum', (tester) async {
    await buka(tester);
    await pilih(tester, 'Item', 'Solar');
    await tester.enterText(kolom('Jumlah'), '1');
    await tester.enterText(kolom('Harga satuan (Rp)'), '10000');
    await pilih(tester, 'Pelayaran', 'Tanpa pelayaran (biaya umum)');
    await tekan(tester, catat);

    final baru = (await bacaIsi(tester, layanan)).pembelian.last.isian;
    expect(baru.pelayaran, isNull);
    expect(baru.pemasok, isNull);
  });

  testWidgets('kolom wajib yang kosong ditolak', (tester) async {
    await buka(tester);
    await tekan(tester, catat);

    expect(find.text('Item wajib dipilih.'), findsOneWidget);
    expect(find.text('Jumlah harus lebih dari 0.'), findsOneWidget);
    expect(find.text('Harga satuan harus lebih dari 0.'), findsOneWidget);
    expect((await bacaIsi(tester, layanan)).pembelian, hasLength(1));
  });

  testWidgets('total yang terlalu besar ditolak', (tester) async {
    await buka(tester);
    await pilih(tester, 'Item', 'Solar');
    await tester.enterText(kolom('Jumlah'), '999999999999');
    await tester.enterText(kolom('Harga satuan (Rp)'), '999999999999');
    await tekan(tester, catat);

    expect(find.text('Jumlah atau harga terlalu besar.'), findsOneWidget);
    expect(terbuka.value, isTrue);
  });

  testWidgets('mengubah pembelian menyesuaikan stok', (tester) async {
    await buka(tester, id: idPembelian);
    expect(find.text('Rp750.000'), findsOneWidget);
    expect(find.text('20 Des 2026'), findsOneWidget);

    await tester.enterText(kolom('Jumlah'), '20');
    await tekan(tester, simpan);

    expect(terbuka.value, isFalse);
    final isi = await bacaIsi(tester, layanan);
    expect(isi.item[1].stokX100, 3000);
    expect(isi.pembelian.single.isian.kuantitasX100, 2000);
  });

  testWidgets('menghapus pembelian mengurangi stok', (tester) async {
    await buka(tester, id: idPembelian);
    await tekan(tester, find.text('Hapus pembelian'));
    expect(
      find.text('Biayanya ikut terhapus dan stok berkurang 30 balok.'),
      findsOneWidget,
    );
    await tekan(tester, find.text('Hapus'));

    expect(terbuka.value, isFalse);
    final isi = await bacaIsi(tester, layanan);
    expect(isi.item[1].stokX100, 1000);
    expect(isi.pembelian, isEmpty);
  });

  testWidgets('pesan tidak ditemukan tidak berkedip setelah dihapus', (
    tester,
  ) async {
    await bukaLayar(
      tester,
      layanan,
      HalamanPembelian(id: idPembelian, onKembali: () {}, onTambahItem: () {}),
    );
    await tekan(tester, find.text('Hapus pembelian'));
    await tester.tap(find.text('Hapus'));
    await majukan(tester);

    expect(find.text('Terhapus'), findsOneWidget);
    expect(find.text('Data tidak ditemukan.'), findsNothing);
  });

  testWidgets('penghapusan yang membuat stok negatif ditolak', (tester) async {
    await tester.runAsync(
      () => layanan.sesuaikanStok(
        idEsBalok,
        stokBaruX100: 1000,
        alasan: 'Mencair',
      ),
    );
    await buka(tester, id: idPembelian);
    await tekan(tester, find.text('Hapus pembelian'));
    await tekan(tester, find.text('Hapus'));

    expect(
      find.text('Stok Es balok tinggal 10 balok. Sesuaikan stok lebih dulu.'),
      findsOneWidget,
    );
    expect(terbuka.value, isTrue);
  });

  testWidgets('pelayaran yang sudah ditutup hanya bisa dibaca', (tester) async {
    layanan = LayananPerbekalanPalsu(
      isi: (
        item: [buatItem()],
        pembelian: [
          (
            idLokal: idPembelian,
            isian: buatIsian(
              pelayaran: (idLokal: 'p1', kode: 'PLY-2026-013', ditutup: true),
            ),
          ),
        ],
        pelayaranAktif: null,
      ),
    );
    await buka(tester, id: idPembelian);

    expect(
      find.text('Pelayaran sudah ditutup, datanya tidak dapat diubah.'),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(kolom('Jumlah')).enabled, isFalse);
    expect(find.byType(Tombol), findsNothing);
  });

  testWidgets('belum ada item perbekalan', (tester) async {
    layanan = LayananPerbekalanPalsu(isi: isiKosong);
    await buka(tester);
    await tester.tap(find.text('Tambah perbekalan'));

    expect(jumlahTambahItem, 1);
  });

  testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
    await buka(
      tester,
      id: idPembelian,
      layar: const Size(360, 640),
      skalaHuruf: 2,
    );
    await tekan(tester, find.text('Hapus pembelian'));

    expect(find.text('Hapus pembelian ini?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
