import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart' show layananKapalProvider;
import 'package:nelayanku/fitur/laporan/halaman_laporan.dart';
import 'package:nelayanku/fitur/laporan/laporan.dart';
import 'package:nelayanku/fitur/laporan/layanan_laporan_tiruan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../kapal/bantuan_kapal.dart' show LayananKapalPalsu, idAbadi, idJaya;
import '../keterlambatan/bantuan_keterlambatan.dart' show SesiKontrol;
import '../pantauan/bantuan_pantauan.dart'
    show
        LayananPantauanPalsu,
        LayananUsulanPalsu,
        idBerlayar,
        idSelesai,
        sekarang,
        tekan;

const _akses = GalatCatatan('Hak akses tidak mencukupi.');

/// Data tiruan tanpa jeda yang mencatat permintaannya dan bisa digagalkan.
class _LayananPalsu extends LayananLaporanTiruan {
  _LayananPalsu()
    : super(LayananUsulanPalsu(), jeda: Duration.zero, rilis: false);

  final diminta = <PermintaanLaporan>[];
  Object? galat;
  Laporan? isi;

  /// Diisi untuk menahan jawaban sampai diselesaikan tes.
  Completer<void>? penahan;

  @override
  Future<Laporan> muat(PermintaanLaporan permintaan) async {
    diminta.add(permintaan);
    await penahan?.future;
    if (galat case final galat?) throw galat;
    return isi ?? await super.muat(permintaan);
  }
}

Keuangan _angka({
  int pendapatan = 10000000,
  int operasional = 12000000,
  int perawatan = 3000000,
  bool isFinal = true,
  bool perluDicek = false,
}) => (
  pendapatan: pendapatan,
  biayaOperasional: operasional,
  biayaPerawatan: perawatan,
  labaRugi: pendapatan - operasional - perawatan,
  biayaUmum: 0,
  isFinal: isFinal,
  perluDicek: perluDicek,
);

