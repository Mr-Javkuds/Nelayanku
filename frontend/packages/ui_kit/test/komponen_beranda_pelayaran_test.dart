import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

void main() {
  testWidgets('TombolAksiCepat merender varian utama dan biasa serta tap', (
    tester,
  ) async {
    var ditekanUtama = 0;
    var ditekanBiasa = 0;

    await pasang(
      tester,
      Column(
        spacing: Jarak.md,
        children: [
          TombolAksiCepat(
            ikon: Ikon.setMeal,
            label: '+ Tangkapan',
            utama: true,
            onTekan: () => ditekanUtama++,
          ),
          TombolAksiCepat(
            ikon: Ikon.sell,
            label: '+ Penjualan',
            onTekan: () => ditekanBiasa++,
          ),
        ],
      ),
    );

    final teksUtama = tester.widget<Text>(find.text('+ Tangkapan'));
    final teksBiasa = tester.widget<Text>(find.text('+ Penjualan'));
    expect(teksUtama.style!.color, Warna.onPrimary);
    expect(teksBiasa.style!.color, Warna.onSurface);

    final materialUtama = tester.widget<Material>(
      find.descendant(
        of: find.widgetWithText(TombolAksiCepat, '+ Tangkapan'),
        matching: find.byType(Material),
      ),
    );
    final materialBiasa = tester.widget<Material>(
      find.descendant(
        of: find.widgetWithText(TombolAksiCepat, '+ Penjualan'),
        matching: find.byType(Material),
      ),
    );
    expect(materialUtama.color, Warna.primary);
    expect(materialBiasa.color, Warna.surfaceContainerLowest);

    await tester.tap(find.text('+ Tangkapan'));
    await tester.tap(find.text('+ Penjualan'));
    expect(ditekanUtama, 1);
    expect(ditekanBiasa, 1);
  });

  testWidgets(
    'KartuRingkasPelayaran dan BilahProgresPelayaran normal vs peringatan',
    (tester) async {
      var jumlahKetuk = 0;

      await pasang(
        tester,
        Column(
          spacing: Jarak.md,
          children: [
            KartuRingkasPelayaran(
              judul: 'PLY-2026-014',
              status: TandaStatus.berlayar,
              barisInfo: const [
                (
                  ikon: Ikon.event,
                  teks: 'Estimasi pulang 10 Jan',
                  kecil: false,
                ),
              ],
              progres: 0.5,
              onTekan: () => jumlahKetuk++,
            ),
            const KartuRingkasPelayaran(
              judul: 'PLY-2026-015',
              status: TandaStatus.berlayar,
              chipTambahan: [ChipLabel('hanya-baca', nada: NadaLabel.info)],
              barisInfo: [
                (ikon: Ikon.event, teks: 'Terlewat 2 hari', kecil: true),
              ],
              progres: 1.5,
              terlambat: true,
            ),
            const KartuRingkasPelayaran(
              judul: 'PLY-2026-016',
              status: TandaStatus.persiapan,
              barisInfo: [],
            ),
          ],
        ),
      );

      expect(find.text('PLY-2026-014'), findsOneWidget);
      expect(find.text('hanya-baca'), findsOneWidget);
      expect(find.byType(BilahProgresPelayaran), findsNWidgets(2));

      final kotakProgres = tester
          .widgetList<FractionallySizedBox>(find.byType(FractionallySizedBox))
          .toList();
      expect(kotakProgres[0].widthFactor, 0.5);
      expect(kotakProgres[1].widthFactor, 1.0);

      final isiNormal = kotakProgres[0].child! as Container;
      final isiTerlambat = kotakProgres[1].child! as Container;
      expect((isiNormal.decoration! as BoxDecoration).color, Warna.primary);
      expect((isiTerlambat.decoration! as BoxDecoration).color, Warna.warning);

      await tester.tap(find.text('PLY-2026-014'));
      expect(jumlahKetuk, 1);
    },
  );

  testWidgets('KartuSorotanKeuangan membedakan laba dan rugi serta tap', (
    tester,
  ) async {
    var lihatLaba = 0;
    var lihatRugi = 0;

    await pasang(
      tester,
      Column(
        spacing: Jarak.md,
        children: [
          KartuSorotanKeuangan(
            nilai: 2500000,
            onLihatRincian: () => lihatLaba++,
          ),
          KartuSorotanKeuangan(
            nilai: -750000,
            onLihatRincian: () => lihatRugi++,
          ),
        ],
      ),
    );

    expect(find.text('Laba sementara'), findsOneWidget);
    expect(find.text('Rugi sementara'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text(formatRupiah(2500000))).style!.color,
      Warna.onSurface,
    );
    expect(
      tester.widget<Text>(find.text(formatRupiah(-750000))).style!.color,
      Warna.error,
    );

    await tester.tap(find.text('Laba sementara'));
    await tester.tap(find.text('Rugi sementara'));
    expect(lihatLaba, 1);
    expect(lihatRugi, 1);
  });
}
