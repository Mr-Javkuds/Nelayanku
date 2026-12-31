import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/kapal/halaman_profil_kapal.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_kapal.dart';

void main() {
  late LayananKapalPalsu layanan;
  late int jumlahKembali;
  late ValueNotifier<bool> terbuka;

  setUp(() {
    layanan = LayananKapalPalsu();
    jumlahKembali = 0;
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
          ? HalamanProfilKapal(
              id: id,
              onPilihTab: (_) {},
              onKembali: () {
                jumlahKembali++;
                terbuka.value = false;
              },
            )
          : const Scaffold(body: Text('Daftar kapal')),
    ),
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  Finder kolom(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is IsianTeks && widget.label == label,
    ),
    matching: find.byType(TextField),
  );

  String isi(WidgetTester tester, String label) =>
      tester.widget<TextField>(kolom(label)).controller!.text;

  Future<void> tekanSimpan(WidgetTester tester) async {
    final simpan = find.text('Simpan');
    await tester.ensureVisible(simpan);
    await tester.tap(simpan);
    await tester.pumpAndSettle();
  }

  group('tambah kapal', () {
    testWidgets('pangkalan terisi bawaan', (tester) async {
      await buka(tester);

      expect(find.text('Tambah kapal'), findsOneWidget);
      expect(isi(tester, 'Nama kapal'), isEmpty);
      expect(isi(tester, 'Pangkalan'), 'Juwana, Kabupaten Pati');
      expect(
        find.text('Belum ada nakhoda · Penautan diatur Admin.'),
        findsOneWidget,
      );
    });

    testWidgets('nama kosong ditolak sebelum dikirim', (tester) async {
      await buka(tester);
      await tester.enterText(kolom('Nama kapal'), '   ');
      await tekanSimpan(tester);
      expect(find.text('Nama kapal wajib diisi.'), findsOneWidget);
      expect(layanan.dibuat, isEmpty);

      await tester.enterText(kolom('Nama kapal'), 'KM Bahari');
      await tester.pumpAndSettle();
      expect(find.text('Nama kapal wajib diisi.'), findsNothing);
    });

    testWidgets('tersimpan lalu kembali ke daftar', (tester) async {
      await buka(tester);
      await tester.enterText(kolom('Nama kapal'), ' KM Bahari ');
      await tester.enterText(kolom('Pangkalan'), '');
      await tekanSimpan(tester);

      expect(layanan.dibuat, [
        (
          namaKapal: 'KM Bahari',
          nomorRegistrasi: null,
          pangkalan: 'Juwana, Kabupaten Pati',
          catatan: null,
        ),
      ]);
      expect(
        find.text('Kapal tersimpan. Hubungi Admin untuk membuat akun nakhoda.'),
        findsOneWidget,
      );
      expect(jumlahKembali, 1);
    });

    testWidgets('batas huruf sesuai kontrak', (tester) async {
      await buka(tester);
      await tester.enterText(kolom('Nama kapal'), 'a' * 101);
      await tester.enterText(kolom('Nomor registrasi'), 'b' * 51);

      expect(isi(tester, 'Nama kapal'), hasLength(100));
      expect(isi(tester, 'Nomor registrasi'), hasLength(50));
    });

    testWidgets('tidak terkirim dua kali selama menunggu', (tester) async {
      final penahan = Completer<void>();
      layanan.tunggu = penahan.future;
      await buka(tester);
      await tester.enterText(kolom('Nama kapal'), 'KM Bahari');
      final simpan = find.text('Simpan');
      await tester.ensureVisible(simpan);
      await tester.tap(simpan);
      await tester.pump();
      await tester.tap(simpan, warnIfMissed: false);
      await tester.pump();
      expect(layanan.dibuat, hasLength(1));

      penahan.complete();
      await tester.pumpAndSettle();
      expect(jumlahKembali, 1);
    });
  });

  group('ubah profil', () {
    testWidgets('isi kapal dan nakhoda tampil', (tester) async {
      await buka(tester, id: idJaya);

      expect(find.text('Profil kapal'), findsOneWidget);
      expect(isi(tester, 'Nama kapal'), 'KM Sinar Laut Jaya');
      expect(isi(tester, 'Nomor registrasi'), 'GT.120 No. 4521/Ba');
      expect(find.text('Sutrisno · Penautan diatur Admin.'), findsOneWidget);
    });

    testWidgets('hanya kolom yang berubah yang dikirim', (tester) async {
      await buka(tester, id: idJaya);
      await tester.enterText(kolom('Nomor registrasi'), '');
      await tester.enterText(kolom('Catatan'), 'Mesin bantu diganti.');
      await tekanSimpan(tester);

      expect(layanan.diubah, hasLength(1));
      expect(layanan.diubah.single.$1, idJaya);
      expect(layanan.diubah.single.$2, {
        'nomor_registrasi': null,
        'catatan': 'Mesin bantu diganti.',
      });
      expect(find.text('Tersimpan'), findsOneWidget);
      expect(jumlahKembali, 0);

      // Disimpan lagi tanpa perubahan: tidak ada yang dikirim.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tekanSimpan(tester);
      expect(layanan.diubah, hasLength(1));
    });

    testWidgets('mengubah satu kapal tidak mengubah kapal lain', (
      tester,
    ) async {
      await buka(tester, id: idAbadi);
      await tester.enterText(kolom('Nama kapal'), 'KM Baru');
      await tekanSimpan(tester);

      final semua = await tester.runAsync(layanan.daftar);
      expect(
        [for (final kapal in semua!) kapal.profil.namaKapal],
        ['KM Sinar Laut Jaya', 'KM Baru'],
      );
    });

    testWidgets('penolakan server tampil di kolomnya', (tester) async {
      await buka(tester, id: idJaya);
      await tester.enterText(kolom('Nomor registrasi'), 'X');
      layanan.galat = const GalatKapal(
        'Periksa kembali isian Anda.',
        kolom: {'nomor_registrasi': 'Nomor registrasi terlalu panjang.'},
      );
      await tekanSimpan(tester);

      expect(find.text('Nomor registrasi terlalu panjang.'), findsOneWidget);
      expect(find.byType(BannerPesan), findsNothing);
    });

    testWidgets('gangguan server tidak menghapus isian', (tester) async {
      await buka(tester, id: idJaya);
      await tester.enterText(kolom('Catatan'), 'Mesin bantu diganti.');
      layanan.galat = const FormatException('koneksi putus');
      await tekanSimpan(tester);
      expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);
      expect(isi(tester, 'Catatan'), 'Mesin bantu diganti.');

      layanan.galat = null;
      await tekanSimpan(tester);
      expect(find.byType(BannerPesan), findsNothing);
      expect(find.text('Tersimpan'), findsOneWidget);
    });

    testWidgets('kapal milik orang lain tidak ditemukan', (tester) async {
      await buka(tester, id: 'kapal-lain');

      expect(find.text('Data tidak ditemukan.'), findsOneWidget);
      expect(find.text('Simpan'), findsNothing);
    });

    testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
      await buka(
        tester,
        id: idJaya,
        layar: const Size(360, 640),
        skalaHuruf: 2,
      );

      expect(find.text('Simpan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
