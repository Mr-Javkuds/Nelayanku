import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/estimasi/estimasi.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart' show layananKapalProvider;
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../estimasi/bantuan_estimasi.dart' show tungguMuat;
import '../kapal/bantuan_kapal.dart' show LayananKapalPalsu;
import '../pantauan/bantuan_pantauan.dart';

class _SesiPengelola extends SesiNotifier {
  @override
  Sesi? build() => Sesi(
    token: 'token',
    peran: Peran.pengelola,
    idPengguna: 'u1',
    namaLengkap: 'Budi Hartono',
    kedaluwarsa: DateTime.utc(2028),
  );
}

KapalSaya buatKapal(String id, String nama, {bool terlambat = false}) => (
  id: id,
  profil: (
    namaKapal: nama,
    nomorRegistrasi: null,
    pangkalan: 'Juwana',
    catatan: null,
  ),
  namaNakhoda: 'Sutrisno',
  status: StatusAktif.berlayar,
  terlambat: terlambat,
);

/// Skenario terlambat di dokumen desain.
LayananPantauanPalsu buatTerlambat() => LayananPantauanPalsu(
  pelayaran: [
    buatDetail(
      estimasiPulang: DateTime.utc(2026, 11, 15, 5),
      terlambat: true,
      sinkronTerakhir: DateTime.utc(2026, 11, 12, 11, 20),
      persinggahan: [
        (
          lokasi: 'Pelabuhan Ambon',
          tiba: DateTime(2026, 11, 12),
          berangkat: null,
          catatan: null,
        ),
      ],
    ),
  ],
);

/// Membuka [halaman] di layar HP dengan layanan palsu.
Future<void> bukaBeranda(
  WidgetTester tester,
  Widget halaman, {
  LayananPantauanPalsu? pantauan,
  LayananUsulanPalsu? usulan,
  LayananKapalPalsu? kapal,
  bool terhubung = true,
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
      overrides: [
        layananPantauanProvider.overrideWithValue(
          pantauan ?? LayananPantauanPalsu(),
        ),
        layananPantauanUsulanProvider.overrideWithValue(
          usulan ?? LayananUsulanPalsu(),
        ),
        layananKapalProvider.overrideWithValue(kapal ?? LayananKapalPalsu()),
        adaKoneksiProvider.overrideWithValue(terhubung),
        sekarangProvider.overrideWithValue(() => sekarang),
        sesiProvider.overrideWith(_SesiPengelola.new),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaTerang(),
        home: halaman,
      ),
    ),
  );
  await tungguMuat(tester);
}
