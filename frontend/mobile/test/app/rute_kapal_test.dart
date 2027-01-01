import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart';
import 'package:ui_kit/ui_kit.dart';

import '../fitur/kapal/bantuan_kapal.dart';

class _SesiPengelola extends SesiNotifier {
  @override
  Sesi? build() => Sesi(
    token: 'token',
    peran: Peran.pengelola,
    idPengguna: 'pgl-1',
    namaLengkap: 'Budi Hartono',
    kedaluwarsa: DateTime.utc(2028),
  );
}

void main() {
  /// Membuka daftar kapal sebagai Pengelola.
  Future<ProviderContainer> bukaDaftar(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiPengelola.new),
        layananKapalProvider.overrideWithValue(LayananKapalPalsu()),
      ],
    );
    addTearDown(wadah.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.pengelola);
    wadah.read(ruterProvider).go('/pengelola/kapal');
    await tester.pumpAndSettle();
    return wadah;
  }

  String alamat(ProviderContainer wadah) =>
      wadah.read(ruterProvider).state.uri.path;

  testWidgets('tambah kapal lalu kembali ke daftar', (tester) async {
    final wadah = await bukaDaftar(tester);

    await tester.tap(find.text('Tambah kapal'));
    await tester.pumpAndSettle();
    expect(alamat(wadah), '/pengelola/kapal/tambah');
    expect(find.widgetWithText(BarAtas, 'Tambah kapal'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(alamat(wadah), '/pengelola/kapal');
    expect(find.widgetWithText(BarAtas, 'Kapal Saya'), findsOneWidget);
  });

  testWidgets('buka profil kapal, tombol kembali HP ke daftar', (tester) async {
    final wadah = await bukaDaftar(tester);

    await tester.tap(find.text('KM Sinar Laut Jaya'));
    await tester.pumpAndSettle();
    expect(alamat(wadah), '/pengelola/kapal/$idJaya');
    expect(find.widgetWithText(BarAtas, 'Profil kapal'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(alamat(wadah), '/pengelola/kapal');
    expect(find.widgetWithText(BarAtas, 'Kapal Saya'), findsOneWidget);
  });
}
