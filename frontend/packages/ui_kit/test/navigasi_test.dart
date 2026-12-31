import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

void main() {
  Widget barAtas({VoidCallback? onKembali, List<Widget> kanan = const []}) {
    return SizedBox(
      height: 64,
      child: BarAtas(
        judul: 'KM Sinar Laut Jaya',
        onKembali: onKembali,
        kanan: kanan,
      ),
    );
  }

  testWidgets('tombol kembali hanya ada bila aksinya diisi', (tester) async {
    await pasang(tester, barAtas());
    expect(find.byTooltip('Kembali'), findsNothing);

    var jumlah = 0;
    await pasang(tester, barAtas(onKembali: () => jumlah++));
    await tester.tap(find.byTooltip('Kembali'));
    expect(jumlah, 1);
  });

  testWidgets('judul bisa menjadi tombol pilihan', (tester) async {
    var jumlah = 0;
    await pasang(
      tester,
      SizedBox(
        height: 64,
        child: BarAtas(
          judul: 'KM Sinar Laut Jaya',
          onTekanJudul: () => jumlah++,
        ),
      ),
    );
    await tester.tap(find.byIcon(Ikon.expandMore));
    expect(jumlah, 1);

    await pasang(tester, barAtas());
    expect(find.byIcon(Ikon.expandMore), findsNothing);
  });

  testWidgets('tombol kembali tetap 48 saat tema dirapatkan', (tester) async {
    await pasang(
      tester,
      Theme(
        data: temaTerang().copyWith(visualDensity: VisualDensity.compact),
        child: barAtas(onKembali: () {}),
      ),
    );

    final ukuran = tester.getSize(find.byType(IconButton));
    expect(ukuran.width, greaterThanOrEqualTo(Sentuh.minimal));
    expect(ukuran.height, greaterThanOrEqualTo(Sentuh.minimal));
  });

  testWidgets('bar atas muat bersama lencana saat huruf dibesarkan', (
    tester,
  ) async {
    await pasang(
      tester,
      barAtas(
        onKembali: () {},
        kanan: const [LencanaSinkron(KeadaanSinkron.menunggu, menunggu: 3)],
      ),
      skalaHuruf: 2,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('3 menunggu'), findsOneWidget);
  });

  testWidgets('menu bawah mengirim urutan tujuan yang ditekan', (tester) async {
    int? dipilih;
    await pasang(
      tester,
      MenuBawah(
        tujuan: TujuanMenu.nelayan,
        aktif: 0,
        onPilih: (urutan) => dipilih = urutan,
      ),
    );

    await tester.tap(find.text('Catatan'));

    expect(dipilih, 3);
    expect(tester.getSize(find.byType(MenuBawah)).height, 80);
  });

  testWidgets('hanya tujuan aktif yang bertanda', (tester) async {
    await pasang(
      tester,
      MenuBawah(tujuan: TujuanMenu.pengelola, aktif: 2, onPilih: (_) {}),
    );

    Color? warna(String label) =>
        tester.widget<Text>(find.text(label)).style!.color;
    expect(warna('Terlambat'), Warna.onSurface);
    expect(warna('Beranda'), Warna.onSurfaceVariant);
  });

  testWidgets('angka menu tampil hanya bila lebih dari nol', (tester) async {
    await pasang(
      tester,
      MenuBawah(
        tujuan: const [
          TujuanMenu(ikon: Ikon.home, label: 'Beranda'),
          TujuanMenu(ikon: Ikon.sync, label: 'Sinkron', angka: 3),
        ],
        aktif: 0,
        onPilih: (_) {},
      ),
    );

    expect(find.text('3'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('menu bawah aman saat huruf dibesarkan', (tester) async {
    await pasang(
      tester,
      MenuBawah(tujuan: TujuanMenu.nelayan, aktif: 1, onPilih: (_) {}),
      skalaHuruf: 2,
    );

    expect(tester.takeException(), isNull);
  });
}
