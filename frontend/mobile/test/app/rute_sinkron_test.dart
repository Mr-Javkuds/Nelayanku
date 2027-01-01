import 'package:api_client/api_client.dart' as api;
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/klien_sinkron_dummy.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/fitur/hasil/hasil.dart';
import 'package:nelayanku/fitur/sinkronisasi/halaman_status_sinkronisasi.dart';
import 'package:ui_kit/ui_kit.dart';

import '../fitur/biaya/bantuan_biaya.dart' show kolom, pilih;
import '../fitur/pelayaran/bantuan_pelayaran.dart';

/// Klien dummy yang kirimannya gagal selama [gagal] bernilai `true`.
class _KlienGagalDulu extends KlienSinkronDummy {
  bool gagal = true;

  @override
  Future<List<api.HasilOperasi>> kirimPerubahan(
    List<Map<String, dynamic>> operasi, {
    String? token,
  }) async {
    if (gagal) {
      throw const api.GalatKomunikasi(
        jenis: api.JenisGalatKomunikasi.jawabanTidakSah,
        pesan: 'Jawaban server tidak sah.',
      );
    }
    return super.kirimPerubahan(operasi, token: token);
  }
}

void main() {
  const terkirim = 'Semua data sudah terkirim.';

  testWidgets('tangkapan terkirim lewat tab Sinkron', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.reset);
    // Tempat waktu sinkron terakhir disimpan.
    FlutterSecureStorage.setMockInitialValues({});
    final klien = _KlienGagalDulu();
    final wadah = buatWadah(klien: klien);
    final db = wadah.read(databaseLokalProvider);
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p1',
            idKapal: 'kapal-1',
            status: 'Berlayar',
            tglRencanaBerangkat: '2026-01-05',
            waktuBerangkat: Value(DateTime.utc(2026, 1, 5)),
            estimasiPulang: DateTime.utc(2026, 6, 30),
          ),
        );
    await wadah.read(layananHasilProvider).tambahJenis(nama: 'Tongkol');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    wadah.read(ruterProvider).go('/nelayan/tangkapan');
    await tester.pumpAndSettle();

    await pilih(tester, 'Pilih jenis ikan', 'Tongkol');
    await tester.enterText(kolom('Berat (kg)'), '400');
    await tester.tap(find.text('Catat tangkapan'));
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Lencana di bilah atas dan menu bawah membuka layar yang sama.
    await tester.tap(find.byType(LencanaSinkron));
    await tester.pumpAndSettle();
    expect(find.byType(HalamanStatusSinkronisasi), findsOneWidget);
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.byType(HalamanStatusSinkronisasi), findsNothing);
    await tester.tap(find.text('Sinkron'));
    await tester.pumpAndSettle();
    expect(find.text('Data menunggu'), findsOneWidget);
    expect(find.text(terkirim), findsNothing);

    klien.gagal = false;
    await tester.tap(find.text('Sinkron sekarang'));
    await tester.pumpAndSettle();
    expect(find.text(terkirim), findsOneWidget);
    expect(find.byType(LencanaSinkron), findsNothing);
    await tutupLayar(tester, wadah);
  });

  test('tab Sinkron hanya untuk Nelayan yang sudah masuk', () {
    expect(alihkan(Peran.nelayan, '/nelayan/sinkron'), isNull);
    expect(alihkan(Peran.pengelola, '/nelayan/sinkron'), '/pengelola/beranda');
    expect(alihkan(null, '/nelayan/sinkron'), ruteMasuk);
  });
}
