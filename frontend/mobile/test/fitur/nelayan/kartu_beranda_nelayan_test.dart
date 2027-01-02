import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/data/beranda_nelayan_lokal.dart';
import 'package:nelayanku/fitur/nelayan/kartu_beranda_nelayan.dart';
import 'package:nelayanku/fitur/perawatan/perawatan.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  Future<void> buka(
    WidgetTester tester, {
    required DataBerandaNelayan data,
    VoidCallback? onStok,
    VoidCallback? onPerbekalan,
    VoidCallback? onPerawatan,
    VoidCallback? onKeuangan,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: temaTerang(),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(Jarak.tepiLayar),
            child: KartuBerandaNelayan(
              data: data,
              onStok: onStok ?? () {},
              onPerbekalan: onPerbekalan ?? () {},
              onPerawatan: onPerawatan ?? () {},
              onKeuangan: onKeuangan ?? () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan data kosong tanpa stok ikan dan keuangan', (
    tester,
  ) async {
    await buka(
      tester,
      data: (
        keadaan: KeadaanBeranda.kosong,
        pelayaranAktif: null,
        selisihHari: null,
        checklistBelumSiap: 0,
        stokIkan: const [],
        perbekalanStokRendah: const [],
        perawatanTerdekat: null,
        labaRugi: null,
      ),
    );

    expect(find.text('Stok ikan di kapal'), findsNothing);
    expect(find.text('Stok perbekalan cukup.'), findsOneWidget);
    expect(find.text('Belum ada perawatan terjadwal.'), findsOneWidget);
    expect(find.text('Laba sementara'), findsNothing);
  });

  testWidgets(
    'menampilkan keempat kartu saat berlayar dan meneruskan ketukan',
    (tester) async {
      final diketuk = <String>[];
      await buka(
        tester,
        onStok: () => diketuk.add('stok'),
        onPerbekalan: () => diketuk.add('perbekalan'),
        onPerawatan: () => diketuk.add('perawatan'),
        onKeuangan: () => diketuk.add('keuangan'),
        data: (
          keadaan: KeadaanBeranda.berlayar,
          pelayaranAktif: null,
          selisihHari: 7,
          checklistBelumSiap: 0,
          stokIkan: const [
            (namaIkan: 'Tongkol', stokX100: 120000),
            (namaIkan: 'Cakalang', stokX100: 35050),
          ],
          perbekalanStokRendah: const [
            (
              idLokal: 'b1',
              isian: (
                nama: 'Solar',
                kategori: 'BBM',
                satuan: 'liter',
                minimumX100: 50000,
              ),
              stokX100: 20000,
              diubahOleh: null,
              diubahPada: null,
            ),
          ],
          perawatanTerdekat: (
            idLokal: 'r1',
            isian: (
              jenis: JenisPerawatan.rutin,
              tanggal: DateTime(2026, 12, 1),
              deskripsi: 'Servis mesin bantu',
              biaya: 0,
              status: StatusPerawatan.terjadwal,
              jadwalBerikutnya: DateTime(2026, 12, 24),
              pelayaran: null,
            ),
          ),
          labaRugi: (
            pendapatan: 100000000,
            biayaOperasional: 10000000,
            biayaPerawatan: 0,
            labaRugi: 90000000,
            biayaUmum: 0,
            isFinal: false,
            perluDicek: false,
          ),
        ),
      );

      expect(find.text('Stok ikan di kapal'), findsOneWidget);
      expect(find.text('Tongkol'), findsOneWidget);
      expect(find.text('Cakalang'), findsOneWidget);
      expect(find.text('1.200 kg'), findsOneWidget);
      expect(find.text('350,5 kg'), findsOneWidget);
      // Total penjumlahan di header kartu (1.200 + 350,5 = 1.550,5 kg).
      expect(find.text('1.550,5 kg'), findsOneWidget);
      expect(find.text('1 perbekalan stok rendah'), findsOneWidget);
      expect(find.text('Solar'), findsOneWidget);
      expect(
        find.text('Perawatan terdekat: 24 Des 2026 – Servis mesin bantu'),
        findsOneWidget,
      );
      expect(find.text('Laba sementara'), findsOneWidget);
      expect(find.text('sementara'), findsOneWidget);
      expect(
        tester.widget<ChipLabel>(find.byType(ChipLabel)).nada,
        NadaLabel.netral,
      );
      expect(find.text('Rp90.000.000'), findsOneWidget);
      expect(
        find.text('Dihitung otomatis dari catatan pelayaran ini'),
        findsOneWidget,
      );

      await tester.tap(find.text('Tongkol'));
      await tester.tap(find.text('1 perbekalan stok rendah'));
      await tester.tap(find.textContaining('Perawatan terdekat:'));
      await tester.tap(find.text('Lihat rincian'));
      expect(diketuk, ['stok', 'perbekalan', 'perawatan', 'keuangan']);
    },
  );

  testWidgets('rugi sementara tampil dengan label Rugi dan warna error', (
    tester,
  ) async {
    await buka(
      tester,
      data: (
        keadaan: KeadaanBeranda.berlayar,
        pelayaranAktif: null,
        selisihHari: 2,
        checklistBelumSiap: 0,
        stokIkan: const [],
        perbekalanStokRendah: const [],
        perawatanTerdekat: null,
        labaRugi: (
          pendapatan: 1000000,
          biayaOperasional: 5000000,
          biayaPerawatan: 0,
          labaRugi: -4000000,
          biayaUmum: 0,
          isFinal: false,
          perluDicek: false,
        ),
      ),
    );

    expect(find.text('Rugi sementara'), findsOneWidget);
    final angka = tester.widget<Text>(find.text(formatRupiah(-4000000)));
    expect(angka.style?.color, Warna.error);
  });

  testWidgets('laba sementara bernilai 0 memakai label Laba dan warna netral', (
    tester,
  ) async {
    await buka(
      tester,
      data: (
        keadaan: KeadaanBeranda.berlayar,
        pelayaranAktif: null,
        selisihHari: 2,
        checklistBelumSiap: 0,
        stokIkan: const [],
        perbekalanStokRendah: const [],
        perawatanTerdekat: null,
        labaRugi: (
          pendapatan: 1000000,
          biayaOperasional: 1000000,
          biayaPerawatan: 0,
          labaRugi: 0,
          biayaUmum: 0,
          isFinal: false,
          perluDicek: false,
        ),
      ),
    );

    expect(find.text('Laba sementara'), findsOneWidget);
    expect(find.text('Rugi sementara'), findsNothing);
    final angka = tester.widget<Text>(find.text(formatRupiah(0)));
    expect(angka.style?.color, Warna.onSurface);
  });
}
