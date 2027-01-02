import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/estimasi/estimasi.dart';
import 'package:nelayanku/fitur/estimasi/halaman_estimasi.dart';
import 'package:nelayanku/fitur/estimasi/layanan_estimasi_tiruan.dart';
import 'package:nelayanku/fitur/keterlambatan/keterlambatan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_estimasi.dart';

/// Nomor uji mengikuti SRS-F04.
void main() {
  const alasan = 'Kapal menunggu cuaca di Tual.';
  late LayananPantauanPalsu pantauan;
  late LayananEstimasiPalsu estimasi;
  late int kembali;

  void pakai(LayananPantauanPalsu layanan) {
    pantauan = layanan;
    estimasi = LayananEstimasiPalsu(layanan);
  }

  setUp(() {
    kembali = 0;
    pakai(LayananPantauanPalsu());
  });

  Future<void> buka(
    WidgetTester tester, {
    String id = idBerlayar,
    bool terhubung = true,
    Size layar = const Size(390, 844),
    double skalaHuruf = 1,
  }) => bukaEstimasi(
    tester,
    HalamanEstimasi(
      id: id,
      onKembali: () {
        kembali++;
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
      },
    ),
    pantauan: pantauan,
    estimasi: estimasi,
    terhubung: terhubung,
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  Future<void> isi(WidgetTester tester) async {
    await pilihEstimasi(tester);
    await tester.enterText(find.byType(TextField), '  $alasan ');
    await tester.pumpAndSettle();
  }

  Future<void> simpan(WidgetTester tester) =>
      tekan(tester, find.widgetWithText(Tombol, 'Simpan'));

  testWidgets('estimasi sekarang, alasan nelayan, dan riwayat', (tester) async {
    await buka(tester);

    expect(find.text('28 Des 2026'), findsOneWidget);
    expect(find.text('Estimasi pulang saat ini · H-7'), findsOneWidget);
    // Perubahan terakhir dari Pengelola, jadi bukan itu yang dikutip.
    expect(
      find.text('“Tangkapan belum cukup, lanjut ke perairan Maluku.”'),
      findsOneWidget,
    );
    expect(find.text('Sutrisno · 2 Okt 2026'), findsOneWidget);
    expect(find.text('15 Nov 2026 → 28 Des 2026'), findsOneWidget);
    expect(find.text('Estimasi awal: 30 Sep 2026'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    expect(kembali, 1);
  });

  testWidgets('uji 1: tanpa estimasi dan alasan ditolak', (tester) async {
    await buka(tester);
    await tester.enterText(find.byType(TextField), '   ');
    await simpan(tester);

    expect(find.text('Estimasi pulang baru wajib diisi.'), findsOneWidget);
    expect(find.text('Alasan perubahan wajib diisi.'), findsOneWidget);
    expect(estimasi.diterima, isEmpty);
    expect(kembali, 0);
  });

  testWidgets('uji 2: tersimpan dan masuk riwayat', (tester) async {
    await buka(tester);
    await isi(tester);
    await simpan(tester);

    final isian = estimasi.diterima.single;
    expect(isian.alasan, alasan);
    expect(isian.estimasiBaru.isUtc, isTrue);
    expect(isian.waktuPerubahan, sekarang.toUtc());
    expect(isian.versi, 1);
    expect(find.text('Estimasi diperbarui.'), findsOneWidget);
    expect(kembali, 1);

    final riwayat = await tester.runAsync(
      () => pantauan.riwayatEstimasi(idBerlayar),
    );
    final terbaru = riwayat!.last;
    expect(terbaru.lama, DateTime.utc(2026, 12, 28, 5));
    expect(terbaru.baru, isian.estimasiBaru);
    expect(terbaru.alasan, alasan);
    expect(terbaru.peranPelaku, Peran.pengelola);
  });

  testWidgets('kapal terlambat: hitungannya direset', (tester) async {
    pakai(
      LayananPantauanPalsu(
        pelayaran: [
          buatDetail(
            estimasiPulang: DateTime.utc(2026, 11, 15, 5),
            terlambat: true,
          ),
        ],
      ),
    );
    await buka(tester);
    expect(
      find.text('Estimasi pulang saat ini · terlambat 36 hari'),
      findsOneWidget,
    );
    // Meniru daftar dan detail kasus yang masih terbuka di bawah layar ini.
    final wadah = ProviderScope.containerOf(
      tester.element(find.byType(HalamanEstimasi)),
    );
    var daftar = 0;
    var detail = 0;
    wadah
      ..listen(daftarKasusProvider(true), (_, hasil) {
        if (!hasil.isLoading) daftar++;
      })
      ..listen(detailKasusProvider('kasus'), (_, hasil) {
        if (!hasil.isLoading) detail++;
      });
    await tungguMuat(tester);
    daftar = detail = 0;

    await isi(tester);
    expect((daftar, detail), (0, 0));
    await simpan(tester);
    expect(
      find.text('Estimasi diperbarui. Hitungan keterlambatan direset.'),
      findsOneWidget,
    );
    expect((daftar, detail), (1, 1));
  });

  testWidgets('gagal karena koneksi: isian tidak hilang', (tester) async {
    await buka(tester);
    await isi(tester);
    final waktu = tester.widget<IsianTanggal>(find.byType(IsianTanggal)).nilai;

    estimasi.galat = const GalatCatatan('Server tidak dapat dihubungi.');
    await simpan(tester);
    expect(find.text('Server tidak dapat dihubungi.'), findsOneWidget);
    expect(find.text('Muat ulang'), findsNothing);
    expect(find.text('  $alasan '), findsOneWidget);
    expect(tester.widget<IsianTanggal>(find.byType(IsianTanggal)).nilai, waktu);
    expect(kembali, 0);

    estimasi.galat = null;
    await simpan(tester);
    expect(kembali, 1);
  });

  testWidgets('kalender mulai dari rencana berangkat, tanpa batas lama', (
    tester,
  ) async {
    await buka(tester);
    await tekan(tester, find.byType(IsianTanggal));
    final kalender = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    // Rencana berangkat pelayaran contoh.
    expect(kalender.firstDate, DateTime(2026, 6, 2));
    expect(kalender.lastDate, DateTime(2100, 12, 31));
  });

  testWidgets('pesan server tampil di kolomnya', (tester) async {
    await buka(tester);
    await isi(tester);
    estimasi.galat = const GalatEstimasi(
      'Periksa kembali isian Anda.',
      galatEstimasi: 'Estimasi tidak sah.',
      galatAlasan: 'Alasan tidak sah.',
    );
    await simpan(tester);

    expect(find.text('Periksa kembali isian Anda.'), findsOneWidget);
    expect(find.text('Estimasi tidak sah.'), findsOneWidget);
    expect(find.text('Alasan tidak sah.'), findsOneWidget);
  });

  testWidgets('sudah diubah orang lain: muat ulang tanpa kehilangan isian', (
    tester,
  ) async {
    await buka(tester);
    await isi(tester);
    final detail = await tester.runAsync(() => pantauan.detail(idBerlayar));
    pantauan.terapkanEstimasi(detail!, (
      lama: detail.pelayaran.estimasiPulang,
      baru: DateTime.utc(2027, 2, 10, 5),
      alasan: 'Mesin diperbaiki di Tual.',
      waktu: DateTime.utc(2026, 12, 21),
      pelaku: 'Sutrisno',
      peranPelaku: Peran.nelayan,
    ));

    await simpan(tester);
    expect(
      find.text('Data sudah berubah. Muat ulang, lalu coba lagi.'),
      findsOneWidget,
    );

    pantauan.galat = const GalatCatatan('Server tidak dapat dihubungi.');
    await tekan(tester, find.text('Muat ulang'));
    expect(find.text('Server tidak dapat dihubungi.'), findsOneWidget);

    pantauan.galat = null;
    await tekan(tester, find.text('Muat ulang'));
    expect(find.text('Muat ulang'), findsNothing);
    expect(find.text('10 Feb 2027'), findsOneWidget);
    expect(find.text('“Mesin diperbaiki di Tual.”'), findsOneWidget);
    expect(find.text('  $alasan '), findsOneWidget);

    await simpan(tester);
    expect(estimasi.diterima.last.versi, 2);
    expect(kembali, 1);
  });

  testWidgets('tanpa koneksi tombolnya mati', (tester) async {
    await buka(tester, terhubung: false);
    expect(find.text('Perlu koneksi untuk menyimpan.'), findsOneWidget);
    expect(
      tester.widget<Tombol>(find.widgetWithText(Tombol, 'Simpan')).onTekan,
      isNull,
    );
  });

  testWidgets('pelayaran yang sudah ditutup hanya bisa dibaca', (tester) async {
    await buka(tester, id: idSelesai);
    expect(find.text(pesanPelayaranDitutup), findsOneWidget);
    expect(find.text('Simpan'), findsNothing);
    expect(find.text('Alasan terakhir dari nelayan'), findsNothing);
    expect(find.text('Belum ada riwayat estimasi'), findsOneWidget);
  });

  testWidgets('ditutup orang lain selagi mengisi', (tester) async {
    final layanan = _PantauanBerubah();
    pakai(layanan);
    await buka(tester);
    await isi(tester);

    layanan.ditutup = true;
    await simpan(tester);
    expect(
      find.text('Pelayaran sudah Selesai/Dibatalkan dan hanya dapat dibaca.'),
      findsOneWidget,
    );

    await tekan(tester, find.text('Muat ulang'));
    expect(find.text(pesanPelayaranDitutup), findsOneWidget);
    expect(find.text('Simpan'), findsNothing);
    expect(kembali, 0);
  });

  testWidgets('riwayat yang gagal dimuat tidak menghalangi simpan', (
    tester,
  ) async {
    pakai(_PantauanBerubah()..riwayatGagal = true);
    await buka(tester);
    expect(find.text('Coba lagi'), findsOneWidget);

    await isi(tester);
    await simpan(tester);
    expect(kembali, 1);
  });

  testWidgets('gagal memuat, lalu dicoba lagi', (tester) async {
    pantauan.galat = const FormatException('x');
    await buka(tester);
    expect(find.text('Simpan'), findsNothing);

    pantauan.galat = null;
    await tekan(tester, find.text('Coba lagi'));
    expect(find.text('Simpan'), findsOneWidget);
  });

  testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
    await buka(tester, layar: const Size(360, 640), skalaHuruf: 2);
    expect(tester.takeException(), isNull);
  });

  group('layanan tiruan', () {
    IsianEstimasi isian(DateTime estimasiBaru) => (
      estimasiBaru: estimasiBaru,
      alasan: alasan,
      waktuPerubahan: DateTime.utc(2026, 12, 21),
      versi: 1,
    );

    test('uji 3: 14 bulan dan tanggal yang sudah lewat diterima', () async {
      for (final waktu in [
        DateTime.utc(2027, 8, 2, 5),
        DateTime.utc(2026, 12, 1, 5),
      ]) {
        final layanan = LayananPantauanPalsu();
        await LayananEstimasiPalsu(layanan).perbarui(idBerlayar, isian(waktu));
        final detail = await layanan.detail(idBerlayar);
        expect(detail.pelayaran.estimasiPulang, waktu);
        expect(detail.pelayaran.versi, 2);
      }
    });

    test('pelayaran yang sudah ditutup ditolak', () async {
      await expectLater(
        estimasi.perbarui(idSelesai, isian(DateTime.utc(2027))),
        throwsA(isA<GalatEstimasi>()),
      );
    });

    test('ditolak di build rilis', () async {
      await expectLater(
        LayananEstimasiTiruan(
          pantauan,
          rilis: true,
        ).perbarui(idBerlayar, isian(DateTime.utc(2027))),
        throwsA(isA<GalatEstimasi>()),
      );
    });
  });
}

/// Pelayaran yang bisa ditutup atau gagal dimuat riwayatnya di tengah tes.
class _PantauanBerubah extends LayananPantauanPalsu {
  bool ditutup = false;
  bool riwayatGagal = false;

  @override
  Future<DetailPelayaran> detail(String idPelayaran) async => ditutup
      ? buatDetail(status: StatusPelayaran.selesai, versi: 2)
      : await super.detail(idPelayaran);

  @override
  Future<List<PerubahanEstimasi>> riwayatEstimasi(String idPelayaran) async =>
      riwayatGagal
      ? throw const GalatCatatan('Server tidak dapat dihubungi.')
      : await super.riwayatEstimasi(idPelayaran);
}
