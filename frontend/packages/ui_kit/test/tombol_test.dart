import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

void main() {
  testWidgets('tombol bisa ditekan', (tester) async {
    var jumlah = 0;
    await pasang(tester, Tombol(label: 'Simpan', onTekan: () => jumlah++));

    await tester.tap(find.byType(Tombol));

    expect(jumlah, 1);
  });

  testWidgets('tombol yang sedang memuat tidak bisa ditekan', (tester) async {
    var jumlah = 0;
    await pasang(
      tester,
      Tombol(label: 'Simpan', memuat: true, onTekan: () => jumlah++),
    );

    await tester.tap(find.byType(Tombol));

    expect(jumlah, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
  });

  testWidgets('tombol tanpa aksi mati', (tester) async {
    await pasang(tester, const Tombol(label: 'Simpan', onTekan: null));

    expect(tester.widget<TextButton>(find.byType(TextButton)).enabled, isFalse);
  });

  for (final gaya in GayaTombol.values) {
    testWidgets('tinggi tombol ${gaya.name} sesuai Figma', (tester) async {
      await pasang(
        tester,
        Column(
          children: [
            Tombol(label: 'Besar', gaya: gaya, onTekan: () {}),
            Tombol(
              label: 'Sedang',
              gaya: gaya,
              ukuran: UkuranTombol.sedang,
              onTekan: () {},
            ),
          ],
        ),
      );

      final tombol = find.byType(TextButton);
      expect(tester.getSize(tombol.at(0)).height, 56);
      expect(tester.getSize(tombol.at(1)).height, 48);
    });
  }

  testWidgets('tinggi tombol tetap sama di browser komputer', (tester) async {
    await pasang(tester, Tombol(label: 'Masuk', onTekan: () {}));

    expect(tester.getSize(find.byType(TextButton)).height, 56);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('label panjang dengan huruf besar tidak terpotong', (
    tester,
  ) async {
    await pasang(
      tester,
      Tombol(
        label: 'Catat tangkapan dan perbarui stok ikan',
        ikon: Ikon.add,
        onTekan: () {},
      ),
      skalaHuruf: 2,
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(TextButton)).height, greaterThan(56));
  });
}
