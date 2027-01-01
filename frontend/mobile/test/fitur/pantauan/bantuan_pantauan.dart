import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart' show layananKapalProvider;
import 'package:nelayanku/fitur/pantauan/layanan_pantauan_tiruan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../kapal/bantuan_kapal.dart' show LayananKapalPalsu;

class _SesiPengelola extends SesiNotifier {
  @override
  Sesi? build() => Sesi(
    token: 'token',
    peran: Peran.pengelola,
    idPengguna: 'u1',
    namaLengkap: 'Budi Hartono',
    kedaluwarsa: DateTime.utc(2028),
  );
}

const idBerlayar = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f2001';
const idSelesai = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f2009';
const idDibatalkan = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f2007';

/// Tanggal "hari ini" di dokumen desain.
final sekarang = DateTime(2026, 12, 21, 9, 30);

/// Data tiruan tanpa jeda yang bisa digagalkan.
class LayananPantauanPalsu extends LayananPantauanTiruan {
  LayananPantauanPalsu({super.pelayaran, super.estimasi})
    : super(jeda: Duration.zero, rilis: false);

  Exception? galat;

  void _periksa() {
    final galat = this.galat;
    if (galat != null) throw galat;
  }

  @override
  Future<HalamanPelayaran> daftar(String idKapal, {String? kursor}) async {
    _periksa();
    return super.daftar(idKapal, kursor: kursor);
  }

  @override
  Future<DetailPelayaran> detail(String idPelayaran) async {
    _periksa();
    return super.detail(idPelayaran);
  }
}

class LayananUsulanPalsu extends LayananPantauanUsulanTiruan {
  LayananUsulanPalsu() : super(jeda: Duration.zero, rilis: false);

  Exception? galat;

  /// Pengganti angka contoh.
  Keuangan? angka;

  @override
  Future<Keuangan> keuangan(String idPelayaran) async {
    final galat = this.galat;
    if (galat != null) throw galat;
    return angka ?? await super.keuangan(idPelayaran);
  }

  @override
  Future<List<CatatanPerawatan>> perawatan(String idKapal) async {
    final galat = this.galat;
    if (galat != null) throw galat;
    return super.perawatan(idKapal);
  }
}

/// Pelayaran contoh yang sedang berlayar dengan sebagian isinya diganti.
DetailPelayaran buatDetail({
  String id = idBerlayar,
  String kode = 'PLY-2026-014',
  StatusPelayaran status = StatusPelayaran.berlayar,
  DateTime? estimasiPulang,
  String? alasanBatal,
  bool terlambat = false,
  int versi = 1,
  DateTime? sinkronTerakhir,
  List<Persinggahan> persinggahan = const [],
  List<Tangkapan> tangkapan = const [],
  List<Penjualan> penjualan = const [],
}) {
  final contoh = LayananPantauanTiruan.contoh.first.pelayaran;
  return (
    pelayaran: (
      id: id,
      idKapal: contoh.idKapal,
      kode: kode,
      status: status,
      rencanaBerangkat: contoh.rencanaBerangkat,
      waktuBerangkat: status == StatusPelayaran.persiapan
          ? null
          : contoh.waktuBerangkat,
      estimasiPulang: estimasiPulang ?? contoh.estimasiPulang,
      waktuPulangAktual: null,
      alasanBatal: alasanBatal,
      terlambat: terlambat,
      versi: versi,
    ),
    sinkronTerakhir: sinkronTerakhir,
    checklist: const [],
    persinggahan: persinggahan,
    tangkapan: tangkapan,
    stokIkan: const [],
    penjualan: penjualan,
    biaya: const [],
    perawatan: const [],
  );
}

Future<void> tekan(WidgetTester tester, Finder tombol) async {
  await tester.ensureVisible(tombol);
  await tester.pumpAndSettle();
  await tester.tap(tombol);
  await tester.pumpAndSettle();
}

/// Membuka [halaman] di layar HP dengan layanan palsu.
Future<void> bukaLayar(
  WidgetTester tester,
  Widget halaman, {
  LayananPantauanPalsu? layanan,
  LayananUsulanPalsu? usulan,
  LayananKapalPalsu? kapal,
  Size layar = const Size(390, 844),
  double skalaHuruf = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = layar;
  tester.platformDispatcher.textScaleFactorTestValue = skalaHuruf;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sesiProvider.overrideWith(_SesiPengelola.new),
        layananPantauanProvider.overrideWithValue(
          layanan ?? LayananPantauanPalsu(),
        ),
        layananPantauanUsulanProvider.overrideWithValue(
          usulan ?? LayananUsulanPalsu(),
        ),
        layananKapalProvider.overrideWithValue(kapal ?? LayananKapalPalsu()),
        sekarangProvider.overrideWithValue(() => sekarang),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaTerang(),
        home: halaman,
      ),
    ),
  );
  await tester.pumpAndSettle();
  // Daftar pelayaran baru dimuat setelah kapalnya ada, dan jeda di antaranya
  // tidak menjadwalkan frame.
  await tester.pump(const Duration(milliseconds: 1));
  await tester.pumpAndSettle();
}
