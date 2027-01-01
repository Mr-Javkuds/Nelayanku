import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart';
import 'package:nelayanku/fitur/kapal/layanan_kapal_tiruan.dart';
import 'package:ui_kit/ui_kit.dart';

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

const idJaya = '5b1d7a52-0c1e-4c55-8a3c-2f6b9d0e1001';
const idAbadi = '5b1d7a52-0c1e-4c55-8a3c-2f6b9d0e1002';

/// Data tiruan tanpa jeda yang bisa digagalkan dan mencatat permintaannya.
class LayananKapalPalsu extends LayananKapalTiruan {
  LayananKapalPalsu({super.kapal}) : super(jeda: Duration.zero, rilis: false);

  /// Isi untuk menggagalkan semua permintaan.
  Exception? galat;

  /// Isi untuk menahan penyimpanan sampai diselesaikan tes.
  Future<void>? tunggu;

  final dibuat = <ProfilKapal>[];
  final diubah = <(String, Map<String, String?>)>[];

  void _periksa() {
    final galat = this.galat;
    if (galat != null) throw galat;
  }

  @override
  Future<List<KapalSaya>> daftar() async {
    _periksa();
    return super.daftar();
  }

  @override
  Future<KapalSaya> buat(ProfilKapal profil) async {
    dibuat.add(profil);
    await tunggu;
    _periksa();
    return super.buat(profil);
  }

  @override
  Future<KapalSaya> ubah(String id, Map<String, String?> perubahan) async {
    diubah.add((id, perubahan));
    await tunggu;
    _periksa();
    return super.ubah(id, perubahan);
  }
}

/// Membuka [halaman] di layar HP dengan [layanan] palsu.
Future<void> bukaLayar(
  WidgetTester tester,
  LayananKapal layanan,
  Widget halaman, {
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
        sesiProvider.overrideWith(_SesiPengelola.new),
        layananKapalProvider.overrideWithValue(layanan),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaTerang(),
        home: halaman,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