void main() {
  late _LayananPalsu layanan;
  late List<int> tab;
  setUp(() {
    layanan = _LayananPalsu();
    tab = [];
  });

  Future<ProviderContainer> buka(
    WidgetTester tester, {
    LayananKapalPalsu? kapal,
    LayananPantauanPalsu? pantauan,
    LayananLaporan Function(String idPengelola)? laporan,
    Size layar = const Size(390, 1100),
    double skalaHuruf = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = layar;
    tester.platformDispatcher.textScaleFactorTestValue = skalaHuruf;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(SesiKontrol.new),
        layananKapalProvider.overrideWithValue(kapal ?? LayananKapalPalsu()),
        layananPantauanProvider.overrideWithValue(
          pantauan ?? LayananPantauanPalsu(),
        ),
        layananLaporanProvider.overrideWith((ref) {
          final id = butuhSesiPengelola(ref);
          return laporan?.call(id) ?? layanan;
        }),
        sekarangProvider.overrideWithValue(() => sekarang),
      ],
    );
    addTearDown(wadah.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: wadah,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: temaTerang(),
          home: HalamanLaporan(onPilihTab: tab.add),
        ),
      ),
    );
    // Kapal, pelayaran, lalu laporannya dimuat berurutan.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    if (layanan.penahan == null) await tester.pumpAndSettle();
    return wadah;
  }

  Future<void> pilih(WidgetTester tester, String label, String isi) async {
    await tekan(
      tester,
      find.byWidgetPredicate((w) => w is IsianPilihan && w.label == label),
    );
    await tester.tap(find.text(isi).last);
    await tester.pumpAndSettle();
  }

  testWidgets('per pelayaran: sementara, lalu yang sudah final', (
    tester,
  ) async {
    await buka(tester);
    for (final tulisan in [
      'Laba',
      'Rp90.000.000',
      'sementara (pelayaran belum ditutup)',
      'Rp150.000.000',
      '−Rp55.000.000',
      '−Rp5.000.000',
      'Biaya umum belum dialokasikan: Rp3.200.000 '
          '(tidak masuk perhitungan ini).',
    ]) {
      expect(find.text(tulisan), findsOneWidget, reason: tulisan);
    }

    await pilih(tester, 'Pelayaran', 'PLY-2026-009 · Selesai');
    expect(find.text('final (pelayaran sudah ditutup)'), findsOneWidget);
    expect(find.text('Rp90.000.000'), findsNothing);
    expect(layanan.diminta.map((satu) => satu.idPelayaran), [
      idBerlayar,
      idSelesai,
    ]);
  });

  testWidgets('bulanan: bulan ini, rugi, lalu tidak ada data', (tester) async {
    await buka(tester);
    await tekan(tester, find.text('Bulanan'));
    expect(layanan.diminta.last, (
      idKapal: idJaya,
      periode: JenisPeriode.bulan,
      idPelayaran: null,
      tahun: 2026,
      bulan: 12,
    ));
    expect(
      find.text('sementara (ada pelayaran yang belum ditutup)'),
      findsOneWidget,
    );

    await pilih(tester, 'Bulan', 'Juli');
    expect(find.text('Rugi'), findsOneWidget);
    expect(find.text('Rp18.500.000'), findsOneWidget);

    await pilih(tester, 'Tahun', '2025');
    expect((layanan.diminta.last.tahun, layanan.diminta.last.bulan), (2025, 7));
    expect(find.text('Tidak ada data'), findsOneWidget);
    // Tiga rincian. Biaya umumnya ikut di dalam kalimat.
    expect(find.text('Rp0'), findsNWidgets(4));
    expect(find.textContaining('final'), findsNothing);
  });

  testWidgets('tahunan tidak mengirim bulan atau pelayaran', (tester) async {
    await buka(tester);
    await tekan(tester, find.text('Tahunan'));
    expect(layanan.diminta.last, (
      idKapal: idJaya,
      periode: JenisPeriode.tahun,
      idPelayaran: null,
      tahun: 2026,
      bulan: null,
    ));
    expect(find.text('Rp170.000.000'), findsOneWidget);
  });

  testWidgets('beberapa pelayaran final dan data perlu dicek', (tester) async {
    layanan.isi = (adaData: true, keuangan: _angka(perluDicek: true));
    await buka(tester);
    await tekan(tester, find.text('Tahunan'));
    expect(find.text('final (semua pelayaran sudah ditutup)'), findsOneWidget);
    expect(find.textContaining('Data perlu dicek'), findsOneWidget);
    expect(find.text('Rp5.000.000'), findsOneWidget);
  });

  testWidgets('ganti kapal: angka kapal lama tidak tampil', (tester) async {
    final wadah = await buka(tester);
    await tekan(tester, find.text('Tahunan'));
    expect(find.text('Rp170.000.000'), findsOneWidget);

    layanan.penahan = Completer();
    wadah.read(idKapalPilihanProvider.notifier).pilih(idAbadi);
    await tester.pump();
    expect(find.text('Rp170.000.000'), findsNothing);
    expect(find.byType(KeadaanMemuat), findsOneWidget);

    layanan.penahan!.complete();
    await tester.pumpAndSettle();
    expect(layanan.diminta.last.idKapal, idAbadi);
    expect(find.text('Tidak ada data'), findsOneWidget);

    await tekan(tester, find.text('Per pelayaran'));
    expect(find.text('Belum ada pelayaran'), findsOneWidget);
  });

  testWidgets('ganti akun: angka akun lama tidak tampil', (tester) async {
    final lain = _LayananPalsu()..penahan = Completer();
    final wadah = await buka(
      tester,
      laporan: (id) => id == 'a' ? layanan : lain,
    );
    expect(find.text('Rp90.000.000'), findsOneWidget);

    (wadah.read(sesiProvider.notifier) as SesiKontrol).gantiAkun('b');
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text('Rp90.000.000'), findsNothing);
    }
    lain
      ..galat = _akses
      ..penahan!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Rp90.000.000'), findsNothing);
    expect(find.text(_akses.pesan), findsOneWidget);
  });

  testWidgets('laporan ditolak, lalu dicoba lagi', (tester) async {
    layanan.galat = _akses;
    await buka(tester);
    expect(find.text(_akses.pesan), findsOneWidget);

    layanan.galat = StateError('rusak');
    await tekan(tester, find.text('Coba lagi'));
    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);

    layanan.galat = null;
    await tekan(tester, find.text('Coba lagi'));
    expect(find.text('Rp90.000.000'), findsOneWidget);
  });

  testWidgets('daftar kapal dan pelayaran gagal dimuat', (tester) async {
    final kapal = LayananKapalPalsu()..galat = _akses;
    final pantauan = LayananPantauanPalsu()..galat = _akses;
    await buka(tester, kapal: kapal, pantauan: pantauan);
    kapal.galat = null;
    await tekan(tester, find.text('Coba lagi'));
    expect(find.text(_akses.pesan), findsOneWidget);
    pantauan.galat = null;
    await tekan(tester, find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(layanan.diminta, isNotEmpty);
  });

  testWidgets('belum punya kapal', (tester) async {
    await buka(tester, kapal: LayananKapalPalsu(kapal: const []));
    await tekan(tester, find.text('Isi profil kapal'));
    expect(tab, [4]);
    expect(layanan.diminta, isEmpty);
  });

  for (final skala in [1.0, 2.0]) {
    testWidgets('muat di layar 320 dengan huruf ${skala}x', (tester) async {
      await buka(tester, layar: const Size(320, 640), skalaHuruf: skala);
      for (final periode in JenisPeriode.values) {
        await tekan(tester, find.text(periode.label));
        expect(tester.takeException(), isNull, reason: periode.label);
      }
    });
  }

  test('data tiruan: laba sama dengan rincian, dan ditolak di rilis', () async {
    final tiruan = _LayananPalsu();
    for (var bulan = 0; bulan <= 12; bulan++) {
      final (:adaData, :keuangan) = await tiruan.muat((
        idKapal: idJaya,
        periode: bulan == 0 ? JenisPeriode.tahun : JenisPeriode.bulan,
        idPelayaran: null,
        tahun: 2026,
        bulan: bulan == 0 ? null : bulan,
      ));
      expect(
        keuangan.labaRugi,
        keuangan.pendapatan -
            keuangan.biayaOperasional -
            keuangan.biayaPerawatan,
      );
      expect(adaData, const [0, 7, 9, 12].contains(bulan));
    }

    final rilis = LayananLaporanTiruan(
      LayananUsulanPalsu(),
      jeda: Duration.zero,
      rilis: true,
    );
    await expectLater(
      rilis.muat((
        idKapal: idJaya,
        periode: JenisPeriode.tahun,
        idPelayaran: null,
        tahun: 2026,
        bulan: null,
      )),
      throwsA(isA<GalatCatatan>()),
    );
  });
}
