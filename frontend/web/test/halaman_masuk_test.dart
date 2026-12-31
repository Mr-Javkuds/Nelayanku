import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku_web/data/galat.dart';
import 'package:nelayanku_web/fitur/akun/halaman_masuk.dart';
import 'package:nelayanku_web/fitur/beranda/halaman_beranda.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

void main() {
  late LayananSesiPalsu layanan;

  setUp(() => layanan = LayananSesiPalsu());

  final kolomNama = find.descendant(
    of: find.byType(IsianTeks),
    matching: find.byType(TextField),
  );
  final kolomSandi = find.descendant(
    of: find.byType(IsianSandi),
    matching: find.byType(TextField),
  );
  final tombolMasuk = find.widgetWithText(Tombol, 'Masuk');

  Future<void> isi(WidgetTester tester) async {
    await tester.enterText(kolomNama, ' admin.sistem ');
    await tester.enterText(kolomSandi, ' sandi contoh ');
  }

  Future<void> isiDanMasuk(WidgetTester tester) async {
    await isi(tester);
    await tester.tap(tombolMasuk);
    await tester.pumpAndSettle();
  }

  bool tombolAktif(WidgetTester tester) {
    final tombol = find.descendant(
      of: tombolMasuk,
      matching: find.byType(TextButton),
    );
    return tester.widget<TextButton>(tombol).enabled;
  }

  testWidgets('tampilan awal sesuai ADM-01', (tester) async {
    await bukaWeb(tester, layanan);

    for (final teks in [
      'NelayanKU Admin',
      'Masuk untuk mengelola akun.',
      'Nama pengguna',
      'Kata sandi',
      'Lupa sandi? Hubungi admin lain.',
    ]) {
      expect(find.text(teks), findsOneWidget, reason: teks);
    }
    expect(tester.getSize(tombolMasuk), const Size(334, 56));
    expect(find.byType(BannerPesan), findsNothing);
  });

  testWidgets('berhasil masuk membuka Beranda', (tester) async {
    await bukaWeb(tester, layanan);
    await isiDanMasuk(tester);

    expect(find.byType(HalamanBeranda), findsOneWidget);
    // Spasi di nama pengguna dibuang, sedangkan sandi dikirim apa adanya.
    expect(layanan.masukTerkirim, [('admin.sistem', ' sandi contoh ')]);
  });

  testWidgets('tombol Enter mengirim login', (tester) async {
    await bukaWeb(tester, layanan);
    await isi(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(layanan.masukTerkirim, hasLength(1));
    expect(find.byType(HalamanBeranda), findsOneWidget);
  });

  testWidgets('kolom kosong ditolak tanpa menghubungi server', (tester) async {
    await bukaWeb(tester, layanan);
    await tester.enterText(kolomNama, '   ');
    await tester.tap(tombolMasuk);
    await tester.pumpAndSettle();

    expect(find.text('Nama pengguna wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
    expect(layanan.masukTerkirim, isEmpty);
  });

  for (final (panjang, diterima) in [
    (3, false),
    (4, true),
    (50, true),
    (51, false),
  ]) {
    testWidgets('nama pengguna $panjang karakter', (tester) async {
      await bukaWeb(tester, layanan);
      await tester.enterText(kolomNama, 'a' * panjang);
      await tester.enterText(kolomSandi, 'sandi contoh');
      await tester.tap(tombolMasuk);
      await tester.pumpAndSettle();

      expect(
        find.text('Nama pengguna harus 4–50 karakter.'),
        diterima ? findsNothing : findsOneWidget,
      );
      expect(layanan.masukTerkirim, hasLength(diterima ? 1 : 0));
    });
  }

  for (final (kode, pesan) in [
    ('KREDENSIAL_SALAH', 'Nama pengguna atau kata sandi salah'),
    ('PLATFORM_TIDAK_SESUAI', 'Gunakan aplikasi yang sesuai untuk peran Anda.'),
    ('GALAT_SERVER', 'Terjadi gangguan. Coba lagi nanti.'),
  ]) {
    testWidgets('$kode tampil dan boleh dicoba lagi', (tester) async {
      layanan.galat = GalatLayanan(kode: kode, pesan: pesan);
      await bukaWeb(tester, layanan);
      await isiDanMasuk(tester);

      expect(find.byType(HalamanMasuk), findsOneWidget);
      expect(find.text(pesan), findsOneWidget);
      expect(tombolAktif(tester), isTrue);

      layanan.galat = null;
      await tester.tap(tombolMasuk);
      await tester.pumpAndSettle();
      expect(find.byType(HalamanBeranda), findsOneWidget);
    });
  }

  testWidgets('jaringan putus tetap memberi pesan', (tester) async {
    layanan.galat = const FormatException('koneksi putus');
    await bukaWeb(tester, layanan);
    await isiDanMasuk(tester);

    expect(find.byType(HalamanMasuk), findsOneWidget);
    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);
    expect(tombolAktif(tester), isTrue);
  });

  testWidgets('pesan kolom dari server tampil di kolomnya', (tester) async {
    layanan.galat = const GalatLayanan(
      kode: 'KOLOM_KOSONG',
      pesan: 'Nama pengguna dan kata sandi wajib diisi.',
      kolom: {'kata_sandi': 'Kata sandi wajib diisi.'},
    );
    await bukaWeb(tester, layanan);
    await isiDanMasuk(tester);

    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
  });

  testWidgets('akun terkunci mematikan tombol sampai isian diubah', (
    tester,
  ) async {
    const pesan = 'Akun terkunci sementara. Coba lagi dalam 15 menit.';
    layanan.galat = const GalatLayanan(kode: 'AKUN_TERKUNCI', pesan: pesan);
    await bukaWeb(tester, layanan);
    await isiDanMasuk(tester);

    expect(find.text(pesan), findsOneWidget);
    expect(tombolAktif(tester), isFalse);

    // Enter juga tidak boleh mengirim ulang.
    await tester.showKeyboard(kolomSandi);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(layanan.masukTerkirim, hasLength(1));

    await tester.enterText(kolomNama, 'admin.lain');
    await tester.pumpAndSettle();
    expect(find.text(pesan), findsNothing);
    expect(tombolAktif(tester), isTrue);
  });

  testWidgets('login hanya terkirim sekali selama menunggu', (tester) async {
    final jawaban = Completer<void>();
    await bukaWeb(tester, layanan);
    layanan.tunggu = jawaban.future;
    await isi(tester);
    await tester.tap(tombolMasuk);
    await tester.pump();

    expect(tombolAktif(tester), isFalse);
    await tester.showKeyboard(kolomSandi);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(layanan.masukTerkirim, hasLength(1));

    jawaban.complete();
    await tester.pumpAndSettle();
    expect(find.byType(HalamanBeranda), findsOneWidget);
  });

  testWidgets('aman di layar sempit dengan huruf dibesarkan', (tester) async {
    layanan.galat = const GalatLayanan(
      kode: 'AKUN_TERKUNCI',
      pesan: 'Akun terkunci sementara. Coba lagi dalam 15 menit.',
    );
    await bukaWeb(tester, layanan, layar: const Size(360, 640), skalaHuruf: 2);
    await isi(tester);
    await tester.ensureVisible(tombolMasuk);
    await tester.tap(tombolMasuk);
    await tester.pumpAndSettle();

    expect(find.byType(BannerPesan), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
