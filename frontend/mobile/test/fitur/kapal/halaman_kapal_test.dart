import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/kapal/halaman_kapal.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_kapal.dart';

void main() {
  late List<String> dibuka;
  late List<int> tabDipilih;
  late int jumlahTambah;

  setUp(() {
    dibuka = [];
    tabDipilih = [];
    jumlahTambah = 0;
  });

  HalamanKapal halaman() => HalamanKapal(
    onPilihTab: tabDipilih.add,
    onTambah: () => jumlahTambah++,
    onBuka: dibuka.add,
  );

  testWidgets('menampilkan semua kapal Pengelola', (tester) async {
    await bukaLayar(tester, LayananKapalPalsu(), halaman());

    expect(find.text('Kapal Saya'), findsOneWidget);
    expect(find.text('KM Sinar Laut Jaya'), findsOneWidget);
    expect(find.text('GT.120 No. 4521/Ba\nNakhoda: Sutrisno'), findsOneWidget);
    expect(find.text('KM Sinar Laut Abadi'), findsOneWidget);
    expect(find.text('Belum ada nakhoda'), findsOneWidget);
    // Hanya kapal dengan pelayaran aktif yang punya status.
    expect(find.byType(ChipStatus), findsOneWidget);
    expect(find.text('Berlayar'), findsOneWidget);
    expect(tester.widget<MenuBawah>(find.byType(MenuBawah)).aktif, 4);
  });

  testWidgets('tanda Terlambat tampil di samping status', (tester) async {
    final layanan = LayananKapalPalsu(
      kapal: const [
        (
          id: idJaya,
          profil: (
            namaKapal: 'KM Sinar Laut Jaya',
            nomorRegistrasi: null,
            pangkalan: pangkalanBawaan,
            catatan: null,
          ),
          namaNakhoda: 'Sutrisno',
          status: StatusAktif.berlayar,
          terlambat: true,
        ),
      ],
    );
    await bukaLayar(tester, layanan, halaman());

    expect(find.text('Berlayar'), findsOneWidget);
    expect(find.widgetWithText(ChipStatus, 'Terlambat'), findsOneWidget);
  });

  testWidgets('kapal, tombol tambah, dan menu bawah bisa ditekan', (
    tester,
  ) async {
    await bukaLayar(tester, LayananKapalPalsu(), halaman());

    await tester.tap(find.text('KM Sinar Laut Abadi'));
    await tester.tap(find.text('Tambah kapal'));
    await tester.tap(find.text('Beranda'));

    expect(dibuka, [idAbadi]);
    expect(jumlahTambah, 1);
    expect(tabDipilih, [0]);
  });

  testWidgets('belum ada kapal', (tester) async {
    await bukaLayar(tester, LayananKapalPalsu(kapal: []), halaman());

    expect(find.text('Isi profil kapal untuk mulai'), findsOneWidget);
    expect(find.text('Tambah kapal'), findsNothing);

    await tester.tap(find.text('Isi profil kapal'));
    expect(jumlahTambah, 1);
  });

  testWidgets('gagal dimuat bisa dicoba lagi', (tester) async {
    final layanan = LayananKapalPalsu()
      ..galat = const FormatException('koneksi putus');
    await bukaLayar(tester, layanan, halaman());
    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);

    layanan.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('KM Sinar Laut Jaya'), findsOneWidget);
  });

  group('gagal dimuat ulang', () {
    Future<void> muatUlang(WidgetTester tester) async {
      ProviderScope.containerOf(tester.element(find.byType(HalamanKapal)))
          .invalidate(daftarKapalProvider);
      await tester.pumpAndSettle();
    }

    testWidgets('pesan tampil di atas daftar', (tester) async {
      final layanan = LayananKapalPalsu();
      await bukaLayar(tester, layanan, halaman());
      layanan.galat = const FormatException('koneksi putus');
      await muatUlang(tester);

      final pesan = find.text('Terjadi gangguan. Coba lagi nanti.');
      final kapal = find.text('KM Sinar Laut Jaya');
      expect(
        tester.getTopLeft(pesan).dy,
        lessThan(tester.getTopLeft(kapal).dy),
      );

      layanan.galat = null;
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(pesan, findsNothing);
      expect(kapal, findsOneWidget);
    });

    testWidgets('pesan tampil walau daftar terakhir kosong', (tester) async {
      final layanan = LayananKapalPalsu(kapal: []);
      await bukaLayar(tester, layanan, halaman());
      layanan.galat = const FormatException('koneksi putus');
      await muatUlang(tester);

      expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);
    });
  });

  testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
    await bukaLayar(
      tester,
      LayananKapalPalsu(),
      halaman(),
      layar: const Size(360, 640),
      skalaHuruf: 2,
    );

    expect(find.text('KM Sinar Laut Jaya'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
