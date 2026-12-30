import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku_web/app/aplikasi.dart';
import 'package:nelayanku_web/data/sesi.dart';

/// Layanan yang jawabannya diatur dari tes.
class LayananSesiPalsu implements LayananSesi {
  /// Isi untuk menggagalkan login atau logout.
  Exception? galat;

  /// Isi untuk menahan jawaban sampai diselesaikan tes.
  Future<void>? tunggu;

  final masukTerkirim = <(String, String)>[];
  int jumlahKeluar = 0;

  @override
  Future<void> masuk({
    required String namaPengguna,
    required String kataSandi,
  }) {
    masukTerkirim.add((namaPengguna, kataSandi));
    return _jawab();
  }

  @override
  Future<void> keluar() {
    jumlahKeluar++;
    return _jawab();
  }

  Future<void> _jawab() async {
    await tunggu;
    final galat = this.galat;
    if (galat != null) throw galat;
  }
}

/// Membuka web admin di layar 1440 x 900 dengan [layanan] palsu.
Future<ProviderContainer> bukaWeb(
  WidgetTester tester,
  LayananSesi layanan, {
  Size layar = const Size(1440, 900),
  double skalaHuruf = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = layar;
  tester.platformDispatcher.textScaleFactorTestValue = skalaHuruf;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final wadah = ProviderContainer(
    overrides: [layananSesiProvider.overrideWithValue(layanan)],
  );
  addTearDown(wadah.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
  );
  await tester.pumpAndSettle();
  return wadah;
}
