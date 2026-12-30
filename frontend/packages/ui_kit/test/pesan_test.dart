import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

void main() {
  testWidgets('banner batas fungsi memakai teks D05', (tester) async {
    await pasang(tester, const BannerBatasFungsi());

    expect(
      find.text('Aplikasi ini alat bantu administrasi, bukan GPS.'),
      findsOneWidget,
    );
  });

  testWidgets('seluruh banner bisa ditekan bila ada aksinya', (tester) async {
    var jumlah = 0;
    await pasang(
      tester,
      BannerPesan(
        'Gagal sinkron.',
        nada: NadaBanner.galat,
        aksi: 'Coba lagi',
        onAksi: () => jumlah++,
      ),
    );

    await tester.tap(find.text('Gagal sinkron.'));

    expect(jumlah, 1);
    expect(
      tester.getSize(find.byType(BannerPesan)).height,
      greaterThanOrEqualTo(Sentuh.minimal),
    );
  });

  testWidgets('pesan singkat baru menggantikan yang lama', (tester) async {
    await pasang(
      tester,
      Builder(
        builder: (context) => Column(
          children: [
            for (final pesan in ['Pertama', 'Kedua'])
              Tombol(
                label: 'Tampilkan $pesan',
                onTekan: () => tampilkanPesanSingkat(context, pesan),
              ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Tampilkan Pertama'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Tampilkan Kedua'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Pertama'), findsNothing);
    expect(find.text('Kedua'), findsOneWidget);
  });

  group('konfirmasi', () {
    late List<bool> jawaban;

    Future<void> buka(WidgetTester tester, {double skalaHuruf = 1}) async {
      jawaban = [];
      await pasang(
        tester,
        Builder(
          builder: (context) => Tombol(
            label: 'Buka',
            onTekan: () async => jawaban.add(
              await tanyaKonfirmasi(
                context,
                judul: 'Batalkan pelayaran?',
                isi: 'Pelayaran ditandai Dibatalkan.',
                labelSetuju: 'Batalkan pelayaran',
                bahaya: true,
              ),
            ),
          ),
        ),
        skalaHuruf: skalaHuruf,
      );
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();
    }

    testWidgets('setuju', (tester) async {
      await buka(tester);
      await tester.tap(find.text('Batalkan pelayaran'));
      await tester.pumpAndSettle();
      expect(jawaban, [true]);
    });

    testWidgets('kembali dianggap batal', (tester) async {
      await buka(tester);
      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();
      expect(jawaban, [false]);
    });

    testWidgets('menekan di luar dialog dianggap batal', (tester) async {
      await buka(tester);
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(jawaban, [false]);
    });

    testWidgets('tombol kembali HP dianggap batal', (tester) async {
      await buka(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(DialogKonfirmasi), findsNothing);
      expect(jawaban, [false]);
    });

    testWidgets('aman saat huruf dibesarkan', (tester) async {
      await buka(tester, skalaHuruf: 2);
      expect(tester.takeException(), isNull);
    });
  });
}
