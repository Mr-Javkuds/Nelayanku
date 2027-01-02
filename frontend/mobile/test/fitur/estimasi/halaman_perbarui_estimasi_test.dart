import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/estimasi/halaman_perbarui_estimasi.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  final berangkat = DateTime(2026, 6, 3);
  final estimasiLama = DateTime(2026, 11, 15);
  final sekarang = DateTime(2026, 12, 21);

  Future<void> buka(
    WidgetTester tester, {
    required SimpanEstimasi onSimpan,
    VoidCallback? onKembali,
    DateTime? estimasiSaatIni,
    List<PerubahanEstimasi> riwayat = const [],
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: temaTerang(),
        home: HalamanPerbaruiEstimasi(
          idPelayaran: 'p1',
          estimasiSaatIni: estimasiSaatIni ?? estimasiLama,
          rencanaBerangkat: berangkat,
          riwayat: riwayat,
          sekarang: sekarang,
          onKembali: onKembali ?? () {},
          onSimpan: onSimpan,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan estimasi saat ini, lama terlambat, dan riwayat', (
    tester,
  ) async {
    await buka(
      tester,
      onSimpan: (_, _) async => null,
      riwayat: [
        (
          lama: DateTime.utc(2026, 10, 1),
          baru: DateTime.utc(2026, 11, 15),
          alasan: 'Cuaca buruk',
          waktu: DateTime.utc(2026, 10, 2),
          pelaku: 'Nelayan',
          peranPelaku: Peran.nelayan,
        ),
      ],
    );

    expect(find.text('Estimasi saat ini: 15 Nov 2026'), findsOneWidget);
    expect(find.text('Terlambat 36 hari'), findsOneWidget);
    expect(find.text('Riwayat estimasi'), findsOneWidget);
    expect(find.text('Cuaca buruk'), findsOneWidget);
  });

  testWidgets('menolak simpan bila estimasi dan alasan kosong', (tester) async {
    var dipanggil = false;
    await buka(
      tester,
      onSimpan: (_, _) async {
        dipanggil = true;
        return null;
      },
    );

    await tester.tap(find.widgetWithText(Tombol, 'Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Estimasi pulang wajib diisi.'), findsOneWidget);
    expect(find.text('Alasan perubahan wajib diisi.'), findsOneWidget);
    expect(dipanggil, isFalse);
  });

  testWidgets('menampilkan pesan galat bila onSimpan menolak', (tester) async {
    var kembali = false;
    await buka(
      tester,
      onKembali: () => kembali = true,
      onSimpan: (_, _) async => 'Estimasi tidak bisa disimpan.',
    );

    tester
        .widget<IsianTanggal>(find.byType(IsianTanggal))
        .onPilih(estimasiLama);
    await tester.enterText(find.byType(TextField), 'Cuaca buruk');
    await tester.tap(find.widgetWithText(Tombol, 'Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Estimasi tidak bisa disimpan.'), findsOneWidget);
    expect(kembali, isFalse);
  });

  testWidgets('menerima estimasi yang sudah lewat dan kembali saat berhasil', (
    tester,
  ) async {
    DateTime? tersimpan;
    String? alasanTersimpan;
    var kembali = false;
    await buka(
      tester,
      estimasiSaatIni: estimasiLama,
      onKembali: () => kembali = true,
      onSimpan: (baru, alasan) async {
        tersimpan = baru;
        alasanTersimpan = alasan;
        return null;
      },
    );

    tester
        .widget<IsianTanggal>(find.byType(IsianTanggal))
        .onPilih(estimasiLama);
    await tester.enterText(find.byType(TextField), 'Tangkapan belum cukup');
    await tester.tap(find.widgetWithText(Tombol, 'Simpan'));
    await tester.pumpAndSettle();

    expect(tersimpan, estimasiLama.toUtc());
    expect(alasanTersimpan, 'Tangkapan belum cukup');
    expect(kembali, isTrue);
    expect(find.text('Tersimpan di HP · menunggu sinkron'), findsOneWidget);
  });
}
