import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku_web/app/alamat.dart';
import 'package:nelayanku_web/data/galat.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

const _sutrisno = '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2002';

void main() {
  late LayananAkunPalsu akun;

  setUp(() => akun = LayananAkunPalsu());

  Map<String, String> angka(WidgetTester tester) {
    return {
      for (final kartu in tester.widgetList<KartuAngka>(
        find.byType(KartuAngka),
      ))
        kartu.label: kartu.nilai,
    };
  }

  testWidgets('jumlah akun contoh sesuai ADM-02', (tester) async {
    await bukaAlamat(tester, akun, ruteBeranda);

    expect(angka(tester), {
      'Nelayan · 1 aktif': '2',
      'Pengelola': '3',
      'Admin': '1',
      'Aktif': '4',
      'Nonaktif': '1',
      'Terkunci': '1',
    });
  });

  testWidgets('angkanya baru setelah akun berubah', (tester) async {
    await bukaAlamat(tester, akun, ruteAkun);
    await akun.ubahAktif(_sutrisno, aktif: false);
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();

    expect(angka(tester), containsPair('Nelayan · 0 aktif', '2'));
    expect(angka(tester), containsPair('Aktif', '3'));
    expect(angka(tester), containsPair('Nonaktif', '2'));
  });

  testWidgets('gagal dimuat lalu dicoba lagi', (tester) async {
    akun.galat = const FormatException('koneksi putus');
    await bukaAlamat(tester, akun, ruteBeranda);
    expect(find.text(GalatLayanan.gangguan.pesan), findsOneWidget);
    expect(find.byType(KartuAngka), findsNothing);

    akun.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.byType(KartuAngka), findsNWidgets(6));
  });

  testWidgets('aman di layar sempit dengan huruf dibesarkan', (tester) async {
    await bukaAlamat(
      tester,
      akun,
      ruteBeranda,
      layar: const Size(800, 600),
      skalaHuruf: 1.5,
    );

    expect(find.byType(KartuAngka), findsNWidgets(6));
    expect(tester.takeException(), isNull);
  });
}
