import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/fitur/pelayaran/halaman_buka_pelayaran.dart';
import 'package:nelayanku/fitur/pelayaran/halaman_pelayaran.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_pelayaran.dart';

final _tombolBuka = find.descendant(
  of: find.byType(HalamanPelayaran),
  matching: find.widgetWithText(Tombol, 'Buka pelayaran'),
);
final _tombolSimpan = find.descendant(
  of: find.byType(HalamanBukaPelayaran),
  matching: find.widgetWithText(Tombol, 'Buka pelayaran'),
);

void main() {
  late DatabaseLokal db;

  Future<Penolakan?> buka({
    DateTime? rencanaBerangkat,
    DateTime? estimasiPulang,
  }) => db.bukaPelayaran(
    rencanaBerangkat: rencanaBerangkat ?? DateTime(2026, 1, 5),
    estimasiPulang: estimasiPulang ?? DateTime(2026, 6, 30, 12).toUtc(),
    waktuPerubahan: DateTime.utc(2026, 7),
    sesi: buatSesi('1'),
  );

  Future<void> ubah(
    StatusPelayaran ke, {
    DateTime? waktu,
    DateTime? waktuPerubahan,
  }) async {
    await siapkanChecklist(db);
    final penolakan = await db.ubahStatusPelayaran(
      idLokalPelayaran: (await db.select(db.pelayaran).get()).last.idLokal,
      statusBaru: ke,
      waktuPerubahan: waktuPerubahan ?? DateTime.utc(2026, 7),
      sesi: buatSesi('1'),
      waktu: waktu,
      alasan: 'cuaca buruk',
    );
    expect(penolakan, isNull);
  }

  /// Menghapus tabelnya supaya baca dan simpan benar-benar gagal.
  Future<void> rusakkan() => db.customStatement('DROP TABLE pelayaran');

  /// Membuka daftar. Tombol "Buka pelayaran" membuka formulir di atasnya.
  Future<ProviderContainer> tampilkan(
    WidgetTester tester, {
    Future<void> Function()? isi,
  }) async {
    final wadah = buatWadah();
    db = wadah.read(databaseLokalProvider);
    await isi?.call();
    await bukaLayar(
      tester,
      wadah,
      Builder(
        builder: (context) => HalamanPelayaran(
          onPilihTab: (_) {},
          onBukaDetail: (_) {},
          onBukaPelayaran: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) =>
                  HalamanBukaPelayaran(onKembali: () => Navigator.pop(context)),
            ),
          ),
        ),
      ),
    );
    return wadah;
  }

  /// Mengisi kedua tanggal langsung lewat kolomnya, tanpa membuka kalender.
  Future<void> isiFormulir(
    WidgetTester tester,
    DateTime estimasi, {
    String catatan = 'Bawa es tambahan',
  }) async {
    await tester.tap(_tombolBuka);
    await tester.pumpAndSettle();
    final kolom = tester.widgetList<IsianTanggal>(find.byType(IsianTanggal));
    kolom.first.onPilih(DateTime(2026, 1, 5));
    kolom.last.onPilih(estimasi);
    await tester.enterText(find.byType(TextField), catatan);
    await tester.pump();
  }

  testWidgets('daftar kosong menawarkan buka pelayaran', (tester) async {
    final wadah = await tampilkan(tester);
    expect(find.text('Belum ada pelayaran'), findsOneWidget);
    expect(_tombolBuka, findsOneWidget);
    await tutupLayar(tester, wadah);
  });

  testWidgets('daftar terisi, tombol hilang saat ada yang aktif', (
    tester,
  ) async {
    final wadah = await tampilkan(
      tester,
      isi: () async {
        await buka();
        await ubah(StatusPelayaran.dibatalkan);
        await buka();
        await ubah(StatusPelayaran.berlayar, waktu: DateTime(2026, 1, 5, 5));
        await ubah(StatusPelayaran.selesai, waktu: DateTime(2026, 6, 29, 10));
        await buka();
      },
    );
    for (final status in ['Persiapan', 'Selesai', 'Dibatalkan']) {
      expect(find.text(status), findsOneWidget);
    }
    expect(find.text('hanya-baca'), findsNWidgets(2));
    expect(find.text('Riwayat'), findsOneWidget);
    // Kartu aktif tampil di atas judul Riwayat; kartu riwayat di bawahnya.
    final yAktif = tester.getTopLeft(find.text('Persiapan')).dy;
    final yRiwayat = tester.getTopLeft(find.text('Riwayat')).dy;
    final ySelesai = tester.getTopLeft(find.text('Selesai')).dy;
    final yDibatalkan = tester.getTopLeft(find.text('Dibatalkan')).dy;
    expect(yAktif, lessThan(yRiwayat));
    expect(yRiwayat, lessThan(ySelesai));
    expect(yRiwayat, lessThan(yDibatalkan));
    expect(
      find.text('Satu kapal hanya boleh punya satu pelayaran aktif.'),
      findsOneWidget,
    );
    expect(find.byType(BilahProgresPelayaran), findsNothing);
    expect(find.text('Pelayaran baru (belum sinkron)'), findsNWidgets(3));
    expect(find.text('Rencana berangkat: 5 Jan 2026'), findsNWidgets(3));
    expect(find.text('Estimasi pulang: 30 Jun 2026, 12.00'), findsNWidgets(3));
    expect(
      find.text('Waktu pulang aktual: 29 Jun 2026, 10.00'),
      findsOneWidget,
    );
    expect(_tombolBuka, findsNothing);
    await tutupLayar(tester, wadah);
  });

  testWidgets('tombol tersembunyi saat Berlayar', (tester) async {
    final kini = DateTime.now();
    final berangkat = kini.subtract(const Duration(days: 3));
    final estimasi = kini.add(const Duration(days: 7)).toUtc();
    final wadah = await tampilkan(
      tester,
      isi: () async {
        await buka(rencanaBerangkat: berangkat, estimasiPulang: estimasi);
        await ubah(
          StatusPelayaran.berlayar,
          waktu: berangkat,
          waktuPerubahan: kini.toUtc(),
        );
      },
    );
    expect(find.text('Berlayar'), findsOneWidget);
    expect(find.text('hanya-baca'), findsNothing);
    expect(find.byType(BilahProgresPelayaran), findsOneWidget);
    expect(
      tester
          .widget<KartuRingkasPelayaran>(find.byType(KartuRingkasPelayaran))
          .terlambat,
      isFalse,
    );
    expect(
      tester
          .widget<BilahProgresPelayaran>(find.byType(BilahProgresPelayaran))
          .terlambat,
      isFalse,
    );
    expect(_tombolBuka, findsNothing);
    await tutupLayar(tester, wadah);
  });

  testWidgets('Berlayar melewati estimasi pulang menandai bilah terlambat', (
    tester,
  ) async {
    final kini = DateTime.now();
    final berangkat = kini.subtract(const Duration(days: 10));
    final estimasi = kini.subtract(const Duration(days: 2)).toUtc();
    final wadah = await tampilkan(
      tester,
      isi: () async {
        await buka(rencanaBerangkat: berangkat, estimasiPulang: estimasi);
        await ubah(
          StatusPelayaran.berlayar,
          waktu: berangkat,
          waktuPerubahan: kini.toUtc(),
        );
      },
    );
    expect(find.text('Berlayar'), findsOneWidget);
    expect(
      tester
          .widget<KartuRingkasPelayaran>(find.byType(KartuRingkasPelayaran))
          .terlambat,
      isTrue,
    );
    expect(
      tester
          .widget<BilahProgresPelayaran>(find.byType(BilahProgresPelayaran))
          .terlambat,
      isTrue,
    );
    final isiBilah = tester.widget<Container>(
      find.descendant(
        of: find.descendant(
          of: find.byType(BilahProgresPelayaran),
          matching: find.byType(FractionallySizedBox),
        ),
        matching: find.byType(Container),
      ),
    );
    expect((isiBilah.decoration! as BoxDecoration).color, Warna.warning);
    await tutupLayar(tester, wadah);
  });

  testWidgets('database gagal dibaca langsung menampilkan coba lagi', (
    tester,
  ) async {
    final wadah = await tampilkan(tester, isi: rusakkan);
    expect(find.text(gangguan), findsOneWidget);
    expect(find.byType(KeadaanMemuat), findsNothing);
    expect(_tombolBuka, findsNothing);

    await db.createMigrator().createTable(db.pelayaran);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pelayaran'), findsOneWidget);
    await tutupLayar(tester, wadah);
  });

  testWidgets('simpan berhasil walau tombol ditekan dua kali', (tester) async {
    final wadah = await tampilkan(tester);
    await isiFormulir(tester, DateTime(2026, 6, 30, 12));
    await tester.tap(_tombolSimpan);
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();

    expect(find.text('Tersimpan di HP · menunggu sinkron'), findsOneWidget);
    expect(find.byType(HalamanBukaPelayaran), findsNothing);
    expect(find.text('Persiapan'), findsOneWidget);
    expect(_tombolBuka, findsNothing);
    final baris = await db.select(db.pelayaran).getSingle();
    expect(baris.tglRencanaBerangkat, '2026-01-05');
    expect(baris.estimasiPulang, DateTime(2026, 6, 30, 12).toUtc());
    expect(baris.catatan, 'Bawa es tambahan');
    await tutupLayar(tester, wadah);
  });

  testWidgets('estimasi sehari dengan rencana dan catatan berisi spasi', (
    tester,
  ) async {
    final wadah = await tampilkan(tester);
    await isiFormulir(tester, DateTime(2026, 1, 5, 12), catatan: '   ');
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(find.byType(HalamanBukaPelayaran), findsNothing);
    final baris = await db.select(db.pelayaran).getSingle();
    expect(baris.estimasiPulang, DateTime(2026, 1, 5, 12).toUtc());
    expect(baris.catatan, isNull);
    await tutupLayar(tester, wadah);
  });

  testWidgets('galat database saat simpan tidak menghapus isian', (
    tester,
  ) async {
    final wadah = await tampilkan(tester);
    await isiFormulir(tester, DateTime(2026, 6, 30, 12));
    await rusakkan();
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(find.text(gangguan), findsOneWidget);
    expect(find.text('5 Jan 2026'), findsOneWidget);
    expect(find.text('30 Jun 2026, 12.00'), findsOneWidget);
    expect(find.text('Bawa es tambahan'), findsOneWidget);
    expect(tester.widget<Tombol>(_tombolSimpan).memuat, isFalse);
    await tutupLayar(tester, wadah);
  });

  testWidgets('tanggal kosong atau salah ditolak di isiannya', (tester) async {
    final wadah = await tampilkan(tester);
    await tester.tap(_tombolBuka);
    await tester.pumpAndSettle();
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(find.text('Tanggal rencana berangkat wajib diisi.'), findsOneWidget);
    expect(find.text('Estimasi pulang wajib diisi.'), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    await isiFormulir(tester, DateTime(2026, 1, 3, 12));
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(
      tester.widget<IsianTanggal>(find.byType(IsianTanggal).last).galat,
      'Estimasi pulang tidak boleh sebelum rencana berangkat.',
    );
    expect(find.text('3 Jan 2026, 12.00'), findsOneWidget);
    expect(find.text('Bawa es tambahan'), findsOneWidget);
    expect(await db.select(db.pelayaran).get(), isEmpty);
    await tutupLayar(tester, wadah);
  });

  testWidgets('pelayaran aktif ganda ditolak dengan dialog', (tester) async {
    final wadah = await tampilkan(tester);
    await isiFormulir(tester, DateTime(2026, 6, 30, 12));
    // Misalnya masuk lewat sinkron selagi formulir terbuka.
    await buka();
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(
      find.text('Masih ada pelayaran aktif. Tutup atau batalkan dulu.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
    expect(find.text('30 Jun 2026, 12.00'), findsOneWidget);
    expect(find.text('Bawa es tambahan'), findsOneWidget);
    await tutupLayar(tester, wadah);
  });

  testWidgets('data akun lama tidak tampil setelah ganti akun', (tester) async {
    final wadah = await tampilkan(tester, isi: buka);
    expect(find.text('Persiapan'), findsOneWidget);
    gantiAkun(wadah, '2');
    await tester.pump();
    expect(find.text('Persiapan'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pelayaran'), findsOneWidget);
    await tutupLayar(tester, wadah);
  });
}
