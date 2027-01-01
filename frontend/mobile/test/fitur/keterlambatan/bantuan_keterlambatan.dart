import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/koneksi_provider.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart' show layananKapalProvider;
import 'package:nelayanku/fitur/keterlambatan/keterlambatan.dart';
import 'package:nelayanku/fitur/keterlambatan/layanan_keterlambatan_tiruan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../kapal/bantuan_kapal.dart' show LayananKapalPalsu;

const idAktif = '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c5001';
const idDireset = '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c5002';

/// Data tiruan tanpa jeda yang bisa digagalkan.
class LayananKeterlambatanPalsu extends LayananKeterlambatanTiruan {
  LayananKeterlambatanPalsu({super.kasus})
    : super(jeda: Duration.zero, rilis: false);

  Object? galat;

  /// Penolakan khusus saat mencatat tindak lanjut.
  Object? galatCatat;

  /// Diisi untuk menahan pencatatan sampai diselesaikan tes.
  Completer<void>? penahanCatat;
  final List<IsianTindakLanjut> diterima = [];

  @override
  Future<HalamanKasus> daftar({required bool aktif, String? kursor}) async {
    if (galat case final galat?) throw galat;
    return super.daftar(aktif: aktif, kursor: kursor);
  }

  @override
  Future<DetailKasus> detail(String idKasus) async {
    if (galat case final galat?) throw galat;
    return super.detail(idKasus);
  }

  @override
  Future<void> catatTindakLanjut(
    String idKasus,
    IsianTindakLanjut isian,
  ) async {
    diterima.add(isian);
    await penahanCatat?.future;
    if (galatCatat case final galat?) throw galat;
    return super.catatTindakLanjut(idKasus, isian);
  }
}

class SesiKontrol extends SesiNotifier {
  @override
  Sesi? build() => _sesi('a');

  void gantiAkun(String id) => state = _sesi(id);

  static Sesi _sesi(String id) => Sesi(
    token: 'token-$id',
    peran: Peran.pengelola,
    idPengguna: id,
    namaLengkap: 'Budi Hartono',
    kedaluwarsa: DateTime.utc(2028),
  );
}

/// Kasus aktif contoh dengan sebagian isinya diganti.
DetailKasus buatKasus({
  int hariTerlambat = 36,
  List<AmbangTerkirim> ambang = const [],
  List<TindakLanjut> tindakLanjut = const [],
}) {
  final contoh = LayananKeterlambatanTiruan.contoh.first;
  final kasus = contoh.kasus;
  return (
    kasus: (
      id: kasus.id,
      namaKapal: kasus.namaKapal,
      idPelayaran: kasus.idPelayaran,
      kodePelayaran: kasus.kodePelayaran,
      status: kasus.status,
      estimasiAcuan: kasus.estimasiAcuan,
      hariTerlambat: hariTerlambat,
      ambangTerkirim: ambang,
      ditutupPada: null,
      jumlahTindakLanjut: tindakLanjut.length,
      tindakLanjutTerakhir: tindakLanjut.lastOrNull?.waktu,
    ),
    sinkronTerakhir: null,
    persinggahanTerakhir: null,
    riwayatEstimasi: contoh.riwayatEstimasi.take(1).toList(),
    tindakLanjut: tindakLanjut,
  );
}

/// Membuka [halaman] di layar HP. [layanan] dipilih menurut id Pengelola.
Future<ProviderContainer> bukaLayar(
  WidgetTester tester,
  Widget halaman,
  LayananKeterlambatan Function(String idPengelola) layanan, {
  Size layar = const Size(390, 844),
  double skalaHuruf = 1,
  bool terhubung = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = layar;
  tester.platformDispatcher.textScaleFactorTestValue = skalaHuruf;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final wadah = ProviderContainer(
    overrides: [
      sesiProvider.overrideWith(SesiKontrol.new),
      layananKeterlambatanProvider.overrideWith(
        (ref) => layanan(butuhSesiPengelola(ref)),
      ),
      layananKapalProvider.overrideWithValue(LayananKapalPalsu()),
      adaKoneksiProvider.overrideWithValue(terhubung),
    ],
  );
  addTearDown(wadah.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: wadah,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: temaTerang(),
        home: halaman,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return wadah;
}

Future<void> tekan(WidgetTester tester, Finder tombol) async {
  await tester.ensureVisible(tombol);
  await tester.pumpAndSettle();
  await tester.tap(tombol);
  await tester.pumpAndSettle();
}
