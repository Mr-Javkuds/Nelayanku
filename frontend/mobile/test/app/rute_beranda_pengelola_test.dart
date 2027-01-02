import 'dart:convert';

import 'package:api_client/api_client.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/koneksi_provider.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/akun/halaman_akun_saya.dart';
import 'package:nelayanku/fitur/akun/halaman_masuk.dart';
import 'package:nelayanku/fitur/beranda_pengelola/beranda_pengelola.dart';
import 'package:nelayanku/fitur/beranda_pengelola/halaman_beranda_pengelola.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../fitur/kapal/bantuan_kapal.dart'
    show LayananKapalPalsu, idAbadi, idJaya;
import '../fitur/pantauan/bantuan_pantauan.dart'
    show LayananPantauanPalsu, LayananUsulanPalsu, sekarang;

class _SesiKontrol extends SesiNotifier {
  _SesiKontrol([this._awal]);

  final Sesi? _awal;

  @override
  Sesi? build() => _awal;

  void atur(Sesi? sesi) {
    state = sesi;
    ref.read(peranProvider.notifier).ubah(sesi?.peran);
  }
}

Sesi _sesi(Peran peran, {String id = 'pgl-1', String nama = 'Budi Hartono'}) =>
    Sesi(
      token: 'token-$id',
      peran: peran,
      idPengguna: id,
      namaLengkap: nama,
      kedaluwarsa: DateTime.utc(2028),
    );

