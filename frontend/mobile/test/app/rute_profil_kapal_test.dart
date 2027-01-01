import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/klien_kapal_dummy.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/fitur/akun/halaman_masuk.dart';
import 'package:nelayanku/fitur/profil_kapal/halaman_profil_kapal.dart';

import '../fitur/pelayaran/bantuan_pelayaran.dart';

void main() {
  testWidgets('Beranda, menu, Profil kapal, lalu kembali', (tester) async {
    final wadah = buatWadah();
    final db = wadah.read(databaseLokalProvider);
    await db
        .into(db.kapal)
        .insert(
          KapalCompanion.insert(
            idKapal: 'kapal-1',
            namaKapal: 'KM Sinar Laut',
            pangkalan: 'Juwana',
            namaPengelola: 'Hartono',
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil kapal'));
    await tester.pumpAndSettle();
    expect(find.text('KM Sinar Laut'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.byType(HalamanProfilKapalNelayan), findsNothing);
    expect(find.byTooltip('Menu'), findsOneWidget);

    // Ikon menu hanya ada di Beranda.
    wadah.read(ruterProvider).go('/nelayan/catatan');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Menu'), findsNothing);
    await tutupLayar(tester, wadah);
  });

  testWidgets('sesi habis: Login lagi membuka layar Masuk', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    // Klien dummy menjawab 401 untuk token sesi tes.
    final wadah = buatWadah(klienKapal: const KlienKapalDummy());
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    wadah.read(ruterProvider).go('/nelayan/profil-kapal');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Login lagi'));
    await tester.pumpAndSettle();
    expect(find.byType(HalamanMasuk), findsOneWidget);
    await tutupLayar(tester, wadah);
  });

  test('Profil kapal hanya untuk Nelayan yang sudah masuk', () {
    const alamat = '/nelayan/profil-kapal';
    expect(alihkan(Peran.pengelola, alamat), '/pengelola/beranda');
    expect(alihkan(null, alamat), ruteMasuk);
  });
}
