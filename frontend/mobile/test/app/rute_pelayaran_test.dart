import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/hasil/hasil.dart';
import 'package:nelayanku/fitur/pelayaran/dialog_mulai_berlayar.dart';
import 'package:ui_kit/ui_kit.dart';

import '../fitur/biaya/bantuan_biaya.dart' show kolom, pilih;
import '../fitur/pelayaran/bantuan_pelayaran.dart';

void main() {
  /// Membuka aplikasi sebagai [peran], lalu membuka [alamat]. [peran] `null`
  /// berarti belum masuk.
  Future<ProviderContainer> buka(
    WidgetTester tester,
    Peran? peran,
    String alamat,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final wadah = buatWadah();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    if (peran == null) wadah.read(sesiProvider.notifier).state = null;
    wadah.read(peranProvider.notifier).ubah(peran);
    wadah.read(ruterProvider).go(alamat);
    await tester.pumpAndSettle();
    return wadah;
  }

  Future<void> tekan(WidgetTester tester, Finder tombol) async {
    await tester.ensureVisible(tombol);
    await tester.pumpAndSettle();
    await tester.tap(tombol);
    await tester.pumpAndSettle();
  }

  Finder judul(String teks) => find.widgetWithText(BarAtas, teks);

  // Memakai database sungguhan di memori, tanpa layanan tiruan.
  testWidgets('alur penuh dari buka pelayaran sampai Selesai', (tester) async {
    final wadah = await buka(tester, Peran.nelayan, '/nelayan/beranda');
    await tekan(tester, find.text('Pelayaran'));

    // Buka pelayaran, lalu kembali ke daftar.
    await tekan(tester, find.text('Buka pelayaran'));
    final isianTanggal = tester.widgetList<IsianTanggal>(
      find.byType(IsianTanggal),
    );
    isianTanggal.first.onPilih(DateTime(2027, 1, 5));
    isianTanggal.last.onPilih(DateTime(2027, 6, 30, 12));
    await tekan(tester, find.widgetWithText(Tombol, 'Buka pelayaran'));
    expect(judul('Pelayaran'), findsOneWidget);

    // Tunggu pesan singkat hilang supaya tidak menutupi tombol.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Kartu membuka detail, lalu semua item checklist ditandai siap.
    await tekan(tester, find.text('Pelayaran baru (belum sinkron)'));
    expect(find.byType(LencanaSinkron), findsOneWidget);
    await tekan(tester, find.text('Buka checklist'));
    final siap = find.text('Siap');
    final jumlah = siap.evaluate().length;
    expect(jumlah, greaterThan(0));
    for (var i = 0; i < jumlah; i++) {
      await tekan(tester, siap.at(i));
    }
    expect(find.text('Semua item siap atau dikecualikan.'), findsOneWidget);
    await tekan(tester, find.byTooltip('Kembali'));

    // Mulai berlayar dengan waktu bawaan, yaitu sekarang.
    final mulai = find.widgetWithText(Tombol, 'Mulai berlayar');
    await tekan(tester, mulai);
    await tekan(
      tester,
      find.descendant(of: find.byType(DialogMulaiBerlayar), matching: mulai),
    );
    expect(find.text('Berlayar'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // NEL-11 dibuka dari detail, lalu jenis ikan ditambah lewat lembar NEL-12.
    await tekan(tester, find.text('Tangkapan & Penjualan'));
    await tekan(tester, find.text('Catat tangkapan & penjualan'));
    expect(judul('Tangkapan & Penjualan'), findsOneWidget);
    await tekan(tester, find.text('baru'));
    await tester.enterText(kolom('Nama ikan'), 'Tongkol');
    await tekan(tester, find.text('Tambah jenis ikan'));
    expect(find.text('Stok tersedia – Tongkol'), findsOneWidget);
    await tester.enterText(kolom('Berat (kg)'), '1200');
    await tekan(tester, find.text('Catat tangkapan'));
    await tekan(tester, find.text('Penjualan'));
    await pilih(tester, 'Pilih jenis ikan', 'Tongkol');
    await tester.enterText(kolom('Lokasi/pelabuhan'), 'Ambon');
    await tester.enterText(kolom('Jumlah (kg)'), '500');
    await tester.enterText(kolom('Harga/kg (Rp)'), '22000');
    await tekan(tester, find.text('Catat penjualan'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Catatan baru langsung tampil di tab detail.
    await tekan(tester, find.byTooltip('Kembali'));
    expect(find.text('Informasi pelayaran'), findsOneWidget);
    expect(find.text('Tongkol 1.200 kg'), findsOneWidget);
    expect(find.text('Tongkol 500 kg'), findsOneWidget);

    // Tutup pelayaran dari detail, lalu kembali ke detail yang hanya-baca.
    final tutup = find.widgetWithText(Tombol, 'Tutup pelayaran');
    await tekan(tester, tutup);
    expect(judul('Tutup pelayaran'), findsOneWidget);
    expect(find.text('700 kg'), findsOneWidget);
    // Pendapatan dan laba, karena belum ada biaya.
    expect(find.text('Rp11.000.000'), findsNWidgets(2));
    tester
        .widget<IsianTanggal>(find.byType(IsianTanggal))
        .onPilih(DateTime.now());
    await tekan(tester, tutup);
    await tekan(
      tester,
      find.descendant(of: find.byType(DialogKonfirmasi), matching: tutup),
    );
    expect(
      find.text('Pelayaran sudah Selesai dan hanya dapat dibaca.'),
      findsOneWidget,
    );
    expect(tutup, findsNothing);

    await tekan(tester, find.byTooltip('Kembali'));
    expect(judul('Pelayaran'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
    await tutupLayar(tester, wadah);
  });

  testWidgets('NEL-11 dari menu bawah tanpa tombol kembali', (tester) async {
    final wadah = await buka(tester, Peran.nelayan, '/nelayan/beranda');
    await tekan(tester, find.text('Tangkapan'));
    expect(judul('Tangkapan & Penjualan'), findsOneWidget);
    expect(find.byTooltip('Kembali'), findsNothing);
    await tutupLayar(tester, wadah);
  });

  testWidgets('NEL-11 hanya untuk Nelayan yang sudah masuk', (tester) async {
    for (final (peran, tujuan) in [
      (Peran.pengelola, '/pengelola/beranda'),
      (null, ruteMasuk),
    ]) {
      final wadah = await buka(tester, peran, '/nelayan/tangkapan');
      expect(wadah.read(ruterProvider).state.uri.path, tujuan);
      await tutupLayar(tester, wadah);
    }
  });

  testWidgets('Pengelola tidak bisa membuka layar pelayaran', (tester) async {
    for (final alamat in ['', '/buka', '/p1', '/p1/checklist', '/p1/tutup']) {
      final wadah = await buka(
        tester,
        Peran.pengelola,
        '/nelayan/pelayaran$alamat',
      );
      expect(
        wadah.read(ruterProvider).state.uri.path,
        '/pengelola/beranda',
        reason: alamat,
      );
      await tutupLayar(tester, wadah);
    }
  });

  testWidgets('belum masuk diarahkan ke layar Masuk', (tester) async {
    for (final alamat in ['', '/buka', '/p1', '/p1/checklist', '/p1/tutup']) {
      final wadah = await buka(tester, null, '/nelayan/pelayaran$alamat');
      expect(
        wadah.read(ruterProvider).state.uri.path,
        ruteMasuk,
        reason: alamat,
      );
      await tutupLayar(tester, wadah);
    }
  });

  testWidgets('keluar saat detail terbuka kembali ke Masuk', (tester) async {
    final wadah = await buka(tester, Peran.nelayan, '/nelayan/pelayaran');
    final db = wadah.read(databaseLokalProvider);
    await db.bukaPelayaran(
      rencanaBerangkat: DateTime(2027, 1, 5),
      estimasiPulang: DateTime.utc(2027, 6, 30),
      waktuPerubahan: DateTime.utc(2027),
      sesi: buatSesi('1'),
    );
    final pelayaran = await db.select(db.pelayaran).getSingle();
    wadah.read(ruterProvider).go('/nelayan/pelayaran/${pelayaran.idLokal}');
    await tester.pumpAndSettle();
    expect(find.text('Informasi pelayaran'), findsOneWidget);

    // Urutannya sama dengan SesiNotifier: sesi dikosongkan, lalu peran.
    wadah.read(sesiProvider.notifier).state = null;
    wadah.read(peranProvider.notifier).ubah(null);
    await tester.pumpAndSettle();
    expect(wadah.read(ruterProvider).state.uri.path, ruteMasuk);
    expect(find.text('Informasi pelayaran'), findsNothing);
    await tutupLayar(tester, wadah);
  });

  testWidgets('keluar saat formulir tangkapan terbuka', (tester) async {
    /// Pelayaran Berlayar dan satu jenis ikan milik akun yang sedang masuk.
    Future<DatabaseLokal> isiAkun(ProviderContainer wadah, String nomor) async {
      final db = wadah.read(databaseLokalProvider);
      await db
          .into(db.pelayaran)
          .insert(
            PelayaranCompanion.insert(
              idLokal: 'p$nomor',
              idKapal: 'kapal-$nomor',
              status: 'Berlayar',
              tglRencanaBerangkat: '2026-01-05',
              waktuBerangkat: Value(DateTime.utc(2026, 1, 5)),
              estimasiPulang: DateTime.utc(2026, 6, 30),
            ),
          );
      await wadah
          .read(layananHasilProvider)
          .tambahJenis(nama: 'Ikan akun $nomor');
      return db;
    }

    final wadah = await buka(tester, Peran.nelayan, '/nelayan/beranda');
    await isiAkun(wadah, '1');
    await tekan(tester, find.text('Tangkapan'));
    await pilih(tester, 'Pilih jenis ikan', 'Ikan akun 1');
    await tester.enterText(kolom('Berat (kg)'), '400');
    await tekan(tester, find.text('Catat tangkapan'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    // Formulir ubah terbuka di atas layar Tangkapan.
    await tekan(tester, find.text('Ikan akun 1 400 kg'));
    expect(judul('Ubah tangkapan'), findsOneWidget);
    await tester.enterText(kolom('Berat (kg)'), '777');

    wadah.read(sesiProvider.notifier).state = null;
    wadah.read(peranProvider.notifier).ubah(null);
    await tester.pumpAndSettle();
    expect(wadah.read(ruterProvider).state.uri.path, ruteMasuk);
    expect(judul('Ubah tangkapan'), findsNothing);

    gantiAkun(wadah, '2');
    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    final db = await isiAkun(wadah, '2');
    await tester.pumpAndSettle();
    await tekan(tester, find.text('Tangkapan'));
    expect(find.text('Belum ada tangkapan.'), findsOneWidget);
    expect(find.textContaining('Ikan akun 1'), findsNothing);
    expect(find.text('777'), findsNothing);
    expect(await db.select(db.tangkapan).get(), isEmpty);
    await tutupLayar(tester, wadah);
  });

  testWidgets('Nelayan tanpa kapal hanya melihat pesan', (tester) async {
    for (final alamat in ['pelayaran', 'pelayaran/buka', 'tangkapan']) {
      final wadah = await buka(tester, Peran.nelayan, '/nelayan/$alamat');
      wadah.read(sesiProvider.notifier).state = Sesi(
        token: 'token',
        peran: Peran.nelayan,
        idPengguna: 'pengguna-1',
        namaLengkap: 'Sutrisno',
        kedaluwarsa: DateTime.utc(2028),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Akun belum dapat digunakan. Hubungi Admin.'),
        findsOneWidget,
        reason: alamat,
      );
      // Tombol dan isian formulir tidak ada, baik di daftar maupun formulir.
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byType(IsianTanggal), findsNothing);
      expect(find.byType(Tombol), findsNothing);
      expect(find.byType(TabKapsul), findsNothing);
      await tutupLayar(tester, wadah);
    }
  });
}
