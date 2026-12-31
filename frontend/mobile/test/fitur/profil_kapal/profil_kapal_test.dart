import 'package:api_client/api_client.dart' as api;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/klien_kapal_dummy.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/profil_kapal/profil_kapal.dart';
import 'package:nelayanku/fitur/profil_kapal/halaman_profil_kapal.dart';

class _Sesi extends SesiNotifier {
  @override
  Sesi? build() => Sesi(
    token: 'dummy-token-dummy-nelayan',
    peran: Peran.nelayan,
    idPengguna: 'u1',
    namaLengkap: 'Nelayan',
    idKapal: 'dummy-kapal',
    kedaluwarsa: DateTime.utc(2028),
  );
}

void main() {
  test('GET kapal disimpan ke tabel lokal dengan waktu UTC', () async {
    final db = DatabaseLokal(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_Sesi.new),
        databaseLokalProvider.overrideWithValue(db),
        klienKapalProvider.overrideWithValue(const KlienKapalDummy()),
      ],
    );
    addTearDown(container.dispose);

    final langganan = container.listen(profilKapalProvider, (_, _) {});
    addTearDown(langganan.close);
    final kapal = await container.read(profilKapalProvider.future);
    expect(kapal?.idKapal, 'dummy-kapal');
    expect(kapal?.sinkronTerakhir?.isUtc, isTrue);
    expect((await db.select(db.kapal).get()).single.namaKapal, 'Kapal Dummy');
  });

  test('tanpa sinyal menggunakan data terakhir dari database', () async {
    final db = DatabaseLokal(NativeDatabase.memory());
    addTearDown(db.close);
    await db
        .into(db.kapal)
        .insert(
          KapalCompanion.insert(
            idKapal: 'dummy-kapal',
            namaKapal: 'Lokal',
            pangkalan: 'Juwana',
            namaPengelola: 'Pengelola',
          ),
        );
    final container = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_Sesi.new),
        databaseLokalProvider.overrideWithValue(db),
        klienKapalProvider.overrideWithValue(_Luring()),
      ],
    );
    addTearDown(container.dispose);

    final langganan = container.listen(profilKapalProvider, (_, _) {});
    addTearDown(langganan.close);
    expect(
      (await container.read(profilKapalProvider.future))?.namaKapal,
      'Lokal',
    );
  });

  test('klien dummy hanya aktif dengan syarat pakaiKlienDummy', () {
    expect(kapalDummyAktif('dev', true, ''), isTrue);
    expect(kapalDummyAktif('demo', true, ''), isFalse);
    expect(kapalDummyAktif('dev', false, ''), isFalse);
    expect(kapalDummyAktif('dev', true, 'https://server.example'), isFalse);
  });

  testWidgets(
    'profil tampil dan kegagalan tanpa cache memberi tombol coba lagi',
    (tester) async {
      final db = DatabaseLokal(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sesiProvider.overrideWith(_Sesi.new),
            databaseLokalProvider.overrideWithValue(db),
            klienKapalProvider.overrideWithValue(const KlienKapalDummy()),
          ],
          child: const MaterialApp(
            home: HalamanProfilKapalNelayan(onKembali: _abaikan),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kapal Dummy'), findsOneWidget);
      expect(
        find.text('Profil kapal dikelola oleh pengelola.'),
        findsOneWidget,
      );
      expect(find.text('Simpan'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await db.close();
      final dbKosong = DatabaseLokal(NativeDatabase.memory());
      addTearDown(dbKosong.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sesiProvider.overrideWith(_Sesi.new),
            databaseLokalProvider.overrideWithValue(dbKosong),
            klienKapalProvider.overrideWithValue(_Luring()),
          ],
          child: const MaterialApp(
            home: HalamanProfilKapalNelayan(onKembali: _abaikan),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Data kapal tidak tersedia. Periksa koneksi internet.'),
        findsOneWidget,
      );
      expect(find.text('Coba lagi'), findsOneWidget);
    },
  );
}

void _abaikan() {}

class _Luring {
  Future<List<api.Kapal>> daftar({String? token}) async =>
      throw api.GalatServer(status: 503, kode: 'OFFLINE', pesan: 'offline');
}
