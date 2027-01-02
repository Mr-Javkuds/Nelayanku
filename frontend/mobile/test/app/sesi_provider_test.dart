import 'dart:convert';
import 'dart:io';

import 'package:api_client/api_client.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nelayanku/app/klien_login_dummy.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';

void main() {
  const penyimpanan = PenyimpananSesi();
  final besok = DateTime.now().toUtc().add(const Duration(hours: 12));
  final kemarin = DateTime.now().toUtc().subtract(const Duration(hours: 1));

  setUp(() => FlutterSecureStorage.setMockInitialValues(<String, String>{}));

  http.Response jsonRes(Object isi, [int status = 200]) =>
      http.Response(jsonEncode(isi), status);

  Sesi sesi(
    Peran peran,
    DateTime habis, {
    String? namaPengguna,
    String? idKapal,
    String? namaKapal,
    String token = 'tkn-rahasia',
  }) => Sesi(
    token: token,
    peran: peran,
    idPengguna: 'u1',
    namaLengkap: 'Sutrisno',
    namaPengguna: namaPengguna,
    idKapal: idKapal,
    namaKapal: namaKapal,
    kedaluwarsa: habis,
  );

  ProviderContainer wadah(MockClientHandler handler) {
    final klien = api.KlienLogin(
      alamatServer: 'https://contoh.test',
      platform: api.PlatformLogin.android,
      httpClient: MockClient(handler),
    );
    final c = ProviderContainer(
      overrides: [klienLoginProvider.overrideWithValue(klien)],
    );
    addTearDown(c.dispose);
    return c;
  }

  MockClientHandler server(
    String peran, {
    Map<String, Object?>? kapal,
    int statusSaya = 200,
    void Function()? onLogout,
  }) => (req) async {
    if (req.url.path == '/api/v1/auth/login') {
      return jsonRes({
        'token': 'tkn-rahasia',
        'peran': peran,
        'id_kapal': kapal?['id_kapal'],
        'kedaluwarsa': besok.toIso8601String(),
      });
    }
    if (req.url.path == '/api/v1/auth/saya') {
      if (statusSaya != 200) {
        return jsonRes({
          'kode': 'G',
          'pesan': 'Server galat.',
          'kolom': {},
        }, statusSaya);
      }
      return jsonRes({
        'id_pengguna': 'u1',
        'nama_pengguna': 'sutrisno',
        'nama_lengkap': 'Sutrisno',
        'peran': peran,
        'kapal': kapal,
      });
    }
    if (req.url.path == '/api/v1/auth/logout') {
      onLogout?.call();
      return http.Response('', 204);
    }
    throw StateError(req.url.path);
  };

  test('masuk Nelayan dan Pengelola menyimpan sesi', () async {
    final c1 = wadah(
      server('NELAYAN', kapal: {'id_kapal': 'k1', 'nama_kapal': 'Maju'}),
    );
    await c1.read(sesiProvider.notifier).masuk('sutrisno', 'sandi-rahasia');
    final s = c1.read(sesiProvider)!;
    expect(c1.read(peranProvider), Peran.nelayan);
    expect(s.namaPengguna, 'sutrisno');
    expect(s.idKapal, 'k1');
    expect(s.namaKapal, 'Maju');
    final tersimpan = (await penyimpanan.baca())!;
    expect(tersimpan.token, 'tkn-rahasia');
    expect(tersimpan.namaPengguna, 'sutrisno');
    expect(tersimpan.namaKapal, 'Maju');
    expect(s.toString(), isNot(contains('tkn-rahasia')));
    expect(s.toString(), isNot(contains('sandi-rahasia')));

    final c2 = wadah(server('PENGELOLA'));
    await c2.read(sesiProvider.notifier).masuk('bos', 'sandi-bos');
    expect(c2.read(peranProvider), Peran.pengelola);
    expect(c2.read(sesiProvider)?.namaPengguna, 'sutrisno');
    expect(c2.read(sesiProvider)?.idKapal, isNull);
    expect(c2.read(sesiProvider)?.namaKapal, isNull);
  });

  test(
    'masuk ADMIN, Nelayan tanpa kapal, dan /saya 500 memanggil logout',
    () async {
      for (final (peran, status, pesan) in [
        ('ADMIN', 200, 'Gunakan aplikasi yang sesuai untuk peran Anda.'),
        ('NELAYAN', 200, 'Akun belum dapat digunakan. Hubungi Admin.'),
        ('NELAYAN', 500, 'Server galat.'),
      ]) {
        var keluar = false;
        final c = wadah(
          server(peran, statusSaya: status, onLogout: () => keluar = true),
        );
        await expectLater(
          c.read(sesiProvider.notifier).masuk('u', 's'),
          throwsA(
            predicate<Object>(
              (e) =>
                  (e is api.GalatPermintaan && e.pesan == pesan) ||
                  (e is api.GalatServer && e.status == 500 && e.pesan == pesan),
            ),
          ),
        );
        expect(keluar, isTrue);
        expect(await penyimpanan.baca(), isNull);
        expect(c.read(peranProvider), isNull);
      }
    },
  );

  test(
    'pulihkan menangani sesi aktif, Pengelola habis, dan Nelayan habis',
    () async {
      var panggil = 0;
      final c = wadah((_) => throw StateError('${++panggil}'));
      final n = c.read(sesiProvider.notifier);

      await penyimpanan.simpan(sesi(Peran.pengelola, besok));
      await n.pulihkan();
      expect(c.read(peranProvider), Peran.pengelola);
      expect(c.read(sesiProvider)?.token, 'tkn-rahasia');

      await penyimpanan.simpan(sesi(Peran.pengelola, kemarin));
      await n.pulihkan();
      expect(await penyimpanan.baca(), isNull);
      expect(c.read(sesiProvider), isNull);
      expect(c.read(peranProvider), isNull);

      await penyimpanan.simpan(sesi(Peran.nelayan, kemarin, idKapal: 'k1'));
      await n.pulihkan();
      expect(c.read(peranProvider), Peran.nelayan);
      expect(c.read(sesiProvider)?.token, 'tkn-rahasia');
      expect((await penyimpanan.baca())?.token, 'tkn-rahasia');
      expect(panggil, 0);
    },
  );

  api.KlienLogin klienAsli() => api.KlienLogin(
    alamatServer: 'https://contoh.test',
    platform: api.PlatformLogin.android,
  );
  api.KlienLogin klienDummy() => const KlienLoginDummy();
  api.KlienLogin tanpaAlamat() => throw const FormatException('ALAMAT_SERVER');

  for (final (nama, token, klien, dipulihkan) in [
    ('sesi asli, klien dummy: ditolak', 'tkn-rahasia', klienDummy, false),
    ('sesi dummy, klien asli: ditolak', 'dummy-token-u1', klienAsli, false),
    ('sesi dummy, klien dummy: pulih', 'dummy-token-u1', klienDummy, true),
    ('sesi asli, tanpa ALAMAT_SERVER: pulih', 'tkn-rahasia', tanpaAlamat, true),
  ]) {
    test('pulihkan: $nama', () async {
      final c = ProviderContainer(
        overrides: [klienLoginProvider.overrideWith((_) => klien())],
      );
      addTearDown(c.dispose);
      await penyimpanan.simpan(
        sesi(Peran.nelayan, besok, idKapal: 'k1', token: token),
      );

      await c.read(sesiProvider.notifier).pulihkan();

      // Tanpa sesi dan peran, rute mengarah ke layar masuk.
      final harapan = dipulihkan ? token : null;
      expect(c.read(sesiProvider)?.token, harapan);
      expect((await penyimpanan.baca())?.token, harapan);
      expect(c.read(peranProvider), dipulihkan ? Peran.nelayan : null);
    });
  }

  test('keluar menghapus sesi lokal walau server SocketException', () async {
    final c = wadah((_) => throw const SocketException('offline'));
    final n = c.read(sesiProvider.notifier);
    await penyimpanan.simpan(sesi(Peran.nelayan, besok, idKapal: 'k1'));
    await n.pulihkan();
    await n.keluar();
    expect(await penyimpanan.baca(), isNull);
    expect(c.read(sesiProvider), isNull);
    expect(c.read(peranProvider), isNull);
  });

  test('keluar memanggil logout server lalu menghapus sesi lokal', () async {
    http.Request? permintaan;
    final c = wadah((req) async {
      permintaan = req;
      return http.Response('', 204);
    });
    final n = c.read(sesiProvider.notifier);
    await penyimpanan.simpan(
      sesi(
        Peran.nelayan,
        besok,
        namaPengguna: 'sutrisno',
        idKapal: 'k1',
        namaKapal: 'Maju',
      ),
    );
    await n.pulihkan();
    expect(c.read(sesiProvider)?.namaPengguna, 'sutrisno');
    expect(c.read(sesiProvider)?.namaKapal, 'Maju');
    await n.keluar();
    expect(permintaan?.method, 'POST');
    expect(permintaan?.url.path, '/api/v1/auth/logout');
    expect(permintaan?.headers['Authorization'], 'Bearer tkn-rahasia');
    expect(await penyimpanan.baca(), isNull);
    expect(c.read(sesiProvider), isNull);
    expect(c.read(peranProvider), isNull);
  });

  test(
    'perbaruiNama tidak menyimpan bila sesi kosong atau sudah berganti',
    () async {
      final c = wadah((_) async => http.Response('', 204));
      final n = c.read(sesiProvider.notifier);

      await n.perbaruiNama('Baru');
      expect(await penyimpanan.baca(), isNull);
      expect(c.read(sesiProvider), isNull);

      await penyimpanan.simpan(sesi(Peran.pengelola, besok, token: 'tkn-baru'));
      await n.pulihkan();
      await n.perbaruiNama('Lama', idPengguna: 'u1', token: 'tkn-lama');
      expect((await penyimpanan.baca())?.namaLengkap, 'Sutrisno');
      expect(c.read(sesiProvider)?.namaLengkap, 'Sutrisno');

      await n.perbaruiNama('Baru', idPengguna: 'u1', token: 'tkn-baru');
      expect((await penyimpanan.baca())?.namaLengkap, 'Baru');
      expect(c.read(sesiProvider)?.namaLengkap, 'Baru');
    },
  );

  test(
    'keluar tidak menghapus atau logout sesi bila id atau token berganti',
    () async {
      var panggilLogout = 0;
      final c = wadah((req) async {
        if (req.url.path == '/api/v1/auth/logout') panggilLogout++;
        return http.Response('', 204);
      });
      final n = c.read(sesiProvider.notifier);

      await penyimpanan.simpan(sesi(Peran.pengelola, besok, token: 'tkn-baru'));
      await n.pulihkan();
      await n.keluar(idPengguna: 'u-lama', token: 'tkn-baru');
      await n.keluar(idPengguna: 'u1', token: 'tkn-lama');
      expect(c.read(sesiProvider)?.token, 'tkn-baru');
      expect((await penyimpanan.baca())?.token, 'tkn-baru');
      expect(panggilLogout, 0);
    },
  );
}
