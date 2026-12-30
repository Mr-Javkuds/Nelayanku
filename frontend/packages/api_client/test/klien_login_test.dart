import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:api_client/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

http.Response _responJson(int status, Object body) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: const {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  group('KlienLogin - login berhasil (200)', () {
    test(
      'berhasil login sebagai Nelayan dan mengirim permintaan sesuai kontrak',
      () async {
        late http.Request permintaanTerkirim;
        final client = MockClient((request) async {
          permintaanTerkirim = request;
          return _responJson(200, {
            'token': 'contoh-token-nelayan',
            'peran': 'NELAYAN',
            'id_kapal': '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001',
            'kedaluwarsa': '2026-12-22T02:30:00Z',
          });
        });

        final klien = KlienLogin(
          alamatServer: 'https://api.nelayanku.example',
          httpClient: client,
        );

        final jawaban = await klien.login(
          namaPengguna: 'sutrisno.nakhoda',
          kataSandi: 'sandi-contoh-123',
        );

        expect(permintaanTerkirim.method, equals('POST'));
        expect(
          permintaanTerkirim.url.toString(),
          equals('https://api.nelayanku.example/api/v1/auth/login'),
        );
        expect(
          permintaanTerkirim.headers['content-type'],
          startsWith('application/json'),
        );
        expect(
          permintaanTerkirim.headers['accept'],
          equals('application/json'),
        );

        final isiPermintaan =
            jsonDecode(permintaanTerkirim.body) as Map<String, Object?>;
        expect(
          isiPermintaan,
          equals({
            'nama_pengguna': 'sutrisno.nakhoda',
            'kata_sandi': 'sandi-contoh-123',
            'platform': 'ANDROID',
          }),
        );

        expect(jawaban.token, equals('contoh-token-nelayan'));
        expect(jawaban.peran, equals(Peran.nelayan));
        expect(jawaban.idKapal, equals('7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001'));
        expect(jawaban.kedaluwarsa, equals(DateTime.utc(2026, 12, 22, 2, 30)));
      },
    );

    test('menangani alamat server yang diakhiri garis miring', () async {
      late Uri urlTerkirim;
      final client = MockClient((request) async {
        urlTerkirim = request.url;
        return _responJson(200, {
          'token': 'contoh-token-nelayan',
          'peran': 'NELAYAN',
          'id_kapal': '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001',
          'kedaluwarsa': '2026-12-22T02:30:00Z',
        });
      });

      final klien = KlienLogin(
        alamatServer: 'http://192.168.1.10:8080///',
        httpClient: client,
      );

      await klien.login(
        namaPengguna: 'sutrisno.nakhoda',
        kataSandi: 'sandi-contoh-123',
      );

      expect(
        urlTerkirim.toString(),
        equals('http://192.168.1.10:8080/api/v1/auth/login'),
      );
    });

    test('berhasil login sebagai Pengelola dengan id_kapal null', () async {
      final client = MockClient((request) async {
        return _responJson(200, {
          'token': 'contoh-token-pengelola',
          'peran': 'PENGELOLA',
          'id_kapal': null,
          'kedaluwarsa': '2026-12-22T04:00:00Z',
        });
      });

      final klien = KlienLogin(
        alamatServer: 'https://api.nelayanku.example/',
        httpClient: client,
      );

      final jawaban = await klien.login(
        namaPengguna: 'budi.pengelola',
        kataSandi: 'sandi-contoh-456',
      );

      expect(jawaban.token, equals('contoh-token-pengelola'));
      expect(jawaban.peran, equals(Peran.pengelola));
      expect(jawaban.idKapal, isNull);
      expect(jawaban.kedaluwarsa, equals(DateTime.utc(2026, 12, 22, 4, 0)));
    });
  });

  group('KlienLogin - galat server sesuai kontrak', () {
    test('400 memuat pesan server apa adanya dan pesan per kolom', () async {
      final client = MockClient((request) async {
        return _responJson(400, {
          'kode': 'KOLOM_KOSONG',
          'pesan': 'Nama pengguna dan kata sandi wajib diisi.',
          'kolom': {'kata_sandi': 'Kata sandi wajib diisi.'},
          'id_permintaan': 'req-400',
        });
      });

      final klien = KlienLogin(
        alamatServer: 'https://api.nelayanku.example',
        httpClient: client,
      );

      await expectLater(
        klien.login(namaPengguna: 'sutrisno.nakhoda', kataSandi: ''),
        throwsA(
          isA<GalatServer>()
              .having((g) => g.status, 'status', 400)
              .having((g) => g.kode, 'kode', 'KOLOM_KOSONG')
              .having(
                (g) => g.pesan,
                'pesan',
                'Nama pengguna dan kata sandi wajib diisi.',
              )
              .having(
                (g) => g.kolom,
                'kolom',
                equals({'kata_sandi': 'Kata sandi wajib diisi.'}),
              )
              .having((g) => g.idPermintaan, 'idPermintaan', 'req-400'),
        ),
      );
    });

    final kasusGalatServer = [
      (
        status: 401,
        kode: 'KREDENSIAL_SALAH',
        pesan: 'Nama pengguna atau kata sandi salah',
        idPermintaan: 'req-401',
      ),
      (
        status: 403,
        kode: 'PLATFORM_TIDAK_SESUAI',
        pesan: 'Gunakan aplikasi yang sesuai untuk peran Anda.',
        idPermintaan: 'req-403',
      ),
      (
        status: 423,
        kode: 'AKUN_TERKUNCI',
        pesan: 'Akun terkunci sementara. Coba lagi dalam 15 menit.',
        idPermintaan: 'req-423',
      ),
      (
        status: 429,
        kode: 'TERLALU_BANYAK_PERMINTAAN',
        pesan: 'Terlalu banyak percobaan. Coba lagi sebentar.',
        idPermintaan: 'req-429',
      ),
      (
        status: 500,
        kode: 'GALAT_SERVER',
        pesan: 'Terjadi gangguan. Coba lagi nanti.',
        idPermintaan: 'req-500',
      ),
    ];

    for (final kasus in kasusGalatServer) {
      test(
        '${kasus.status} menjadi GalatServer dengan pesan server apa adanya',
        () async {
          final client = MockClient((request) async {
            return _responJson(kasus.status, {
              'kode': kasus.kode,
              'pesan': kasus.pesan,
              'kolom': <String, String>{},
              'id_permintaan': kasus.idPermintaan,
            });
          });

          final klien = KlienLogin(
            alamatServer: 'https://api.nelayanku.example',
            httpClient: client,
          );

          await expectLater(
            klien.login(
              namaPengguna: 'sutrisno.nakhoda',
              kataSandi: 'sandi-salah-uji',
            ),
            throwsA(
              isA<GalatServer>()
                  .having((g) => g.status, 'status', kasus.status)
                  .having((g) => g.kode, 'kode', kasus.kode)
                  .having((g) => g.pesan, 'pesan', kasus.pesan)
                  .having((g) => g.kolom, 'kolom', isEmpty)
                  .having(
                    (g) => g.idPermintaan,
                    'idPermintaan',
                    kasus.idPermintaan,
                  ),
            ),
          );
        },
      );
    }
  });

  group('KlienLogin - galat komunikasi dan format rusak', () {
    test(
      'server mati (SocketException) menjadi GalatKomunikasi bukan GalatServer',
      () async {
        final client = MockClient((request) async {
          throw const SocketException('Connection refused');
        });

        final klien = KlienLogin(
          alamatServer: 'http://127.0.0.1:8080',
          httpClient: client,
        );

        await expectLater(
          klien.login(
            namaPengguna: 'sutrisno.nakhoda',
            kataSandi: 'sandi-rahasia-uji',
          ),
          throwsA(
            allOf(
              isA<GalatKomunikasi>(),
              isNot(isA<GalatServer>()),
              predicate<GalatKomunikasi>(
                (g) =>
                    g.jenis == JenisGalatKomunikasi.tidakTerjangkau &&
                    g.status == null,
              ),
            ),
          ),
        );
      },
    );

    test('ClientException menjadi GalatKomunikasi tidakTerjangkau', () async {
      final client = MockClient((request) async {
        throw http.ClientException('Gagal terhubung');
      });

      final klien = KlienLogin(
        alamatServer: 'https://api.nelayanku.example',
        httpClient: client,
      );

      await expectLater(
        klien.login(
          namaPengguna: 'sutrisno.nakhoda',
          kataSandi: 'sandi-rahasia-uji',
        ),
        throwsA(
          isA<GalatKomunikasi>().having(
            (g) => g.jenis,
            'jenis',
            JenisGalatKomunikasi.tidakTerjangkau,
          ),
        ),
      );
    });

    test('batas waktu habis menjadi GalatKomunikasi batasWaktuHabis', () async {
      final completer = Completer<http.Response>();
      final client = MockClient((request) => completer.future);

      final klien = KlienLogin(
        alamatServer: 'https://api.nelayanku.example',
        httpClient: client,
        batasWaktu: const Duration(milliseconds: 20),
      );

      await expectLater(
        klien.login(
          namaPengguna: 'sutrisno.nakhoda',
          kataSandi: 'sandi-rahasia-uji',
        ),
        throwsA(
          allOf(
            isA<GalatKomunikasi>(),
            isNot(isA<GalatServer>()),
            predicate<GalatKomunikasi>(
              (g) => g.jenis == JenisGalatKomunikasi.batasWaktuHabis,
            ),
          ),
        ),
      );
    });

    test(
      'jawaban bukan JSON sah menjadi GalatKomunikasi jawabanTidakSah',
      () async {
        final client = MockClient((request) async {
          return http.Response(
            '<html><body>502 Bad Gateway</body></html>',
            502,
            headers: const {'content-type': 'text/html'},
          );
        });

        final klien = KlienLogin(
          alamatServer: 'https://api.nelayanku.example',
          httpClient: client,
        );

        await expectLater(
          klien.login(
            namaPengguna: 'sutrisno.nakhoda',
            kataSandi: 'sandi-rahasia-uji',
          ),
          throwsA(
            allOf(
              isA<GalatKomunikasi>(),
              isNot(isA<GalatServer>()),
              predicate<GalatKomunikasi>(
                (g) =>
                    g.jenis == JenisGalatKomunikasi.jawabanTidakSah &&
                    g.status == 502,
              ),
            ),
          ),
        );
      },
    );

    test('jawaban 200 tanpa token pada login Android ditolak sebagai jawabanTidakSah', () async {
      final client = MockClient((request) async {
        return _responJson(200, {
          'peran': 'NELAYAN',
          'id_kapal': '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001',
          'kedaluwarsa': '2026-12-22T02:30:00Z',
        });
      });

      final klien = KlienLogin(
        alamatServer: 'https://api.nelayanku.example',
        httpClient: client,
      );

      await expectLater(
        klien.login(
          namaPengguna: 'sutrisno.nakhoda',
          kataSandi: 'sandi-rahasia-uji',
        ),
        throwsA(
          isA<GalatKomunikasi>()
              .having(
                (g) => g.jenis,
                'jenis',
                JenisGalatKomunikasi.jawabanTidakSah,
              )
              .having((g) => g.status, 'status', 200),
        ),
      );
    });

    test(
      'jawaban 200 dengan struktur JSON salah tidak membuat crash',
      () async {
        final client = MockClient((request) async {
          return _responJson(200, ['bukan-objek']);
        });

        final klien = KlienLogin(
          alamatServer: 'https://api.nelayanku.example',
          httpClient: client,
        );

        await expectLater(
          klien.login(
            namaPengguna: 'sutrisno.nakhoda',
            kataSandi: 'sandi-rahasia-uji',
          ),
          throwsA(
            isA<GalatKomunikasi>().having(
              (g) => g.jenis,
              'jenis',
              JenisGalatKomunikasi.jawabanTidakSah,
            ),
          ),
        );
      },
    );
  });

  group('Keamanan toString dan pesan galat (SEC-3, SEC-6)', () {
    test('toString JawabanLogin tidak memuat token', () {
      const tokenRahasia = 'token-uji-rahasia-98765';
      final jawaban = JawabanLogin(
        token: tokenRahasia,
        peran: Peran.nelayan,
        idKapal: '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001',
        kedaluwarsa: DateTime.utc(2026, 12, 22, 2, 30),
      );

      expect(jawaban.toString(), isNot(contains(tokenRahasia)));
    });

    test('toString PermintaanLogin tidak memuat kata sandi', () {
      const sandiRahasia = 'sandi-uji-rahasia-98765';
      const permintaan = PermintaanLogin(
        namaPengguna: 'sutrisno.nakhoda',
        kataSandi: sandiRahasia,
      );

      expect(permintaan.toString(), isNot(contains(sandiRahasia)));
    });

    test('galat dan toString galat tidak memuat kata sandi', () async {
      const sandiRahasia = 'sandi-uji-rahasia-98765';

      final clientGalatServer = MockClient((request) async {
        return _responJson(401, {
          'kode': 'KREDENSIAL_SALAH',
          'pesan': 'Nama pengguna atau kata sandi salah',
          'kolom': <String, String>{},
          'id_permintaan': 'req-aman-1',
        });
      });

      final klien1 = KlienLogin(
        alamatServer: 'https://api.nelayanku.example',
        httpClient: clientGalatServer,
      );

      try {
        await klien1.login(
          namaPengguna: 'sutrisno.nakhoda',
          kataSandi: sandiRahasia,
        );
        fail('Seharusnya melempar GalatServer');
      } on GalatServer catch (galat) {
        expect(galat.pesan, isNot(contains(sandiRahasia)));
        expect(galat.toString(), isNot(contains(sandiRahasia)));
      }

      final clientGalatKomunikasi = MockClient((request) async {
        throw http.ClientException('Gagal dengan detail $sandiRahasia');
      });

      final klien2 = KlienLogin(
        alamatServer: 'https://api.nelayanku.example',
        httpClient: clientGalatKomunikasi,
      );

      try {
        await klien2.login(
          namaPengguna: 'sutrisno.nakhoda',
          kataSandi: sandiRahasia,
        );
        fail('Seharusnya melempar GalatKomunikasi');
      } on GalatKomunikasi catch (galat) {
        expect(galat.pesan, isNot(contains(sandiRahasia)));
        expect(galat.toString(), isNot(contains(sandiRahasia)));
      }
    });
  });
}
