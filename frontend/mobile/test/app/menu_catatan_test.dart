import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/koneksi_provider.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/fitur/biaya/biaya.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart' show layananKapalProvider;
import 'package:nelayanku/fitur/kapal/layanan_kapal_tiruan.dart';
import 'package:nelayanku/fitur/laba_rugi/laba_rugi.dart'
    show layananLabaRugiProvider;
import 'package:nelayanku/fitur/laba_rugi/layanan_laba_rugi_tiruan.dart';
import 'package:nelayanku/fitur/nelayan/menu_catatan.dart';
import 'package:nelayanku/fitur/pantauan/layanan_pantauan_tiruan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart'
    show layananPantauanProvider, layananPantauanUsulanProvider;
import 'package:nelayanku/fitur/perawatan/perawatan.dart';
import 'package:nelayanku/fitur/perbekalan/perbekalan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../fitur/biaya/bantuan_biaya.dart';
import '../fitur/pelayaran/bantuan_pelayaran.dart' as pelayaran;
import '../fitur/perawatan/bantuan_perawatan.dart';
import '../fitur/perbekalan/bantuan_perbekalan.dart';

void main() {
  Future<ProviderContainer> buka(WidgetTester tester, Peran peran) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final wadah = ProviderContainer(
      overrides: [
        cekKoneksiProvider.overrideWithValue(() async => true),
        layananKapalProvider.overrideWithValue(
          LayananKapalTiruan(jeda: Duration.zero),
        ),
        layananPantauanProvider.overrideWithValue(
          LayananPantauanTiruan(jeda: Duration.zero),
        ),
        layananPantauanUsulanProvider.overrideWithValue(
          LayananPantauanUsulanTiruan(jeda: Duration.zero),
        ),
        layananPerbekalanProvider.overrideWithValue(LayananPerbekalanPalsu()),
        layananPerawatanProvider.overrideWithValue(LayananPerawatanPalsu()),
        layananBiayaProvider.overrideWithValue(LayananBiayaPalsu()),
        layananLabaRugiProvider.overrideWithValue(
          LayananLabaRugiTiruan(jeda: Duration.zero, rilis: false),
        ),
      ],
    );
    addTearDown(wadah.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(peran);
    wadah.read(ruterProvider).go('/${peran.name}/catatan');
    await tester.pumpAndSettle();
    return wadah;
  }

  Future<void> tekan(WidgetTester tester, Finder tombol) async {
    await tester.tap(tombol);
    await tester.pumpAndSettle();
  }

  Finder judul(String teks) => find.widgetWithText(BarAtas, teks);

  testWidgets('lima menu tampil, yang belum tersedia diam', (tester) async {
    final wadah = await buka(tester, Peran.nelayan);

    for (final menu in [
      'Checklist',
      'Perbekalan & Pembelian',
      'Perawatan',
      'Persinggahan',
      'Biaya',
    ]) {
      expect(find.widgetWithText(BarisDaftar, menu), findsOneWidget);
    }
    expect(find.text('Belum tersedia'), findsNothing);
    expect(find.textContaining('stok rendah'), findsOneWidget);

    await tekan(tester, find.text('Checklist'));
    await tekan(tester, find.text('Persinggahan'));
    expect(wadah.read(ruterProvider).state.uri.path, '/nelayan/catatan');
  });

  testWidgets('Perbekalan dan Perawatan kembali ke Catatan', (tester) async {
    await buka(tester, Peran.nelayan);

    await tekan(tester, find.text('Perbekalan & Pembelian'));
    expect(judul('Perbekalan'), findsOneWidget);
    await tekan(tester, find.byTooltip('Kembali'));
    expect(judul('Catatan'), findsOneWidget);

    await tekan(tester, find.text('Perawatan'));
    expect(judul('Perawatan'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(judul('Catatan'), findsOneWidget);
  });

  testWidgets('pembelian yang dibuka dari Biaya kembali ke Biaya', (
    tester,
  ) async {
    await buka(tester, Peran.nelayan);

    await tekan(tester, find.text('Biaya'));
    final pembelian = find.textContaining('Beli ').first;
    await tester.ensureVisible(pembelian);
    await tekan(tester, pembelian);
    expect(judul('Ubah pembelian'), findsOneWidget);
    await tekan(tester, find.byTooltip('Kembali'));
    expect(judul('Biaya'), findsOneWidget);
  });

  testWidgets('Checklist mengikuti pelayaran aktif', (tester) async {
    final dibuka = <String>[];
    final wadah = pelayaran.buatWadah();
    final db = wadah.read(databaseLokalProvider);
    await pelayaran.bukaLayar(
      tester,
      wadah,
      Scaffold(body: MenuCatatan(onBuka: dibuka.add)),
    );

    expect(find.text('Belum ada pelayaran aktif'), findsNWidgets(2));
    await tekan(tester, find.text('Checklist'));
    await tekan(tester, find.text('Persinggahan'));
    expect(dibuka, isEmpty);

    await db.bukaPelayaran(
      rencanaBerangkat: DateTime(2027, 1, 5),
      estimasiPulang: DateTime.utc(2027, 6, 30),
      waktuPerubahan: DateTime.now(),
      sesi: pelayaran.buatSesi('1'),
    );
    await tester.pumpAndSettle();
    final jumlah = (await db.select(db.checklist).get()).length;
    expect(find.text('$jumlah item belum siap'), findsOneWidget);
    await tekan(tester, find.text('Checklist'));
    await tekan(tester, find.text('Persinggahan'));
    final id = (await db.select(db.pelayaran).getSingle()).idLokal;
    expect(dibuka, [
      '/nelayan/pelayaran/$id/checklist',
      '/nelayan/pelayaran/$id/persinggahan',
    ]);

    await pelayaran.siapkanChecklist(db);
    await tester.pumpAndSettle();
    expect(find.textContaining('belum siap'), findsNothing);
    await pelayaran.tutupLayar(tester, wadah);
  });

  testWidgets('laba/rugi dibuka Nelayan, Pengelola dialihkan', (tester) async {
    final wadah = await buka(tester, Peran.nelayan);
    final ruter = wadah.read(ruterProvider);
    const alamat = '/nelayan/laba-rugi/${LayananLabaRugiTiruan.idContoh}';

    ruter.go(alamat);
    await tester.pumpAndSettle();
    expect(judul('Rincian laba/rugi'), findsOneWidget);
    await tekan(tester, find.byTooltip('Kembali'));
    expect(ruter.state.uri.path, '/nelayan/beranda');

    wadah.read(peranProvider.notifier).ubah(Peran.pengelola);
    await tester.pumpAndSettle();
    ruter.go(alamat);
    await tester.pumpAndSettle();
    expect(ruter.state.uri.path, '/pengelola/beranda');
  });

  testWidgets('Pengelola tidak bisa membuka menu Nelayan', (tester) async {
    final wadah = await buka(tester, Peran.pengelola);
    final ruter = wadah.read(ruterProvider);

    for (final alamat in [
      'perbekalan',
      'perbekalan/tambah',
      'pembelian/tambah',
      'perawatan',
      'biaya',
    ]) {
      ruter.go('/nelayan/$alamat');
      await tester.pumpAndSettle();
      expect(ruter.state.uri.path, '/pengelola/beranda');
    }
  });
}
