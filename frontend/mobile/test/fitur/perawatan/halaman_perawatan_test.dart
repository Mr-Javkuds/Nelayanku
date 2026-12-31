import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/perawatan/halaman_perawatan.dart';
import 'package:nelayanku/fitur/perawatan/perawatan.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_perawatan.dart';

void main() {
  late LayananPerawatanPalsu layanan;
  late List<String> aksi;

  setUp(() {
    layanan = LayananPerawatanPalsu();
    aksi = [];
  });

  Future<void> buka(
    WidgetTester tester, {
    Size layar = const Size(390, 844),
    double skalaHuruf = 1,
  }) => bukaLayar(
    tester,
    layanan,
    HalamanPerawatan(
      onKembali: () => aksi.add('kembali'),
      onCatat: () => aksi.add('catat'),
      onBuka: (id) => aksi.add(id),
    ),
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  testWidgets('memisahkan jadwal dan riwayat', (tester) async {
    await buka(tester);

    expect(find.text('Servis mesin bantu'), findsOneWidget);
    expect(find.text('24 Des 2026 · Rutin'), findsOneWidget);
    expect(find.widgetWithText(ChipLabel, 'terjadwal'), findsOneWidget);
    expect(find.text('Ganti impeller pompa air'), findsOneWidget);
    expect(find.text('3 Sep 2026 · Perbaikan · Rp2.750.000'), findsOneWidget);
    expect(find.widgetWithText(ChipLabel, 'selesai'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Servis mesin bantu')).dy,
      lessThan(tester.getTopLeft(find.text('Riwayat')).dy),
    );
  });

  testWidgets('baris dan tombol tambah bisa ditekan', (tester) async {
    await buka(tester);
    await tester.tap(find.text('Ganti impeller pompa air'));
    await tester.tap(find.byTooltip('Catat perawatan'));
    await tester.tap(find.byTooltip('Kembali'));

    expect(aksi, [idImpeller, 'catat', 'kembali']);
  });

  testWidgets('bagian yang kosong tidak tampil', (tester) async {
    layanan = LayananPerawatanPalsu(
      isi: (
        catatan: [
          (idLokal: 'a', isian: buatIsian(status: StatusPerawatan.selesai)),
        ],
        pelayaranAktif: null,
      ),
    );
    await buka(tester);

    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Terjadwal'), findsNothing);
  });

  testWidgets('belum ada catatan', (tester) async {
    layanan = LayananPerawatanPalsu(
      isi: (catatan: const [], pelayaranAktif: null),
    );
    await buka(tester);

    expect(find.text('Belum ada catatan perawatan'), findsOneWidget);
    await tester.tap(find.byTooltip('Catat perawatan'));
    expect(aksi, ['catat']);
  });

  testWidgets('gagal dimuat bisa dicoba lagi', (tester) async {
    layanan.galat = const FormatException('berkas rusak');
    await buka(tester);
    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);

    layanan.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Servis mesin bantu'), findsOneWidget);
  });

  testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
    await buka(tester, layar: const Size(360, 640), skalaHuruf: 2);

    // Tandanya pindah ke bawah tulisan karena tidak muat di samping.
    expect(find.byType(ChipLabel), findsNothing);
    expect(find.text('24 Des 2026 · Rutin\nterjadwal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
