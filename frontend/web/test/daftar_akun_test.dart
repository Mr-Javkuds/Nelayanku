import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku_web/app/alamat.dart';
import 'package:nelayanku_web/fitur/akun/halaman_detail_akun.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

void main() {
  /// Mengetik lalu menunggu lewat jeda pencarian.
  Future<void> cari(WidgetTester tester, String teks) async {
    await tester.enterText(find.byType(TextField), teks);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
  }

  bool aktif(WidgetTester tester, String label) {
    return tester.widget<Tombol>(find.widgetWithText(Tombol, label)).onTekan !=
        null;
  }

  testWidgets('menampilkan akun contoh sesuai ADM-03', (tester) async {
    await bukaAlamat(tester, LayananAkunPalsu(), ruteAkun);

    for (final teks in [
      'budi.pengelola',
      'sutrisno.nakhoda',
      'wati.pengelola',
      'joko.lama',
      'admin.sistem',
      'rudi.pengelola',
      'Rudi Santoso',
      'Nonaktif',
      'Terkunci hingga 09.45',
      'Menampilkan 1–6',
    ]) {
      expect(find.text(teks), findsOneWidget, reason: teks);
    }
    // Kapal hanya tampil untuk dua akun Nelayan.
    expect(find.text('KM Sinar Laut Jaya'), findsNWidgets(2));
    expect(find.text('–'), findsNWidgets(4));
    expect(aktif(tester, 'Sebelumnya'), isFalse);
    expect(aktif(tester, 'Berikutnya'), isFalse);
  });

  testWidgets('pencarian menunggu selesai mengetik', (tester) async {
    final akun = LayananAkunPalsu();
    await bukaAlamat(tester, akun, ruteAkun);
    for (final teks in ['n', 'na', 'nak']) {
      await tester.enterText(find.byType(TextField), teks);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await cari(tester, ' nakhoda ');

    expect(akun.cariTerkirim, ['', 'nakhoda']);
    expect(find.text('sutrisno.nakhoda'), findsOneWidget);
    expect(find.text('budi.pengelola'), findsNothing);
    expect(find.text('Menampilkan 1–1'), findsOneWidget);
  });

  testWidgets('hasil cari kosong', (tester) async {
    await bukaAlamat(tester, LayananAkunPalsu(), ruteAkun);
    await cari(tester, 'hendra');

    expect(find.text('Tidak ada akun yang cocok.'), findsOneWidget);
    expect(find.text('Menampilkan 0 akun'), findsOneWidget);
  });

  testWidgets('belum ada akun sama sekali', (tester) async {
    await bukaAlamat(tester, LayananAkunPalsu(akun: const []), ruteAkun);

    expect(find.text('Belum ada akun.'), findsOneWidget);
    expect(find.text('Buat akun dengan tombol + Buat akun.'), findsOneWidget);
  });

  testWidgets('pindah halaman dan kembali ke awal saat mencari', (
    tester,
  ) async {
    await bukaAlamat(tester, LayananAkunPalsu(barisPerHalaman: 4), ruteAkun);
    expect(find.text('Menampilkan 1–4'), findsOneWidget);

    await tester.tap(find.text('Berikutnya'));
    await tester.pumpAndSettle();
    expect(find.text('Menampilkan 5–6'), findsOneWidget);
    expect(find.text('rudi.pengelola'), findsOneWidget);
    expect(find.text('budi.pengelola'), findsNothing);
    expect(aktif(tester, 'Berikutnya'), isFalse);

    await tester.tap(find.text('Sebelumnya'));
    await tester.pumpAndSettle();
    expect(find.text('budi.pengelola'), findsOneWidget);

    await tester.tap(find.text('Berikutnya'));
    await tester.pumpAndSettle();
    await cari(tester, 'pengelola');
    expect(find.text('Menampilkan 1–3'), findsOneWidget);
    expect(aktif(tester, 'Sebelumnya'), isFalse);
  });

  testWidgets('gagal dimuat lalu dicoba lagi', (tester) async {
    final akun = LayananAkunPalsu()
      ..galat = const FormatException('koneksi putus');
    await bukaAlamat(tester, akun, ruteAkun);
    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);

    akun.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('budi.pengelola'), findsOneWidget);
  });

  testWidgets('menekan baris membuka detailnya', (tester) async {
    await bukaAlamat(tester, LayananAkunPalsu(), ruteAkun);
    await tester.tap(find.text('wati.pengelola'));
    await tester.pumpAndSettle();

    expect(find.byType(HalamanDetailAkun), findsOneWidget);
    expect(find.text('Wati Lestari'), findsOneWidget);
  });

  testWidgets('aman di layar sempit dengan huruf dibesarkan', (tester) async {
    await bukaAlamat(
      tester,
      LayananAkunPalsu(),
      ruteAkun,
      layar: const Size(800, 600),
      skalaHuruf: 1.5,
    );

    expect(find.text('budi.pengelola'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
