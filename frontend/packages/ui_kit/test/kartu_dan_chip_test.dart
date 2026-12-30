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
