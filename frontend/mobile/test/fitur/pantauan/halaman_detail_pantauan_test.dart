import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/pantauan/halaman_detail_pantauan.dart';
import 'package:nelayanku/fitur/pantauan/isi_tab_pantauan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_pantauan.dart';

void main() {
  late List<String> aksi;

  setUp(() => aksi = []);

  Future<void> buka(
    WidgetTester tester, {
    String id = idBerlayar,
    LayananPantauanPalsu? layanan,
    LayananUsulanPalsu? usulan,
    Size layar = const Size(390, 844),
    double skalaHuruf = 1,
  }) => bukaLayar(
    tester,
    HalamanDetailPantauan(
      id: id,
      onKembali: () => aksi.add('kembali'),
      onPerbaruiEstimasi: () => aksi.add('estimasi'),
    ),
    layanan: layanan,
    usulan: usulan,
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  Future<void> bukaTab(WidgetTester tester, TabPantauan tab) => tekan(
    tester,
    find.descendant(of: find.byType(TabKapsul), matching: find.text(tab.label)),
  );

  testWidgets('ringkasan pelayaran yang sedang berlayar', (tester) async {
    await buka(tester);
    final diterima = formatTanggalJam(
      DateTime.utc(2026, 12, 21, 0, 45).toLocal(),
    );

    expect(find.text('PLY-2026-014'), findsOneWidget);
    expect(find.text('hanya-baca'), findsOneWidget);
    expect(
      find.text('Penjualan Cakalang 500 kg di Pelabuhan Ambon.'),
      findsOneWidget,
    );
    expect(find.text('Data terakhir diterima $diterima'), findsOneWidget);
    expect(find.text('Sutrisno'), findsOneWidget);
    expect(find.text('28 Des 2026 (H-7)'), findsOneWidget);
    expect(find.text('–'), findsOneWidget);

    await tekan(tester, find.text('Perbarui estimasi'));
    await tester.tap(find.byTooltip('Kembali'));
    expect(aksi, ['estimasi', 'kembali']);
  });

  testWidgets('persinggahan tampil lebih dulu, dari yang terbaru', (
    tester,
  ) async {
    await buka(tester);
    expect(
      find.text('Tiba 12 Des 2026 · masih singgah\nJual cakalang, isi es.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Tiba 2 Sep 2026 – berangkat 3 Sep 2026'),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.text('Pelabuhan Ambon')).dy,
      lessThan(tester.getTopLeft(find.text('Pelabuhan Benoa')).dy),
    );
    // Datanya belum ada di kontrak, jadi tidak boleh ditampilkan.
    expect(find.textContaining('Dicatat'), findsNothing);
  });

  testWidgets('isi tab yang datanya dari detail', (tester) async {
    await buka(tester);

    await bukaTab(tester, TabPantauan.checklist);
    expect(find.text('Solar 8.000 liter'), findsOneWidget);
    expect(
      find.text('Obat\nDibeli di Pelabuhan Benoa saat transit.'),
      findsOneWidget,
    );
    expect(find.text('dikecualikan'), findsOneWidget);

    await bukaTab(tester, TabPantauan.tangkapan);
    expect(find.text('1.200 kg'), findsOneWidget);
    expect(find.text('2.370 kg'), findsOneWidget);
    expect(find.text('Tongkol 400 kg'), findsOneWidget);
    expect(find.text('17 Des 2026 · Laut Banda'), findsOneWidget);

    await bukaTab(tester, TabPantauan.penjualan);
    expect(find.text('Cakalang 500 kg × Rp22.000'), findsOneWidget);
    expect(find.text('Rp11.000.000'), findsOneWidget);
    expect(
      find.text('18 Des 2026 · Pelabuhan Ambon · UD Samudra Ambon'),
      findsOneWidget,
    );

    await bukaTab(tester, TabPantauan.riwayatEstimasi);
    expect(find.text('15 Nov 2026 → 28 Des 2026'), findsOneWidget);
    expect(find.text('16 Des 2026 · Budi Hartono'), findsOneWidget);
    expect(find.text('Estimasi awal: 30 Sep 2026'), findsOneWidget);
    expect(find.text('Dicatat saat pelayaran dibuka.'), findsOneWidget);
  });

  testWidgets('ikon tangkapan berwarna menurut jenis ikannya', (tester) async {
    await buka(tester);
    await bukaTab(tester, TabPantauan.tangkapan);

    Color? warnaIkon(String judul) => tester
        .widget<Icon>(
          find.descendant(
            of: find.widgetWithText(BarisDaftar, judul),
            matching: find.byIcon(Ikon.setMeal),
          ),
        )
        .color;

    expect(warnaIkon('Tongkol 400 kg'), Warna.tertiary);
    expect(warnaIkon('Cakalang 650 kg'), Warna.primary);
  });

  testWidgets('isi tab yang kontraknya masih usulan', (tester) async {
    await buka(tester);

    await bukaTab(tester, TabPantauan.perbekalan);
    expect(find.text('Solar · 1.200 liter'), findsOneWidget);
    expect(find.text('BBM · minimum 1.500 liter'), findsOneWidget);
    expect(find.text('stok rendah'), findsNWidgets(2));

    await bukaTab(tester, TabPantauan.perawatan);
    expect(find.text('Servis mesin bantu'), findsOneWidget);
    expect(find.text('H-3'), findsOneWidget);
    expect(find.text('Rp2.750.000'), findsOneWidget);

    await bukaTab(tester, TabPantauan.biaya);
    expect(find.text('14 Jul 2026 · Isi solar di Benoa'), findsOneWidget);
    expect(find.text('Belum dialokasikan'), findsOneWidget);
    expect(find.text('Rp3.200.000'), findsOneWidget);

    await bukaTab(tester, TabPantauan.labaRugi);
    expect(find.text('Laba'), findsOneWidget);
    expect(find.text('Rp90.000.000'), findsOneWidget);
    expect(find.text('−Rp55.000.000'), findsOneWidget);
    expect(find.text('sementara (pelayaran belum ditutup)'), findsOneWidget);
  });

  testWidgets('rugi dan data yang perlu dicek', (tester) async {
    await buka(
      tester,
      usulan: LayananUsulanPalsu()
        ..angka = (
          pendapatan: 10000000,
          biayaOperasional: 14000000,
          biayaPerawatan: 1000000,
          labaRugi: -5000000,
          biayaUmum: 0,
          isFinal: false,
          perluDicek: true,
        ),
    );
    await bukaTab(tester, TabPantauan.labaRugi);

    expect(find.text('Rugi'), findsOneWidget);
    expect(find.text('Rp5.000.000'), findsOneWidget);
    expect(find.textContaining('Data perlu dicek'), findsOneWidget);
  });

  testWidgets('satu tab yang gagal tidak merusak bagian lain', (tester) async {
    final usulan = LayananUsulanPalsu()..galat = const FormatException('x');
    await buka(tester, usulan: usulan);
    await bukaTab(tester, TabPantauan.biaya);
    expect(find.text('Bahan bakar'), findsOneWidget);
    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);

    await bukaTab(tester, TabPantauan.perawatan);
    expect(find.text('Ganti impeller pompa air'), findsOneWidget);
    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);

    usulan.galat = null;
    await tekan(tester, find.text('Coba lagi'));
    expect(find.text('Servis mesin bantu'), findsOneWidget);
  });

  testWidgets('pelayaran selesai hanya bisa dibaca', (tester) async {
    await buka(tester, id: idSelesai);

    expect(
      find.text('Pelayaran sudah selesai. Semua data hanya bisa dibaca.'),
      findsOneWidget,
    );
    expect(find.text('Perbarui estimasi'), findsNothing);
    expect(find.text('Kapal sudah pulang. Pelayaran ditutup.'), findsOneWidget);
    // Nakhoda kapal sekarang belum tentu nakhoda pelayaran itu.
    expect(find.text('Nakhoda'), findsNothing);
    expect(find.text('25 Mei 2026'), findsOneWidget);
    expect(find.textContaining('masih singgah'), findsNothing);

    await bukaTab(tester, TabPantauan.labaRugi);
    expect(find.text('final (pelayaran sudah ditutup)'), findsOneWidget);
    await bukaTab(tester, TabPantauan.perawatan);
    expect(find.text('Belum ada perawatan'), findsOneWidget);
  });

  testWidgets('pelayaran dibatalkan menyebut alasannya', (tester) async {
    await buka(
      tester,
      layanan: LayananPantauanPalsu(
        pelayaran: [
          buatDetail(
            id: idDibatalkan,
            status: StatusPelayaran.dibatalkan,
            alasanBatal: 'Cuaca buruk.',
          ),
        ],
      ),
      id: idDibatalkan,
    );
    expect(
      find.text('Pelayaran dibatalkan sebelum berangkat. Alasan: Cuaca buruk.'),
      findsOneWidget,
    );
    expect(find.text('Perbarui estimasi'), findsNothing);
    await bukaTab(tester, TabPantauan.labaRugi);
    expect(find.text('final (pelayaran dibatalkan)'), findsOneWidget);
    expect(find.textContaining('sementara'), findsNothing);
  });

  testWidgets('pelayaran tanpa catatan', (tester) async {
    await buka(
      tester,
      layanan: LayananPantauanPalsu(
        pelayaran: [buatDetail(terlambat: true)],
        estimasi: const {},
      ),
    );
    expect(find.widgetWithText(ChipStatus, 'Terlambat'), findsOneWidget);
    expect(find.text('Belum ada catatan.'), findsOneWidget);
    expect(find.text('Belum ada data dari HP nelayan'), findsOneWidget);
    expect(find.text('Belum ada persinggahan'), findsOneWidget);

    for (final (tab, pesan) in const [
      (TabPantauan.checklist, 'Belum ada checklist'),
      (TabPantauan.tangkapan, 'Belum ada tangkapan'),
      (TabPantauan.penjualan, 'Belum ada penjualan'),
      (TabPantauan.biaya, 'Belum ada biaya'),
      (TabPantauan.riwayatEstimasi, 'Belum ada riwayat estimasi'),
    ]) {
      await bukaTab(tester, tab);
      expect(find.text(pesan), findsOneWidget);
    }
  });

  testWidgets('gagal dimuat dan tidak ditemukan', (tester) async {
    final layanan = LayananPantauanPalsu()
      ..galat = const FormatException('rusak');
    await buka(tester, layanan: layanan);
    expect(find.text('Detail pelayaran'), findsOneWidget);

    layanan.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('PLY-2026-014'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await buka(tester, id: 'tidak-ada');
    expect(find.text('Data tidak ditemukan.'), findsOneWidget);
  });

  testWidgets('semua tab aman di layar kecil dengan huruf dibesarkan', (
    tester,
  ) async {
    await buka(tester, layar: const Size(360, 640), skalaHuruf: 2);
    for (final tab in TabPantauan.values) {
      await bukaTab(tester, tab);
      expect(tester.takeException(), isNull, reason: tab.label);
    }
  });
}
