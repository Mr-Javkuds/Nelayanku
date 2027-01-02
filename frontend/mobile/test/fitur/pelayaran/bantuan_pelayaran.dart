import 'package:api_client/api_client.dart' as api;
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/klien_kapal_dummy.dart';
import 'package:nelayanku/app/klien_login_dummy.dart';
import 'package:nelayanku/app/klien_sinkron_dummy.dart';
import 'package:nelayanku/app/pengirim_antrean.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/profil_kapal/profil_kapal.dart';
import 'package:ui_kit/ui_kit.dart';

const gangguan = 'Terjadi gangguan. Coba lagi nanti.';

/// Sesi Nelayan nomor [nomor] di kapal bernomor sama.
Sesi buatSesi(String nomor) => Sesi(
  token: 'token',
  peran: Peran.nelayan,
  idPengguna: 'pengguna-$nomor',
  namaLengkap: 'Sutrisno',
  idKapal: 'kapal-$nomor',
  kedaluwarsa: DateTime.utc(2028),
);

class _SesiPalsu extends SesiNotifier {
  @override
  Sesi? build() => buatSesi('1');

  void ganti(Sesi sesi) => state = sesi;
}

void gantiAkun(ProviderContainer wadah, String nomor) =>
    (wadah.read(sesiProvider.notifier) as _SesiPalsu).ganti(buatSesi(nomor));

/// Tes pelayaran berjalan offline, jadi antrean tetap menunggu.
class _KlienOffline extends KlienSinkronDummy {
  const _KlienOffline();

  @override
  Future<bool> cekServer() async => false;
}

/// Profil kapal dibaca dari database lokal.
class _KapalOffline extends KlienKapalDummy {
  const _KapalOffline();

  @override
  Future<List<api.Kapal>> daftar({String? token}) async =>
      throw const api.GalatKomunikasi(
        jenis: api.JenisGalatKomunikasi.tidakTerjangkau,
        pesan: 'Server tidak dapat dijangkau.',
      );
}

/// Wadah berisi sesi nomor 1 dan database di memori. Tanpa [klien], server
/// dianggap tidak terjangkau.
ProviderContainer buatWadah({
  KlienSinkronDummy klien = const _KlienOffline(),
  KlienKapalDummy klienKapal = const _KapalOffline(),
}) {
  // Tes ganti akun membuka dua database, masing-masing di memori sendiri.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return ProviderContainer(
    overrides: [
      sesiProvider.overrideWith(_SesiPalsu.new),
      pembukaDatabaseProvider.overrideWithValue((_) => NativeDatabase.memory()),
      klienSinkronProvider.overrideWithValue(klien),
      klienKapalProvider.overrideWithValue(klienKapal),
      klienLoginProvider.overrideWithValue(const KlienLoginDummy()),
    ],
  );
}

Future<void> bukaLayar(
  WidgetTester tester,
  ProviderContainer wadah,
  Widget layar, {
  double tinggi = 844,
  double? skalaHuruf,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(390, tinggi);
  addTearDown(tester.view.reset);
  final isi = skalaHuruf == null
      ? layar
      : Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(skalaHuruf)),
            child: layar,
          ),
        );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: wadah,
      child: MaterialApp(theme: temaTerang(), home: isi),
    ),
  );
  await tester.pumpAndSettle();
}

/// Menutup layar dan database, supaya tidak ada timer drift yang tersisa.
Future<void> tutupLayar(WidgetTester tester, ProviderContainer wadah) async {
  await tester.pumpWidget(const SizedBox());
  wadah.dispose();
  await tester.pump(const Duration(seconds: 1));
}

/// Menandai semua item checklist Siap, supaya bisa mulai berlayar.
Future<void> siapkanChecklist(DatabaseLokal db) => db
    .update(db.checklist)
    .write(const ChecklistCompanion(status: Value('Siap')));
