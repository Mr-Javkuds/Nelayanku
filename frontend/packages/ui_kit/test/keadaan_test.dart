import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

void main() {
  testWidgets('keadaan kosong tanpa aksi tidak punya tombol', (tester) async {
    await pasang(
      tester,
      const KeadaanKosong(
        judul: 'Belum ada pelayaran aktif.',
        isi: 'Pelayaran dibuka oleh nelayan.',
      ),
    );

    expect(find.byType(Tombol), findsNothing);
  });

  testWidgets('keadaan kosong menjalankan aksinya', (tester) async {
    var jumlah = 0;
    await pasang(
      tester,
      KeadaanKosong(
        judul: 'Belum ada pelayaran',
        labelAksi: 'Buka pelayaran',
        onAksi: () => jumlah++,
      ),
    );

    await tester.tap(find.text('Buka pelayaran'));

    expect(jumlah, 1);
  });

  testWidgets('keadaan galat bisa dicoba lagi', (tester) async {
    var jumlah = 0;
    await pasang(
      tester,
      KeadaanGalat(isi: 'Periksa koneksi.', onCobaLagi: () => jumlah++),
    );

    await tester.tap(find.text('Coba lagi'));

    expect(jumlah, 1);
  });

  testWidgets('keadaan memuat terbaca oleh pembaca layar', (tester) async {
    final semantik = tester.ensureSemantics();
    await pasang(tester, const KeadaanMemuat());

    expect(find.byType(Kerangka), findsNWidgets(3));
    expect(find.bySemanticsLabel('Sedang memuat'), findsOneWidget);
    semantik.dispose();
  });

  testWidgets('semua ilustrasi bisa digambar', (tester) async {
    await pasang(
      tester,
      Column(children: [for (final g in Ilustrasi.values) GambarIlustrasi(g)]),
    );

    expect(tester.takeException(), isNull);
  });
}
