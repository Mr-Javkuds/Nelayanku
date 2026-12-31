import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/pantauan/halaman_pantauan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../kapal/bantuan_kapal.dart' show LayananKapalPalsu, idAbadi, idJaya;
import 'bantuan_pantauan.dart';

KapalSaya buatKapal(String id, String nama, {bool terlambat = false}) => (
  id: id,
  profil: (
    namaKapal: nama,
    nomorRegistrasi: null,
    pangkalan: 'Juwana',
    catatan: null,
  ),
  namaNakhoda: null,
  status: null,
  terlambat: terlambat,
);

void main() {
  late List<Object> aksi;

  setUp(() => aksi = []);

  Future<void> buka(
    WidgetTester tester, {
    LayananPantauanPalsu? layanan,
    LayananKapalPalsu? kapal,
    Size layar = const Size(390, 844),
    double skalaHuruf = 1,
  }) => bukaLayar(
    tester,
    HalamanPantauan(onPilihTab: aksi.add, onBuka: aksi.add),
    layanan: layanan,
    kapal: kapal,
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  testWidgets('pelayaran aktif di atas, sisanya di riwayat', (tester) async {
    await buka(tester);
    final contoh = LayananPantauanPalsu();
    final aktif = (await tester.runAsync(() => contoh.detail(idBerlayar)))!
        .pelayaran;
    final berangkat = formatTanggalJam(aktif.waktuBerangkat!.toLocal());

    expect(find.text('Estimasi pulang 28 Des 2026 · H-7'), findsOneWidget);
    expect(
      find.text('Berangkat $berangkat · Nakhoda Sutrisno'),
      findsOneWidget,
    );
    expect(find.text('Pulang 28 Mei 2026'), findsOneWidget);
    expect(find.text('Dibatalkan sebelum berangkat'), findsOneWidget);
    expect(find.text('hanya-baca'), findsNWidgets(2));

    double atas(String isi) => tester.getTopLeft(find.text(isi)).dy;
    expect(atas('Pelayaran PLY-2026-014'), lessThan(atas('Riwayat')));
    expect(atas('Pelayaran PLY-2026-009'), greaterThan(atas('Riwayat')));
  });

  testWidgets('hanya baca: tidak ada tombol tambah', (tester) async {
    await buka(tester);
    expect(find.text('Pelayaran PLY-2026-014'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byType(Tombol), findsNothing);
  });

  testWidgets('kartu dan menu bawah bisa ditekan', (tester) async {
    await buka(tester);
    await tekan(tester, find.text('Pelayaran PLY-2026-014'));
    await tekan(tester, find.text('Pelayaran PLY-2026-007'));
    await tester.tap(find.text('Laporan'));

    expect(aksi, [idBerlayar, idDibatalkan, 3]);
  });

  testWidgets('memilih kapal lain', (tester) async {
    await buka(tester);
    await tester.tap(find.text('KM Sinar Laut Jaya'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih kapal'), findsOneWidget);

    await tester.tap(find.text('KM Sinar Laut Abadi'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih kapal'), findsNothing);
    expect(find.text('KM Sinar Laut Abadi'), findsOneWidget);
    expect(find.text('Belum ada pelayaran'), findsOneWidget);
    expect(find.text('Pelayaran dibuka oleh nelayan.'), findsOneWidget);
  });

  testWidgets('satu kapal: judulnya bukan tombol', (tester) async {
    await buka(
      tester,
      kapal: LayananKapalPalsu(kapal: [buatKapal(idJaya, 'KM Jaya')]),
    );
    expect(find.text('KM Jaya'), findsNothing);
    expect(find.byIcon(Ikon.expandMore), findsNothing);
  });

  testWidgets('terlambat ditandai beserta jumlah kapalnya', (tester) async {
    await buka(
      tester,
      layanan: LayananPantauanPalsu(
        pelayaran: [
          buatDetail(
            estimasiPulang: DateTime.utc(2026, 11, 15, 5),
            terlambat: true,
          ),
        ],
      ),
      kapal: LayananKapalPalsu(
        kapal: [
          buatKapal(idJaya, 'KM Jaya', terlambat: true),
          buatKapal(idAbadi, 'KM Abadi'),
        ],
      ),
    );

    expect(find.widgetWithText(ChipStatus, 'Terlambat'), findsOneWidget);
    expect(
      find.text('Estimasi pulang 15 Nov 2026 · lewat 36 hari'),
      findsOneWidget,
    );
    expect(find.text('Lewat estimasi'), findsOneWidget);
    expect(find.widgetWithText(Badge, '1'), findsOneWidget);
  });

  testWidgets('persiapan belum punya batang kemajuan', (tester) async {
    await buka(
      tester,
      layanan: LayananPantauanPalsu(
        pelayaran: [buatDetail(status: StatusPelayaran.persiapan)],
      ),
    );
    expect(
      find.text('Rencana berangkat 2 Jun 2026 · Nakhoda Sutrisno'),
      findsOneWidget,
    );
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('belum punya kapal', (tester) async {
    await buka(tester, kapal: LayananKapalPalsu(kapal: []));
    await tekan(tester, find.text('Isi profil kapal'));
    expect(aksi, [4]);
  });

  testWidgets('gagal dimuat bisa dicoba lagi', (tester) async {
    final layanan = LayananPantauanPalsu()
      ..galat = const FormatException('rusak');
    await buka(tester, layanan: layanan);
    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);

    layanan.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Pelayaran PLY-2026-014'), findsOneWidget);
  });

  testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
    await buka(tester, layar: const Size(360, 640), skalaHuruf: 2);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Ikon.expandMore));
    await tester.pumpAndSettle();
    expect(find.text('Pilih kapal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
