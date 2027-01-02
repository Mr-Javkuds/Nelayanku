import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/fitur/akun/halaman_akun_saya.dart';
import 'package:ui_kit/ui_kit.dart';

import '../fitur/pelayaran/bantuan_pelayaran.dart';

void main() {
  testWidgets('menu Nelayan membuka Akun saya lalu kembali', (tester) async {
    final wadah = buatWadah();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Akun saya'));
    await tester.pumpAndSettle();

    expect(wadah.read(ruterProvider).state.uri.path, '/nelayan/akun');
    expect(find.byType(HalamanAkunSaya), findsOneWidget);
    expect(find.widgetWithText(BarAtas, 'Akun saya'), findsOneWidget);
    expect(find.text('Nelayan'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(wadah.read(ruterProvider).state.uri.path, '/nelayan/beranda');
    expect(find.byType(HalamanAkunSaya), findsNothing);

    await tutupLayar(tester, wadah);
  });

  testWidgets('Nelayan ditolak membuka rute Akun saya Pengelola', (
    tester,
  ) async {
    final wadah = buatWadah();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    await tester.pumpAndSettle();

    wadah.read(ruterProvider).go('/pengelola/akun');
    await tester.pumpAndSettle();
    expect(wadah.read(ruterProvider).state.uri.path, '/nelayan/beranda');
    expect(find.byType(HalamanAkunSaya), findsNothing);

    await tutupLayar(tester, wadah);
  });

  test('pengalihan rute Akun saya menolak peran berbeda dan belum masuk', () {
    expect(alihkan(Peran.pengelola, '/nelayan/akun'), '/pengelola/beranda');
    expect(alihkan(Peran.nelayan, '/pengelola/akun'), '/nelayan/beranda');
    expect(alihkan(null, '/nelayan/akun'), ruteMasuk);
    expect(alihkan(null, '/pengelola/akun'), ruteMasuk);
    expect(alihkan(Peran.nelayan, '/nelayan/akun'), isNull);
    expect(alihkan(Peran.pengelola, '/pengelola/akun'), isNull);
  });
}
