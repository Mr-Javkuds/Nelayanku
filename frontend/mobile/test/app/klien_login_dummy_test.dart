import 'package:api_client/api_client.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/klien_login_dummy.dart';

void main() {
  const klien = KlienLoginDummy();
  const akun = <String, api.Peran>{
    'nelayan.dummy': api.Peran.nelayan,
    'pengelola.dummy': api.Peran.pengelola,
    'admin.dummy': api.Peran.admin,
  };

  for (final entry in akun.entries) {
    test(
      'login ${entry.key} mengembalikan peran ${entry.value.name}',
      () async {
        final login = await klien.login(
          namaPengguna: entry.key,
          kataSandi: 'Dummy12345',
        );
        expect(login.peran, entry.value);
        expect(login.token, isNotEmpty);
        expect(login.kedaluwarsa.isAfter(DateTime.now().toUtc()), isTrue);
      },
    );
  }

  test('akun nelayan dummy tertaut ke kapal contoh', () async {
    final login = await klien.login(
      namaPengguna: 'nelayan.dummy',
      kataSandi: 'Dummy12345',
    );
    final saya = await klien.ambilAkunSaya(token: login.token);
    expect(saya.kapal?.idKapal, 'dummy-kapal');
  });

  test('akun pengelola dummy tidak memiliki kapal tertaut', () async {
    final login = await klien.login(
      namaPengguna: 'pengelola.dummy',
      kataSandi: 'Dummy12345',
    );
    expect((await klien.ambilAkunSaya(token: login.token)).kapal, isNull);
  });

  test('sandi salah menghasilkan GalatServer 401', () async {
    await expectLater(
      klien.login(namaPengguna: 'nelayan.dummy', kataSandi: 'salah'),
      throwsA(
        isA<api.GalatServer>()
            .having((error) => error.status, 'status', 401)
            .having((error) => error.kode, 'kode', 'KREDENSIAL_SALAH'),
      ),
    );
  });

  test('nama pengguna tidak dikenal menghasilkan GalatServer 401', () async {
    await expectLater(
      klien.login(namaPengguna: 'lain', kataSandi: 'Dummy12345'),
      throwsA(
        isA<api.GalatServer>().having((error) => error.status, 'status', 401),
      ),
    );
  });

  test('token tidak valid ditolak saat membaca akun', () async {
    await expectLater(
      klien.ambilAkunSaya(token: 'asing'),
      throwsA(
        isA<api.GalatServer>().having((error) => error.status, 'status', 401),
      ),
    );
  });

  test('hanya flavor dev memilih klien dummy', () {
    var dibuat = 0;
    api.KlienLogin server() {
      dibuat++;
      return api.KlienLogin(
        alamatServer: 'https://server.example',
        platform: api.PlatformLogin.android,
      );
    }

    expect(pilihKlienLogin('dev', server), isA<KlienLoginDummy>());
    expect(pilihKlienLogin('prod', server), isA<api.KlienLogin>());
    expect(pilihKlienLogin('staging', server), isA<api.KlienLogin>());
    expect(pilihKlienLogin('demo', server), isA<api.KlienLogin>());
    expect(dibuat, 3);
  });
}
