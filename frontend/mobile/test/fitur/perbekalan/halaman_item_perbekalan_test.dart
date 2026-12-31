import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/perbekalan/halaman_item_perbekalan.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_perbekalan.dart';

void main() {
  late LayananPerbekalanPalsu layanan;
  late ValueNotifier<bool> terbuka;

  setUp(() {
    layanan = LayananPerbekalanPalsu();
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
          ? HalamanItemPerbekalan(
              id: id,
              onKembali: () => terbuka.value = false,
            )
          : const Scaffold(body: Text('Daftar perbekalan')),
    ),
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  final tambah = find.widgetWithText(Tombol, 'Tambah perbekalan');

  testWidgets('menambah item dengan stok awal', (tester) async {
    await buka(tester);
    await tester.enterText(kolom('Nama item'), ' Oli mesin ');
    await pilih(tester, 'Kategori', 'Suku cadang');
    await tester.enterText(kolom('Satuan'), 'liter');
    await tester.enterText(kolom('Stok awal'), '40');
    await tester.enterText(kolom('Stok minimum'), '20');
    await tester.pump();
    // Satuan ikut tampil di kedua kolom stok, selain di kolomnya sendiri.
    expect(find.text('liter'), findsNWidgets(3));
    await tekan(tester, tambah);

    expect(terbuka.value, isFalse);
    final isi = await bacaIsi(tester, layanan);
    expect(isi.item.last.stokX100, 4000);
    expect(isi.item.last.isian, (
      nama: 'Oli mesin',
      kategori: 'Suku cadang',
      satuan: 'liter',
      minimumX100: 2000,
    ));
  });

  testWidgets('kolom wajib yang kosong ditolak', (tester) async {
    await buka(tester);
    await tekan(tester, tambah);

    expect(find.text('Nama item wajib diisi.'), findsOneWidget);
    expect(find.text('Kategori wajib dipilih.'), findsOneWidget);
    expect(find.text('Satuan wajib diisi.'), findsOneWidget);
    expect(layanan.jumlahTambah, 0);

    await tester.enterText(kolom('Nama item'), 'Oli');
    await tester.pump();
    expect(find.text('Nama item wajib diisi.'), findsNothing);
    expect(find.text('Satuan wajib diisi.'), findsOneWidget);
  });

  testWidgets('tombol tidak bisa ditekan dua kali', (tester) async {
    final selesai = Completer<void>();
    layanan.tunggu = selesai.future;
    await buka(tester);
    await tester.enterText(kolom('Nama item'), 'Oli mesin');
    await pilih(tester, 'Kategori', 'Suku cadang');
    await tester.enterText(kolom('Satuan'), 'liter');
    await tester.tap(tambah);
    await tester.pump();
    await tester.tap(tambah);
    await tester.pump();
    expect(layanan.jumlahTambah, 1);

    selesai.complete();
    await tester.pumpAndSettle();
    expect(terbuka.value, isFalse);
  });

  testWidgets('mengubah item tidak mengubah stok', (tester) async {
    await buka(tester, id: idSolar);
    expect(find.text('Ubah perbekalan'), findsOneWidget);
    expect(kolom('Stok awal'), findsNothing);

    await tester.enterText(kolom('Stok minimum'), '1000');
    await tekan(tester, find.widgetWithText(Tombol, 'Simpan'));

    expect(terbuka.value, isFalse);
    final solar = (await bacaIsi(tester, layanan)).item.first;
    expect(solar.isian.minimumX100, 100000);
    expect(solar.isian.nama, 'Solar');
    expect(solar.stokX100, 120000);
  });

  testWidgets('menghapus item setelah konfirmasi', (tester) async {
    await buka(tester, id: idSolar);
    await tekan(tester, find.text('Hapus item'));
    expect(find.text('Hapus Solar?'), findsOneWidget);
    await tekan(tester, find.text('Hapus'));

    expect(terbuka.value, isFalse);
    expect((await bacaIsi(tester, layanan)).item, hasLength(2));
  });

  testWidgets('pesan tidak ditemukan tidak berkedip setelah dihapus', (
    tester,
  ) async {
    await bukaLayar(
      tester,
      layanan,
      HalamanItemPerbekalan(id: idSolar, onKembali: () {}),
    );
    await tekan(tester, find.text('Hapus item'));
    await tester.tap(find.text('Hapus'));
    await majukan(tester);

    expect(find.text('Terhapus'), findsOneWidget);
    expect(find.text('Data tidak ditemukan.'), findsNothing);
  });

  testWidgets('item yang punya pembelian tidak terhapus', (tester) async {
    await buka(tester, id: idEsBalok);
    await tekan(tester, find.text('Hapus item'));
    await tekan(tester, find.text('Hapus'));

    expect(
      find.text('Es balok sudah dipakai dan tidak bisa dihapus.'),
      findsOneWidget,
    );
    expect(terbuka.value, isTrue);
  });

  testWidgets('item yang tidak ada', (tester) async {
    await buka(tester, id: 'tidak-ada');
    expect(find.text('Data tidak ditemukan.'), findsOneWidget);
  });

  testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
    await buka(tester, layar: const Size(360, 640), skalaHuruf: 2);
    await tekan(tester, tambah);

    expect(find.text('Nama item wajib diisi.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