api.KlienLogin _klienLoginPalsu() => api.KlienLogin(
  alamatServer: 'https://contoh.test',
  platform: api.PlatformLogin.android,
  httpClient: MockClient((req) async {
    if (req.url.path == '/api/v1/auth/login') {
      return http.Response(
        jsonEncode({
          'token': 'tkn-pgl',
          'peran': 'PENGELOLA',
          'kedaluwarsa': '2028-01-01T00:00:00Z',
        }),
        200,
      );
    }
    if (req.url.path == '/api/v1/auth/saya') {
      return http.Response(
        jsonEncode({
          'id_pengguna': 'pgl-1',
          'nama_pengguna': 'budi',
          'nama_lengkap': 'Budi Hartono',
          'peran': 'PENGELOLA',
          'kapal': null,
        }),
        200,
      );
    }
    return http.Response('', 204);
  }),
);

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues(<String, String>{}));

  Future<ProviderContainer> buka(
    WidgetTester tester, {
    LayananKapalPalsu? kapal,
    Future<bool> Function()? cekKoneksi,
    Sesi? sesiAwal,
  }) async {
    final sesi = sesiAwal ?? _sesi(Peran.pengelola);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(() => _SesiKontrol(sesi)),
        cekKoneksiProvider.overrideWithValue(cekKoneksi ?? () async => true),
        layananKapalProvider.overrideWithValue(kapal ?? LayananKapalPalsu()),
        layananPantauanProvider.overrideWithValue(LayananPantauanPalsu()),
        layananPantauanUsulanProvider.overrideWithValue(LayananUsulanPalsu()),
        sekarangProvider.overrideWithValue(() => sekarang),
      ],
    );
    addTearDown(wadah.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(sesi.peran);
    await tester.pumpAndSettle();
    return wadah;
  }

  String alamat(ProviderContainer wadah) =>
      wadah.read(ruterProvider).state.uri.path;

  testWidgets('rute beranda pengelola dan isi profil kapal', (tester) async {
    final wadah = await buka(tester, kapal: LayananKapalPalsu(kapal: []));
    expect(alamat(wadah), '/pengelola/beranda');
    expect(find.byType(HalamanBerandaPengelola), findsOneWidget);
    expect(find.byType(BannerBatasFungsi), findsOneWidget);

    await tester.tap(find.text('Isi profil kapal'));
    await tester.pumpAndSettle();
    expect(alamat(wadah), '/pengelola/kapal/tambah');
  });

  testWidgets('menu Akun saya tampilkan profil sesi lalu kembali', (
    tester,
  ) async {
    final wadah = await buka(tester);
    await tester.tap(find.byIcon(Ikon.moreVert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Akun saya'));
    await tester.pumpAndSettle();

    expect(alamat(wadah), '/pengelola/akun');
    expect(find.widgetWithText(BarAtas, 'Akun saya'), findsOneWidget);
    expect(find.text('Budi Hartono'), findsOneWidget);
    expect(find.text('Pengelola'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(alamat(wadah), '/pengelola/beranda');

    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    await tester.pumpAndSettle();
    wadah.read(ruterProvider).go('/pengelola/akun');
    await tester.pumpAndSettle();
    expect(alamat(wadah), '/nelayan/beranda');
  });

  testWidgets('adaKoneksiProvider tampilkan banner offline saat server mati', (
    tester,
  ) async {
    final wadah = await buka(tester, cekKoneksi: () async => false);
    expect(wadah.read(adaKoneksiProvider), isFalse);
    expect(
      find.text('Tidak ada koneksi. Menampilkan data terakhir yang tersimpan.'),
      findsOneWidget,
    );
  });

  test(
    'pilihPemeriksaKoneksi dan galat cek server pada adaKoneksiProvider',
    () async {
      var dipanggil = 0;
      Future<bool> server() async {
        dipanggil++;
        return false;
      }

      expect(await pilihPemeriksaKoneksi('dev', true, '', server)(), isTrue);
      expect(dipanggil, 0);
      expect(await pilihPemeriksaKoneksi('prod', true, '', server)(), isFalse);
      expect(await pilihPemeriksaKoneksi('dev', false, '', server)(), isFalse);
      expect(
        await pilihPemeriksaKoneksi(
          'dev',
          true,
          'https://api.example',
          server,
        )(),
        isFalse,
      );
      expect(dipanggil, 3);

      final wadah = ProviderContainer(
        overrides: [
          cekKoneksiProvider.overrideWithValue(
            () async => throw StateError('x'),
          ),
        ],
      );
      addTearDown(wadah.dispose);
      await expectLater(
        wadah.read(statusKoneksiProvider.future),
        throwsStateError,
      );
      expect(wadah.read(adaKoneksiProvider), isFalse);
    },
  );

  testWidgets(
    'belum masuk ke /pengelola/akun dan Nelayan ke /pengelola/beranda ditolak',
    (tester) async {
      final wadah = ProviderContainer(
        overrides: [
          sesiProvider.overrideWith(_SesiKontrol.new),
          isiSinkronProvider.overrideWith(
            (_) => Stream.value((
              belumTerkirim: const {},
              perluDiperbaiki: const [],
              bisaDibuang: const {},
            )),
          ),
          cekKoneksiProvider.overrideWithValue(() async => true),
          layananKapalProvider.overrideWithValue(LayananKapalPalsu()),
          layananPantauanProvider.overrideWithValue(LayananPantauanPalsu()),
          layananPantauanUsulanProvider.overrideWithValue(LayananUsulanPalsu()),
        ],
      );
      addTearDown(wadah.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
      );
      await tester.pumpAndSettle();

      wadah.read(ruterProvider).go('/pengelola/akun');
      await tester.pumpAndSettle();
      expect(alamat(wadah), ruteMasuk);
      expect(find.byType(HalamanMasuk), findsOneWidget);
      expect(find.byType(HalamanAkunSaya), findsNothing);

      (wadah.read(sesiProvider.notifier) as _SesiKontrol).atur(
        _sesi(Peran.nelayan, id: 'nly-1', nama: 'Sutrisno'),
      );
      await tester.pumpAndSettle();
      wadah.read(ruterProvider).go('/pengelola/beranda');
      await tester.pumpAndSettle();
      expect(alamat(wadah), '/nelayan/beranda');
      expect(find.byType(HalamanBerandaPengelola), findsNothing);
    },
  );

  testWidgets(
    'logout di /pengelola/beranda dan /pengelola/akun kembali ke masuk',
    (tester) async {
      for (final bukaAkun in [false, true]) {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.reset);
        final wadah = ProviderContainer(
          overrides: [
            klienLoginProvider.overrideWithValue(_klienLoginPalsu()),
            cekKoneksiProvider.overrideWithValue(() async => true),
            layananKapalProvider.overrideWithValue(LayananKapalPalsu()),
            layananPantauanProvider.overrideWithValue(LayananPantauanPalsu()),
            layananPantauanUsulanProvider.overrideWithValue(
              LayananUsulanPalsu(),
            ),
            sekarangProvider.overrideWithValue(() => sekarang),
          ],
        );
        addTearDown(wadah.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
        );
        await wadah.read(sesiProvider.notifier).masuk('budi', 'sandi');
        await tester.pumpAndSettle();

        wadah.read(idKapalPilihanProvider.notifier).pilih(idAbadi);
        await tester.pumpAndSettle();
        if (bukaAkun) {
          await tester.tap(find.byIcon(Ikon.moreVert));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Akun saya'));
          await tester.pumpAndSettle();
          expect(alamat(wadah), '/pengelola/akun');
        } else {
          expect(alamat(wadah), '/pengelola/beranda');
        }

        await wadah.read(sesiProvider.notifier).keluar();
        await tester.pumpAndSettle();
        expect(alamat(wadah), ruteMasuk);
        expect(find.byType(HalamanMasuk), findsOneWidget);
        expect(find.byType(HalamanBerandaPengelola), findsNothing);
        expect(find.byType(HalamanAkunSaya), findsNothing);
        expect(wadah.read(sesiProvider), isNull);
        expect(wadah.read(idKapalPilihanProvider), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets('ganti akun dan logout di HalamanAkunSaya tidak bocor', (
    tester,
  ) async {
    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(() => _SesiKontrol(_sesi(Peran.pengelola))),
      ],
    );
    addTearDown(wadah.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: wadah,
        child: MaterialApp(
          theme: temaTerang(),
          home: HalamanAkunSaya(
            onKembali: () {},
            peranHarapan: Peran.pengelola,
          ),
        ),
      ),
    );
    expect(find.text('Budi Hartono'), findsOneWidget);
    expect(find.text('Pengelola'), findsOneWidget);

    final kontrol = wadah.read(sesiProvider.notifier) as _SesiKontrol;
    kontrol.atur(null);
    await tester.pump();
    expect(find.text('Budi Hartono'), findsNothing);
    expect(find.text('Pengelola'), findsNothing);
    expect(find.text('-'), findsNWidgets(2));

    kontrol.atur(_sesi(Peran.nelayan, id: 'nly-1', nama: 'Sutrisno'));
    await tester.pump();
    expect(find.text('Sutrisno'), findsNothing);
    expect(find.text('Nelayan'), findsNothing);
    expect(find.text('-'), findsNWidgets(2));

    kontrol.atur(_sesi(Peran.pengelola, id: 'pgl-2', nama: 'Siti Rahma'));
    await tester.pump();
    expect(find.text('Budi Hartono'), findsNothing);
    expect(find.text('Siti Rahma'), findsOneWidget);
    expect(find.text('Pengelola'), findsOneWidget);
  });

  test('provider kapal, pantauan, pilihan kapal, dan beranda terikat ke sesi Pengelola', () async {
    final wadah = ProviderContainer(
      overrides: [sesiProvider.overrideWith(_SesiKontrol.new)],
    );
    addTearDown(wadah.dispose);
    final kontrol = wadah.read(sesiProvider.notifier) as _SesiKontrol;
    final ditolak = throwsA(
      isA<ProviderException>().having(
        (e) => e.exception,
        'galat',
        isA<StateError>(),
      ),
    );

    for (final sesiNonPengelola in [
      null,
      _sesi(Peran.nelayan, id: 'nly-1', nama: 'Sutrisno'),
    ]) {
      kontrol.atur(sesiNonPengelola);
      expect(() => wadah.read(layananKapalProvider), ditolak);
      expect(() => wadah.read(layananPantauanProvider), ditolak);
      expect(() => wadah.read(layananPantauanUsulanProvider), ditolak);
      expect(() => wadah.read(layananBerandaProvider), ditolak);
      await expectLater(
        wadah.read(daftarKapalProvider.future),
        throwsStateError,
      );
      await expectLater(
        wadah.read(berandaPengelolaProvider(idJaya).future),
        throwsStateError,
      );
      wadah.read(idKapalPilihanProvider.notifier).pilih(idAbadi);
      expect(wadah.read(idKapalPilihanProvider), isNull);
    }

    kontrol.atur(_sesi(Peran.pengelola, id: 'pgl-a', nama: 'Akun A'));
    final kapalA = wadah.read(layananKapalProvider);
    final pantauanA = wadah.read(layananPantauanProvider);
    final usulanA = wadah.read(layananPantauanUsulanProvider);
    final berandaA = wadah.read(layananBerandaProvider);
    await kapalA.buat((
      namaKapal: 'KM Rahasia A',
      nomorRegistrasi: null,
      pangkalan: pangkalanBawaan,
      catatan: null,
    ));
    wadah.read(idKapalPilihanProvider.notifier).pilih(idAbadi);
    expect(wadah.read(idKapalPilihanProvider), idAbadi);
    expect(
      (await wadah.read(daftarKapalProvider.future))
          .map((k) => k.profil.namaKapal),
      contains('KM Rahasia A'),
    );

    kontrol.atur(_sesi(Peran.pengelola, id: 'pgl-b', nama: 'Akun B'));
    expect(wadah.read(idKapalPilihanProvider), isNull);
    expect(wadah.read(layananKapalProvider), isNot(same(kapalA)));
    expect(wadah.read(layananPantauanProvider), isNot(same(pantauanA)));
    expect(wadah.read(layananPantauanUsulanProvider), isNot(same(usulanA)));
    expect(wadah.read(layananBerandaProvider), isNot(same(berandaA)));
    final kapalB = await wadah.read(daftarKapalProvider.future);
    expect(
      kapalB.map((k) => k.profil.namaKapal),
      isNot(contains('KM Rahasia A')),
    );
    expect(
      (await wadah.read(berandaPengelolaProvider(idJaya).future)).pelayaran,
      isNotNull,
    );

    kontrol.atur(null);
    expect(wadah.read(idKapalPilihanProvider), isNull);
    await expectLater(wadah.read(daftarKapalProvider.future), throwsStateError);
    await expectLater(
      wadah.read(berandaPengelolaProvider(idJaya).future),
      throwsStateError,
    );
  });
}
