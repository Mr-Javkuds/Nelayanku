import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

void main() {
  const garis = GarisTahap(
    tahap: [
      (label: '2 minggu', keterangan: '29 Nov 2026', tercapai: true),
      (label: '1 bulan', keterangan: '15 Des 2026', tercapai: true),
      (label: '2 bulan', keterangan: '14 Jan 2027', tercapai: false),
      (label: '3 bulan', keterangan: null, tercapai: false),
    ],
  );

  testWidgets('tahap yang tercapai bertanda centang dan dibacakan', (
    tester,
  ) async {
    await pasang(tester, garis);

    expect(find.byIcon(Ikon.check), findsNWidgets(2));
    expect(
      find.bySemanticsLabel('2 minggu, sudah, 29 Nov 2026'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('2 bulan, belum, 14 Jan 2027'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('3 bulan, belum'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('2 minggu')).dy,
      tester.getTopLeft(find.text('3 bulan')).dy,
    );
  });

  testWidgets('bersusun ke bawah saat huruf dibesarkan', (tester) async {
    await pasang(tester, garis, skalaHuruf: 2);

    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('2 minggu')).dy,
      lessThan(tester.getTopLeft(find.text('1 bulan')).dy),
    );
  });
}
