import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku_web/app/aplikasi.dart';
import 'package:nelayanku_web/app/rute.dart';
import 'package:nelayanku_web/data/akun.dart';
import 'package:nelayanku_web/data/layanan_akun_tiruan.dart';
import 'package:nelayanku_web/data/sesi.dart';
import 'package:ui_kit/ui_kit.dart';

/// Layanan yang jawabannya diatur dari tes.
class LayananSesiPalsu implements LayananSesi {
  /// Nama Admin yang sesinya masih berlaku saat web dibuka.
  String? sesiTersimpan;

  /// Isi untuk menggagalkan pemeriksaan sesi saat web dibuka.
  Exception? galatPulihkan;

  /// Isi untuk menggagalkan login atau logout.
  Exception? galat;

  /// Isi untuk menahan jawaban sampai diselesaikan tes.
  Future<void>? tunggu;

  final masukTerkirim = <(String, String)>[];
  int jumlahKeluar = 0;

  @override
  Future<String> masuk({
    required String namaPengguna,
    required String kataSandi,
  }) async {
    masukTerkirim.add((namaPengguna, kataSandi));
    await _jawab();
    return 'Admin Sistem';
  }

  @override
  Future<String?> pulihkan() async {
    final galat = galatPulihkan;
    if (galat != null) throw galat;
    return sesiTersimpan;
  }

  @override
  Future<void> keluar() {
    jumlahKeluar++;
    return _jawab();
  }

  Future<void> _jawab() async {
    await tunggu;
    final galat = this.galat;
    if (galat != null) throw galat;
  }
}

/// Data tiruan tanpa jeda yang bisa digagalkan dan mencatat permintaannya.
class LayananAkunPalsu extends LayananAkunTiruan {
  LayananAkunPalsu({super.akun, super.barisPerHalaman})
    : super(jeda: Duration.zero);

  /// Isi untuk menggagalkan semua permintaan.
  Exception? galat;

  /// Isi untuk menahan buat akun dan reset sandi sampai diselesaikan tes.
  Future<void>? tunggu;

  final cariTerkirim = <String>[];
  final akunTerkirim = <AkunBaru>[];

  /// Perubahan yang diminta, misalnya `nonaktifkan`.
  final perubahan = <String>[];

  void _periksa() {
    final galat = this.galat;
    if (galat != null) throw galat;
  }

  @override
  Future<HalamanAkun> daftar({String cari = '', String? kursor}) async {
    cariTerkirim.add(cari);
    _periksa();
    return super.daftar(cari: cari, kursor: kursor);
  }

  @override
  Future<RingkasanAkun> ringkasan() async {
    _periksa();
    return super.ringkasan();
  }

  @override
  Future<Akun> lihat(String id) async {
    _periksa();
    return super.lihat(id);
  }

  @override
  Future<void> buat(AkunBaru akun) async {
    akunTerkirim.add(akun);
    await tunggu;
    _periksa();
    return super.buat(akun);
  }

  @override
  Future<void> resetSandi(String id, {required String sandiBaru}) async {
    perubahan.add('reset $sandiBaru');
    await tunggu;
    _periksa();
    return super.resetSandi(id, sandiBaru: sandiBaru);
  }

  @override
  Future<void> ubahKapal(String id, {required String idKapal}) async {
    perubahan.add('kapal');
    _periksa();
    return super.ubahKapal(id, idKapal: idKapal);
  }

  @override
  Future<void> ubahAktif(String id, {required bool aktif}) async {
    perubahan.add(aktif ? 'aktifkan' : 'nonaktifkan');
    _periksa();
    return super.ubahAktif(id, aktif: aktif);
  }

  @override
  Future<List<PilihanKapal>> pilihanKapal() async {
    _periksa();
    return super.pilihanKapal();
  }
}

/// Membuka web admin di layar 1440 x 900 dengan [layanan] palsu.
Future<ProviderContainer> bukaWeb(
  WidgetTester tester,
  LayananSesi layanan, {
  LayananAkun? akun,
  Size layar = const Size(1440, 900),
  double skalaHuruf = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = layar;
  tester.platformDispatcher.textScaleFactorTestValue = skalaHuruf;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final wadah = ProviderContainer(
    overrides: [
      layananSesiProvider.overrideWithValue(layanan),
      layananAkunProvider.overrideWithValue(akun ?? LayananAkunPalsu()),
    ],
  );
  addTearDown(wadah.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
  );
  await tester.pumpAndSettle();
  return wadah;
}

/// Memilih kapal di kolom Kapal, misalnya `KM Bahari Mulya – Wati Lestari`.
Future<void> pilihKapal(WidgetTester tester, String kapal) async {
  await tester.tap(
    find.descendant(
      of: find.byType(IsianPilihan<String>),
      matching: find.byType(InputDecorator),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(kapal).last);
  await tester.pumpAndSettle();
}

/// Masuk sebagai Admin lalu membuka [alamat] dengan data [akun].
Future<void> bukaAlamat(
  WidgetTester tester,
  LayananAkun akun,
  String alamat, {
  Size layar = const Size(1440, 900),
  double skalaHuruf = 1,
}) async {
  final wadah = await bukaWeb(
    tester,
    LayananSesiPalsu(),
    akun: akun,
    layar: layar,
    skalaHuruf: skalaHuruf,
  );
  await wadah
      .read(sesiProvider.notifier)
      .masuk(namaPengguna: 'admin.sistem', kataSandi: 'sandi contoh');
  await tester.pumpAndSettle();
  wadah.read(ruterProvider).go(alamat);
  await tester.pumpAndSettle();
}
