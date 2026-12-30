import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:api_client/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

KlienLogin _klienTiruan(
  Future<http.Response> Function(http.Request) handler, {
  String alamat = 'https://api.nelayanku.example',
  PlatformLogin platform = PlatformLogin.android,
  Duration batasWaktu = const Duration(seconds: 5),
}) => KlienLogin(
  alamatServer: alamat,
  platform: platform,
  httpClient: MockClient(handler),
  batasWaktu: batasWaktu,
);

void main() {
  test('200 Nelayan mengirim permintaan sesuai kontrak', () async {
    late http.Request terkirim;
    final klien = _klienTiruan(alamat: 'https://api.nelayanku.example/', (
      req,
    ) async {
      terkirim = req;
      return http.Response(
        jsonEncode({
          'token': 'contoh-token-nelayan',
          'peran': 'NELAYAN',
          'id_kapal': '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001',
          'kedaluwarsa': '2026-12-22T02:30:00Z',
        }),
        200,
      );
    });

    final hasil = await klien.login(
      namaPengguna: 'sutrisno.nakhoda',
      kataSandi: 'sandi-contoh-123',
    );

    expect(terkirim.method, 'POST');
    expect(
      terkirim.url.toString(),
      'https://api.nelayanku.example/api/v1/auth/login',
    );
    expect(terkirim.headers['content-type'], startsWith('application/json'));
    expect(jsonDecode(terkirim.body), {
      'nama_pengguna': 'sutrisno.nakhoda',
      'kata_sandi': 'sandi-contoh-123',
      'platform': 'ANDROID',
    });
    expect(hasil.token, 'contoh-token-nelayan');
    expect(hasil.peran, Peran.nelayan);
    expect(hasil.idKapal, '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001');
    expect(hasil.kedaluwarsa, DateTime.utc(2026, 12, 22, 2, 30));
  });

  test('200 Pengelola berhasil dengan idKapal null', () async {
    final klien = _klienTiruan(
      (_) async => http.Response(
        jsonEncode({
          'token': 'contoh-token-pengelola',
          'peran': 'PENGELOLA',
          'id_kapal': null,
          'kedaluwarsa': '2026-12-22T04:00:00Z',
        }),
        200,
      ),
    );

    final hasil = await klien.login(namaPengguna: 'budi', kataSandi: 'sandi');
    expect(hasil.peran, Peran.pengelola);
    expect(hasil.idKapal, isNull);
  });

  const kosong = <String, String>{};
  final kasusGalat = [
    (400, 'KOLOM_KOSONG', 'Kolom wajib diisi.', {'kata_sandi': 'Wajib diisi.'}),
    (401, 'KREDENSIAL_SALAH', 'Nama pengguna atau kata sandi salah', kosong),
    (403, 'PLATFORM_TIDAK_SESUAI', 'Gunakan aplikasi yang sesuai.', kosong),
    (423, 'AKUN_TERKUNCI', 'Akun terkunci sementara.', kosong),
    (429, 'TERLALU_BANYAK_PERMINTAAN', 'Terlalu banyak percobaan.', kosong),
    (500, 'GALAT_SERVER', 'Terjadi gangguan. Coba lagi nanti.', kosong),
  ];

  for (final (status, kode, pesan, kolom) in kasusGalat) {
    test('status $status menjadi GalatServer apa adanya', () async {
      final klien = _klienTiruan(
        (_) async => http.Response(
          jsonEncode({'kode': kode, 'pesan': pesan, 'kolom': kolom}),
          status,
        ),
      );
      try {
        await klien.login(namaPengguna: 'sutrisno', kataSandi: 'salah');
        fail('Harusnya melempar GalatServer');
      } on GalatServer catch (g) {
        expect(g.status, status);
        expect(g.kode, kode);
        expect(g.pesan, pesan);
        expect(g.kolom, kolom);
      }
    });
  }

  final kasusKomunikasi = [
    (
      'server mati tidak terjangkau',
      _klienTiruan((_) => throw const SocketException('Mati')),
      JenisGalatKomunikasi.tidakTerjangkau,
      null,
    ),
    (
      'batas waktu habis',
      _klienTiruan(
        (_) => Completer<http.Response>().future,
        batasWaktu: const Duration(milliseconds: 20),
      ),
      JenisGalatKomunikasi.batasWaktuHabis,
      null,
    ),
    (
      'jawaban bukan JSON',
      _klienTiruan((_) async => http.Response('<html>502</html>', 502)),
      JenisGalatKomunikasi.jawabanTidakSah,
      502,
    ),
    (
      '200 tanpa token',
      _klienTiruan(
        (_) async => http.Response(
          jsonEncode({
            'peran': 'NELAYAN',
            'id_kapal': '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001',
            'kedaluwarsa': '2026-12-22T02:30:00Z',
          }),
          200,
        ),
      ),
      JenisGalatKomunikasi.jawabanTidakSah,
      200,
    ),
    (
      '200 token kosong di Android',
      _klienTiruan(
        (_) async => http.Response(
          jsonEncode({
            'token': '   ',
            'peran': 'NELAYAN',
            'id_kapal': '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001',
            'kedaluwarsa': '2026-12-22T02:30:00Z',
          }),
          200,
        ),
      ),
      JenisGalatKomunikasi.jawabanTidakSah,
      200,
    ),
  ];

  for (final (nama, klien, jenis, status) in kasusKomunikasi) {
    test('$nama menjadi GalatKomunikasi', () async {
      try {
        await klien.login(namaPengguna: 'sutrisno', kataSandi: 'sandi');
        fail('Harusnya melempar GalatKomunikasi');
      } on GalatKomunikasi catch (g) {
        expect(g.jenis, jenis);
        expect(g.status, status);
      }
    });
  }

  test(
    'toString jawaban dan galat tidak memuat token atau kata sandi',
    () async {
      const token = 'token-rahasia-uji-98765';
      const sandi = 'sandi-rahasia-uji-98765';

      final jawaban = JawabanLogin(
        token: token,
        peran: Peran.nelayan,
        idKapal: null,
        kedaluwarsa: DateTime.utc(2026, 12, 22),
      );
      final galat = GalatServer(
        status: 401,
        kode: 'KREDENSIAL_SALAH',
        pesan: 'Salah',
      );
      expect(jawaban.toString(), isNot(contains(token)));
      expect(galat.toString(), isNot(contains(sandi)));

      final klien = _klienTiruan(
        (_) => throw http.ClientException('Gagal $sandi'),
      );
      try {
        await klien.login(namaPengguna: 'sutrisno', kataSandi: sandi);
        fail('Harusnya melempar GalatKomunikasi');
      } on GalatKomunikasi catch (g) {
        expect(g.pesan, isNot(contains(sandi)));
        expect(g.toString(), isNot(contains(sandi)));
      }
    },
  );

  test(
    'login Web mengirim WEB, terima tanpa token, abaikan token server',
    () async {
      late http.Request terkirim;
      for (final isi in [
        {
          'peran': 'ADMIN',
          'id_kapal': null,
          'kedaluwarsa': '2026-12-22T02:30:00Z',
        },
        {
          'token': 'token-tidak-boleh-disimpan-web',
          'peran': 'ADMIN',
          'id_kapal': null,
          'kedaluwarsa': '2026-12-22T02:30:00Z',
        },
      ]) {
        final klien = _klienTiruan(platform: PlatformLogin.web, (req) async {
          terkirim = req;
          return http.Response(jsonEncode(isi), 200);
        });
        final hasil = await klien.login(
          namaPengguna: 'admin',
          kataSandi: 'sandi',
        );
        expect(jsonDecode(terkirim.body)['platform'], 'WEB');
        expect(hasil.token, isNull);
        expect(hasil.peran, Peran.admin);
        expect(hasil.idKapal, isNull);
      }
    },
  );

  test('logout Android mengirim Bearer tanpa header anti-CSRF', () async {
    late http.Request terkirim;
    final klien = _klienTiruan((req) async {
      terkirim = req;
      return http.Response('', 204);
    });

    await klien.logout(token: 'token-android-123');
    expect(terkirim.method, 'POST');
    expect(
      terkirim.url.toString(),
      'https://api.nelayanku.example/api/v1/auth/logout',
    );
    expect(terkirim.headers['Authorization'], 'Bearer token-android-123');
    expect(
      terkirim.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains('x-nelayanku-web')),
    );
  });

  test('logout Web mengirim X-NelayanKU-Web tanpa Authorization', () async {
    late http.Request terkirim;
    final klien = _klienTiruan(platform: PlatformLogin.web, (req) async {
      terkirim = req;
      return http.Response('', 204);
    });

    await klien.logout(token: 'token-diabaikan');
    expect(terkirim.method, 'POST');
    expect(
      terkirim.url.toString(),
      'https://api.nelayanku.example/api/v1/auth/logout',
    );
    expect(terkirim.headers['X-NelayanKU-Web'], '1');
    expect(
      terkirim.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains('authorization')),
    );
  });

  test(
    'logout Android tanpa token ditolak tanpa permintaan jaringan',
    () async {
      var dipanggil = 0;
      final klien = _klienTiruan((_) async {
        dipanggil++;
        return http.Response('', 204);
      });

      for (final token in [null, '', '   ']) {
        await expectLater(
          () => klien.logout(token: token),
          throwsA(isA<GalatPermintaan>()),
        );
      }
      expect(dipanggil, 0);
    },
  );

  test('logout 401 menjadi GalatServer tanpa membocorkan rahasia', () async {
    const token = 'token-rahasia-logout-123';
    final isiMentah = jsonEncode({
      'kode': 'SESI_HABIS',
      'pesan': 'Sesi berakhir. Silakan login lagi.',
      'kolom': <String, String>{},
      'id_permintaan': 'req-rahasia-99',
    });
    final klien = _klienTiruan((_) async => http.Response(isiMentah, 401));

    try {
      await klien.logout(token: token);
      fail('Harusnya melempar GalatServer');
    } on GalatServer catch (g) {
      expect(g.status, 401);
      expect(g.kode, 'SESI_HABIS');
      expect(g.pesan, 'Sesi berakhir. Silakan login lagi.');
      expect(g.pesan, isNot(contains(token)));
      expect(g.pesan, isNot(contains('req-rahasia-99')));
      expect(g.toString(), isNot(contains(token)));
      expect(g.toString(), isNot(contains(isiMentah)));
    }
  });

  test(
    'logout status 2xx selain 204 ditolak tanpa membocorkan isi mentah',
    () async {
      const isiMentah = 'isi-mentah-rahasia-555';
      final klien = _klienTiruan(
        platform: PlatformLogin.web,
        (_) async => http.Response(isiMentah, 200),
      );
      await expectLater(
        () => klien.logout(),
        throwsA(
          isA<GalatKomunikasi>()
              .having(
                (g) => g.jenis,
                'jenis',
                JenisGalatKomunikasi.jawabanTidakSah,
              )
              .having((g) => g.status, 'status', 200)
              .having((g) => g.pesan, 'pesan', isNot(contains(isiMentah))),
        ),
      );
    },
  );
}
