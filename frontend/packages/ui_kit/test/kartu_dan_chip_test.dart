import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

void main() {
  testWidgets('kartu bisa ditekan', (tester) async {
    var jumlah = 0;
    await pasang(
      tester,
      Kartu(onTekan: () => jumlah++, child: const Text('KM Sinar Laut Jaya')),
    );

    await tester.tap(find.text('KM Sinar Laut Jaya'));

    expect(jumlah, 1);
  });

  testWidgets('kartu angka memakai warna nadanya', (tester) async {
    await pasang(
      tester,
      Column(
        children: [
          for (final nada in NadaAngka.values)
            KartuAngka(
              ikon: Ikon.lock,
              nilai: '${nada.index}',
              label: nada.name,
              nada: nada,
            ),
        ],
      ),
      skalaHuruf: 2,
    );

    for (final nada in NadaAngka.values) {
      final angka = tester.widget<Text>(find.text('${nada.index}'));
      expect(angka.style!.color, nada.tulisan);
      expect(find.text(nada.name), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('chip selalu bertuliskan statusnya', (tester) async {
    await pasang(
      tester,
      Column(
        children: [for (final tanda in TandaStatus.values) ChipStatus(tanda)],
      ),
    );

    for (final tanda in TandaStatus.values) {
      final teks = tester.widget<Text>(find.text(tanda.label));
      expect(teks.style!.color, tanda.tulisan);
    }
    expect(find.byIcon(Ikon.schedule), findsOneWidget);
  });

  test('warna chip mengikuti design system', () {
    expect(TandaStatus.dibatalkan.tulisan, Warna.onSurfaceVariant);
    expect(TandaStatus.dibatalkan.latar, Warna.surfaceContainer);
    expect(TandaStatus.terlambat.tulisan, Warna.warning);
    expect(TandaStatus.terlambat.latar, Warna.warningContainer);
  });
}
