import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku_web/app/alamat.dart';
import 'package:nelayanku_web/app/rute.dart';
import 'package:nelayanku_web/data/galat.dart';
import 'package:nelayanku_web/data/sesi.dart';
import 'package:nelayanku_web/fitur/akun/halaman_daftar_akun.dart';
import 'package:nelayanku_web/fitur/akun/halaman_masuk.dart';
import 'package:nelayanku_web/fitur/beranda/halaman_beranda.dart';
import 'package:nelayanku_web/fitur/tentang/halaman_tentang.dart';

import 'bantuan.dart';

void main() {
  late LayananSesiPalsu layanan;

  setUp(() => layanan = LayananSesiPalsu());

  for (final alamat in ['/', ruteBeranda, ruteAkun, ruteDetailAkun('x')]) {
    testWidgets('belum masuk: $alamat dialihkan ke halaman masuk', (
      tester,
    ) async {
      final wadah = await bukaWeb(tester, layanan);
      wadah.read(ruterProvider).go(alamat);
      await tester.pumpAndSettle();

      expect(find.byType(HalamanMasuk), findsOneWidget);
      expect(find.byType(HalamanBeranda), findsNothing);
    });
  }

  for (final alamat in ['/', ruteMasuk]) {
    testWidgets('sudah masuk: $alamat dialihkan ke Beranda', (tester) async {
      final wadah = await bukaWeb(tester, layanan);
      await wadah
          .read(sesiProvider.notifier)
          .masuk(namaPengguna: 'admin.sistem', kataSandi: 'sandi contoh');
      await tester.pumpAndSettle();
      wadah.read(ruterProvider).go(alamat);
      await tester.pumpAndSettle();

      expect(find.byType(HalamanBeranda), findsOneWidget);
    });
  }

  group('muat ulang halaman', () {
    Future<void> bukaLangsung(WidgetTester tester, String alamat) async {
      tester.platformDispatcher.defaultRouteNameTestValue = alamat;
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
      await bukaWeb(tester, layanan);
    }

    testWidgets('sesi masih berlaku: tetap di alamatnya', (tester) async {
      layanan.sesiTersimpan = 'Admin Sistem';
      await bukaLangsung(tester, ruteAkun);

      expect(find.byType(HalamanDaftarAkun), findsOneWidget);
      expect(layanan.masukTerkirim, isEmpty);
    });

    testWidgets('sesi habis: halaman masuk', (tester) async {
      await bukaLangsung(tester, ruteAkun);

      expect(find.byType(HalamanMasuk), findsOneWidget);
    });

    testWidgets('server terganggu: bisa dicoba lagi', (tester) async {
      layanan
        ..sesiTersimpan = 'Admin Sistem'
        ..galatPulihkan = GalatLayanan.gangguan;
      await bukaLangsung(tester, ruteAkun);
      expect(find.text(GalatLayanan.gangguan.pesan), findsOneWidget);
      expect(find.byType(HalamanMasuk), findsNothing);

      // Masih terganggu.
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(find.text(GalatLayanan.gangguan.pesan), findsOneWidget);
      expect(tester.takeException(), isNull);

      layanan.galatPulihkan = null;
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(find.byType(HalamanDaftarAkun), findsOneWidget);
    });
  });

  testWidgets('alamat tidak dikenal punya halaman sendiri', (tester) async {
    final wadah = await bukaWeb(tester, layanan);
    wadah.read(ruterProvider).go('/tidak-ada');
    await tester.pumpAndSettle();

    expect(find.text('Halaman tidak ditemukan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu samping membuka halamannya', (tester) async {
    await bukaAlamat(tester, LayananAkunPalsu(), ruteBeranda);

    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();
    expect(find.byType(HalamanDaftarAkun), findsOneWidget);

    await tester.tap(find.text('Tentang'));
    await tester.pumpAndSettle();
    expect(find.byType(HalamanTentang), findsOneWidget);
  });

  group('keluar', () {
    Future<void> masukLaluKeluar(
      WidgetTester tester, {
      GalatLayanan? galat,
    }) async {
      final wadah = await bukaWeb(tester, layanan);
      await wadah
          .read(sesiProvider.notifier)
          .masuk(namaPengguna: 'admin.sistem', kataSandi: 'sandi contoh');
      await tester.pumpAndSettle();
      layanan.galat = galat;
      await tester.tap(find.text('Keluar'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('berhasil: kembali ke halaman masuk', (tester) async {
      await masukLaluKeluar(tester);

      expect(layanan.jumlahKeluar, 1);
      expect(find.byType(HalamanMasuk), findsOneWidget);
    });

    testWidgets('gagal: tetap di Beranda dan pesannya tampil', (tester) async {
      const pesan = 'Terjadi gangguan. Coba lagi nanti.';
      await masukLaluKeluar(
        tester,
        galat: const GalatLayanan(kode: 'GALAT_SERVER', pesan: pesan),
      );

      expect(find.byType(HalamanBeranda), findsOneWidget);
      expect(find.text(pesan), findsOneWidget);
    });
  });
}
