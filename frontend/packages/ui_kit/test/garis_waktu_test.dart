import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

void main() {
  const garis = GarisWaktu(
    butir: [
      (judul: 'Pelabuhan Ambon', isi: 'Tiba 12 Des 2026', keterangan: null),
      (judul: 'Pelabuhan Benoa', isi: null, keterangan: '12 Jul 2026'),
    ],
  );

  testWidgets('urutannya sama dengan yang diberikan', (tester) async {
    await pasang(tester, garis);

    expect(find.text('Tiba 12 Des 2026'), findsOneWidget);
    expect(find.text('12 Jul 2026'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Pelabuhan Ambon')).dy,
      lessThan(tester.getTopLeft(find.text('Pelabuhan Benoa')).dy),
    );
  });

  testWidgets('aman saat huruf dibesarkan', (tester) async {
    await pasang(tester, garis, skalaHuruf: 2);
    expect(tester.takeException(), isNull);
  });
}
