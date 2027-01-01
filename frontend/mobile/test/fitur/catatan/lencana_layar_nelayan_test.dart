import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/biaya/biaya.dart';
import 'package:nelayanku/fitur/biaya/halaman_biaya.dart';
import 'package:nelayanku/fitur/biaya/halaman_form_biaya.dart';
import 'package:nelayanku/fitur/estimasi/halaman_estimasi.dart';
import 'package:nelayanku/fitur/laba_rugi/halaman_laba_rugi.dart';
import 'package:nelayanku/fitur/laba_rugi/laba_rugi.dart'
    show layananLabaRugiProvider;
import 'package:nelayanku/fitur/laba_rugi/layanan_laba_rugi_tiruan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart'
    show layananPantauanProvider;
import 'package:nelayanku/fitur/perawatan/halaman_form_perawatan.dart';
import 'package:nelayanku/fitur/perawatan/halaman_perawatan.dart';
import 'package:nelayanku/fitur/perawatan/perawatan.dart';
import 'package:nelayanku/fitur/perbekalan/halaman_item_perbekalan.dart';
import 'package:nelayanku/fitur/perbekalan/halaman_pembelian.dart';
import 'package:nelayanku/fitur/perbekalan/halaman_perbekalan.dart';
import 'package:nelayanku/fitur/perbekalan/perbekalan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../biaya/bantuan_biaya.dart' show LayananBiayaPalsu;
import '../estimasi/bantuan_estimasi.dart' show tungguMuat;
import '../pantauan/bantuan_pantauan.dart'
    show LayananPantauanPalsu, idBerlayar;
import '../perawatan/bantuan_perawatan.dart' show LayananPerawatanPalsu;
import '../perbekalan/bantuan_perbekalan.dart'
    show LayananPerbekalanPalsu, isiKosong;

void main() {
  void abaikan() {}
  void abaikanId(String _) {}

  /// `tidak-ada` membuka keadaan formulir saat datanya belum ditemukan.
  final layar = <String, Widget>{
    'perbekalan': HalamanPerbekalan(
      onKembali: abaikan,
      onTambahItem: abaikan,
      onUbahItem: abaikanId,
      onCatatPembelian: abaikan,
      onBukaPembelian: abaikanId,
    ),
    'perawatan': HalamanPerawatan(
      onKembali: abaikan,
      onCatat: abaikan,
      onBuka: abaikanId,
    ),
    'biaya': HalamanBiaya(
      onKembali: abaikan,
      onCatat: abaikan,
      onBuka: abaikanId,
      onBukaPembelian: abaikanId,
    ),
    'laba/rugi': HalamanLabaRugi(
      id: LayananLabaRugiTiruan.idContoh,
      onKembali: abaikan,
    ),
    for (final id in [null, 'tidak-ada']) ...{
      'formulir item perbekalan, id $id': HalamanItemPerbekalan(
        id: id,
        onKembali: abaikan,
      ),
      'formulir pembelian, id $id': HalamanPembelian(
        id: id,
        onKembali: abaikan,
        onTambahItem: abaikan,
      ),
      'formulir perawatan, id $id': HalamanFormPerawatan(
        id: id,
        onKembali: abaikan,
      ),
      'formulir biaya, id $id': HalamanFormBiaya(id: id, onKembali: abaikan),
    },
  };

  Future<void> buka(
    WidgetTester tester,
    Widget halaman, {
    required int menunggu,
    LayananPerbekalan? perbekalan,
    Size ukuran = const Size(390, 844),
    double skalaHuruf = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    tester.platformDispatcher.textScaleFactorTestValue = skalaHuruf;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isiSinkronProvider.overrideWith(
            (_) => Stream.value((
              belumTerkirim: {if (menunggu > 0) EntitasSinkron.biaya: menunggu},
              perluDiperbaiki: const [],
              bisaDibuang: const {},
            )),
          ),
          layananPerbekalanProvider.overrideWithValue(
            perbekalan ?? LayananPerbekalanPalsu(),
          ),
          layananPerawatanProvider.overrideWithValue(LayananPerawatanPalsu()),
          layananBiayaProvider.overrideWithValue(LayananBiayaPalsu()),
          layananLabaRugiProvider.overrideWithValue(
            LayananLabaRugiTiruan(jeda: Duration.zero, rilis: false),
          ),
          layananPantauanProvider.overrideWithValue(LayananPantauanPalsu()),
        ],
        child: MaterialApp(theme: temaTerang(), home: halaman),
      ),
    );
    await tungguMuat(tester);
  }

  final lencana = find.descendant(
    of: find.byType(BarAtas),
    matching: find.text('3 menunggu'),
  );

  layar.forEach((nama, halaman) {
    testWidgets('$nama menampilkan jumlah data menunggu', (tester) async {
      await buka(tester, halaman, menunggu: 3);
      expect(lencana, findsOneWidget);
    });

    testWidgets('$nama tanpa lencana bila tidak ada yang menunggu', (
      tester,
    ) async {
      await buka(tester, halaman, menunggu: 0);
      expect(find.byType(LencanaSinkron), findsNothing);
    });

    testWidgets('$nama aman di layar kecil dengan huruf dibesarkan', (
      tester,
    ) async {
      await buka(
        tester,
        halaman,
        menunggu: 3,
        ukuran: const Size(320, 640),
        skalaHuruf: 2,
      );
      expect(tester.takeException(), isNull);
      expect(lencana, findsOneWidget);
      // Lencana tidak boleh mendorong tombol kembali atau keluar dari layar.
      expect(find.byTooltip('Kembali').hitTestable(), findsOneWidget);
      expect(tester.getTopRight(lencana).dx, lessThanOrEqualTo(320));
    });
  });

  testWidgets('pembelian saat belum ada item tetap menampilkan lencana', (
    tester,
  ) async {
    await buka(
      tester,
      layar['formulir pembelian, id null']!,
      menunggu: 3,
      perbekalan: LayananPerbekalanPalsu(isi: isiKosong),
    );
    expect(find.text('Belum ada perbekalan'), findsOneWidget);
    expect(lencana, findsOneWidget);
  });

  testWidgets('estimasi Pengelola tidak menampilkan lencana', (tester) async {
    await buka(
      tester,
      HalamanEstimasi(id: idBerlayar, onKembali: abaikan),
      menunggu: 3,
    );
    expect(find.text('Perbarui estimasi'), findsOneWidget);
    expect(find.byType(LencanaSinkron), findsNothing);
  });
}
