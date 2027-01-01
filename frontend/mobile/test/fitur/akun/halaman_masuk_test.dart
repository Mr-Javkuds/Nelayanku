import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:api_client/api_client.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/koneksi_provider.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart' show layananKapalProvider;
import 'package:nelayanku/fitur/kapal/layanan_kapal_tiruan.dart';
import 'package:nelayanku/fitur/pantauan/layanan_pantauan_tiruan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart'
    show layananPantauanProvider, layananPantauanUsulanProvider;
import 'package:ui_kit/ui_kit.dart';

http.Response _json(Object isi, [int status = 200]) =>
    http.Response(jsonEncode(isi), status);

final _nama = find.widgetWithText(IsianTeks, 'Nama pengguna');
final _sandi = find.widgetWithText(IsianSandi, 'Kata sandi');

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues(<String, String>{}));

  /// Membuka aplikasi di halaman masuk, mengisi formulir, lalu menekan tombol.
  Future<ProviderContainer> masuk(
    WidgetTester tester,
    MockClientHandler server,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final klien = api.KlienLogin(
      alamatServer: 'https://contoh.test',
      platform: api.PlatformLogin.android,
      httpClient: MockClient(server),
    );
    final wadah = ProviderContainer(
      overrides: [
        klienLoginProvider.overrideWithValue(klien),
        cekKoneksiProvider.overrideWithValue(() async => true),
        layananKapalProvider.overrideWithValue(
          LayananKapalTiruan(jeda: Duration.zero),
        ),
        layananPantauanProvider.overrideWithValue(
          LayananPantauanTiruan(jeda: Duration.zero),
        ),
        layananPantauanUsulanProvider.overrideWithValue(
          LayananPantauanUsulanTiruan(jeda: Duration.zero),
        ),
      ],
    );
    addTearDown(wadah.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    await tester.pumpAndSettle();
    await tester.enterText(_nama, 'sutrisno');
    await tester.enterText(_sandi, 'sandi-rahasia');
    await tester.tap(find.byType(Tombol));
    await tester.pump();
    return wadah;
  }

  String alamat(ProviderContainer wadah) =>
      wadah.read(ruterProvider).state.uri.path;

  testWidgets('masuk berhasil membuka beranda sesuai peran', (tester) async {
    for (final (peran, tujuan) in [
      ('NELAYAN', '/nelayan/beranda'),
      ('PENGELOLA', '/pengelola/beranda'),
    ]) {
      final wadah = await masuk(tester, (req) async {
        final login = req.url.path == '/api/v1/auth/login';
        return _json({
          if (login) 'token': 'tkn',
          if (login) 'kedaluwarsa': '2027-02-01T00:00:00Z',
          'id_pengguna': 'u1',
          'nama_pengguna': 'sutrisno',
          'nama_lengkap': 'Sutrisno',
          'peran': peran,
          'id_kapal': 'k1',
          'kapal': {'id_kapal': 'k1', 'nama_kapal': 'Maju'},
        });
      });
      await tester.pumpAndSettle();
      // Tanpa animasi transisi tab, beri satu putaran lagi agar Future berantai
      // dengan jeda 0 (daftar kapal lalu beranda pengelola) selesai.
      await tester.pump();
      await tester.pumpAndSettle();
      expect(alamat(wadah), tujuan);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('sandi salah menampilkan pesan server', (tester) async {
    const pesan = 'Nama pengguna atau kata sandi salah';
    final wadah = await masuk(
      tester,
      (_) async =>
          _json({'kode': 'KREDENSIAL_SALAH', 'pesan': pesan, 'kolom': {}}, 401),
    );
    await tester.pumpAndSettle();
    expect(find.text(pesan), findsOneWidget);
    expect(alamat(wadah), ruteMasuk);
  });

  testWidgets('galat per kolom tampil di isiannya', (tester) async {
    await masuk(
      tester,
      (_) async => _json({
        'kode': 'KOLOM_KOSONG',
        'pesan': 'Kolom wajib diisi.',
        'kolom': {
          'nama_pengguna': 'Isi nama pengguna.',
          'kata_sandi': 'Isi kata sandi.',
        },
      }, 400),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<IsianTeks>(_nama).galat, 'Isi nama pengguna.');
    expect(tester.widget<IsianSandi>(_sandi).galat, 'Isi kata sandi.');
  });

  testWidgets('tanpa koneksi: tombol memuat, lalu bisa ditekan lagi', (
    tester,
  ) async {
    var dikirim = 0;
    final jawaban = Completer<http.Response>();
    await masuk(tester, (_) {
      dikirim++;
      return jawaban.future;
    });
    Tombol tombol() => tester.widget(find.byType(Tombol));
    expect(tombol().memuat, isTrue);
    await tester.tap(find.byType(Tombol));
    expect(dikirim, 1);

    jawaban.completeError(const SocketException('offline'));
    await tester.pumpAndSettle();
    expect(
      find.text('Server tidak dapat dijangkau. Periksa koneksi jaringan.'),
      findsOneWidget,
    );
    expect(tombol().memuat, isFalse);
    expect(tombol().onTekan, isNotNull);
  });
}
