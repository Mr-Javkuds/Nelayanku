import 'package:api_client/api_client.dart' as api;

import 'dart:async';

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

  test('data lokal dipancarkan sebelum jawaban server diterima', () async {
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
    final klien = _KlienTunda();
    final container = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_Sesi.new),
        databaseLokalProvider.overrideWithValue(db),
        klienKapalProvider.overrideWithValue(klien),
      ],
    );
    addTearDown(container.dispose);
    final nilai = <DataKapal?>[];
    final langganan = container.listen(
      profilKapalProvider,
      (_, berikut) => berikut.whenData(nilai.add),
    );
    addTearDown(langganan.close);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(nilai.single?.namaKapal, 'Lokal');
    expect(klien.jawaban.isCompleted, isFalse);
    klien.jawaban.complete([_kapal(id: 'dummy-kapal')]);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(nilai.last?.namaKapal, 'Contoh');
  });

  test('klien dummy hanya aktif dengan syarat pakaiKlienDummy', () {
    expect(
      pilihKlienKapal('dev', true, '', _buatKlien) is KlienKapalDummy,
      isTrue,
    );
    expect(
      pilihKlienKapal('demo', true, '', _buatKlien) is KlienKapalDummy,
      isFalse,
    );
    expect(
      pilihKlienKapal('dev', false, '', _buatKlien) is KlienKapalDummy,
      isFalse,
    );
    expect(
      pilihKlienKapal('dev', true, 'https://server.example', _buatKlien)
          is KlienKapalDummy,
      isFalse,
    );
  });

  test('kapal lain dari jawaban server tidak disimpan', () async {
    final db = DatabaseLokal(NativeDatabase.memory());
    addTearDown(db.close);
    final kapalLain = _kapal(id: 'kapal-lain');
    final container = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_Sesi.new),
        databaseLokalProvider.overrideWithValue(db),
        klienKapalProvider.overrideWithValue(_Klien([kapalLain])),
      ],
    );
    addTearDown(container.dispose);
    final langganan = container.listen(profilKapalProvider, (_, _) {});
    addTearDown(langganan.close);
    await container.read(profilKapalProvider.future);
    expect(await db.select(db.kapal).get(), isEmpty);
  });

  test('jawaban lama dibuang setelah sesi berganti', () async {
    final db = DatabaseLokal(NativeDatabase.memory());
    addTearDown(db.close);
    final klien = _KlienTunda();
    final container = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiBisaBerubah.new),
        databaseLokalProvider.overrideWithValue(db),
        klienKapalProvider.overrideWithValue(klien),
      ],
    );
    addTearDown(container.dispose);
    final langganan = container.listen(profilKapalProvider, (_, _) {});
    addTearDown(langganan.close);
    await Future<void>.delayed(Duration.zero);
    (container.read(sesiProvider.notifier) as _SesiBisaBerubah).keluarSesi();
    klien.jawaban.complete([_kapal(id: 'dummy-kapal')]);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(await db.select(db.kapal).get(), isEmpty);
  });

  testWidgets(
    'profil tampil dan kegagalan tanpa cache memberi tombol coba lagi',
    (tester) async {
      final db = DatabaseLokal(NativeDatabase.memory());
      addTearDown(db.close);
      var kembali = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sesiProvider.overrideWith(_Sesi.new),
            databaseLokalProvider.overrideWithValue(db),
            klienKapalProvider.overrideWithValue(const KlienKapalDummy()),
          ],
          child: MaterialApp(
            home: HalamanProfilKapalNelayan(onKembali: () => kembali++),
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
      await tester.tap(find.byTooltip('Kembali'));
      expect(kembali, 1);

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
          child: MaterialApp(home: HalamanProfilKapalNelayan(onKembali: () {})),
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

api.KlienKapal _buatKlien() => _Klien([]);

api.Kapal _kapal({required String id}) => api.Kapal(
  idKapal: id,
  namaKapal: 'Contoh',
  nomorRegistrasi: null,
  pangkalan: 'Juwana',
  catatan: null,
  namaPengelola: 'Pengelola',
  namaNakhoda: 'Nakhoda',
  statusPelayaran: api.StatusPelayaranAktif.berlayar,
  terlambat: true,
  sinkronTerakhir: DateTime.utc(2027),
);

class _Klien implements api.KlienKapal {
  _Klien(this.kapal);
  final List<api.Kapal> kapal;
  @override
  String get alamatServer => 'https://server.example';
  @override
  api.PlatformLogin get platform => api.PlatformLogin.android;
  @override
  Duration get batasWaktu => const Duration(seconds: 1);
  @override
  Future<List<api.Kapal>> daftar({String? token}) async => kapal;
  @override
  Future<api.Kapal> buat({
    String? token,
    required String namaKapal,
    String? nomorRegistrasi,
    String? pangkalan,
    String? catatan,
  }) => throw UnimplementedError();
  @override
  Future<api.Kapal> ubah(
    String id,
    Map<String, String?> perubahan, {
    String? token,
  }) => throw UnimplementedError();
}

class _KlienTunda extends _Klien {
  _KlienTunda() : super([]);
  final jawaban = Completer<List<api.Kapal>>();
  @override
  Future<List<api.Kapal>> daftar({String? token}) => jawaban.future;
}

class _SesiBisaBerubah extends SesiNotifier {
  @override
  Sesi? build() => _sesi;
  static final _sesi = Sesi(
    token: 'lama',
    peran: Peran.nelayan,
    idPengguna: 'u1',
    namaLengkap: 'Nelayan',
    idKapal: 'dummy-kapal',
    kedaluwarsa: DateTime.utc(2028),
  );
  void keluarSesi() => state = null;
}

class _Luring extends _Klien {
  _Luring() : super([]);

  @override
  Future<List<api.Kapal>> daftar({String? token}) async =>
      throw api.GalatServer(status: 503, kode: 'OFFLINE', pesan: 'offline');
}
