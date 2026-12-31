import 'dart:convert';

import 'package:api_client/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nelayanku_web/data/galat.dart';
import 'package:nelayanku_web/data/layanan_sesi_server.dart';
import 'package:nelayanku_web/fitur/beranda/halaman_beranda.dart';

import 'bantuan.dart';

const _login = 'POST /api/v1/auth/login';
const _saya = 'GET /api/v1/auth/saya';
const _logout = 'POST /api/v1/auth/logout';

http.Response _json(int status, Map<String, Object?> isi) =>
    http.Response.bytes(utf8.encode(jsonEncode(isi)), status);

http.Response _galat(
  int status,
  String kode,
  String pesan, {
  Map<String, String> kolom = const {},
}) => _json(status, {
  'kode': kode,
  'pesan': pesan,
  'kolom': kolom,
  'id_permintaan': 'req-01',
});

final _loginBerhasil = _json(200, {
  'peran': 'ADMIN',
  'id_kapal': null,
  'kedaluwarsa': '2026-12-31T02:30:00Z',
});

http.Response _akunSaya({String peran = 'ADMIN'}) => _json(200, {
  'id_pengguna': '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c0001',
  'nama_pengguna': 'rina.admin',
  'nama_lengkap': 'Rina Admin',
  'peran': peran,
  'kapal': null,
});

final _sesiHabis = _galat(
  401,
  'SESI_HABIS',
  'Sesi berakhir. Silakan login lagi.',
);

void main() {
  /// Jawaban server palsu per permintaan.
  late Map<String, http.Response> jawaban;
  late List<http.Request> terkirim;
  late LayananSesiServer layanan;

  setUp(() {
    jawaban = {
      _login: _loginBerhasil,
      _saya: _akunSaya(),
      _logout: http.Response('', 204),
    };
    terkirim = [];
    layanan = LayananSesiServer(
      klien: KlienLogin(
        alamatServer: '',
        platform: PlatformLogin.web,
        httpClient: MockClient((permintaan) async {
          terkirim.add(permintaan);
          final isi = jawaban['${permintaan.method} ${permintaan.url.path}'];
          if (isi == null) throw http.ClientException('server mati');
          return isi;
        }),
      ),
    );
  });

  Future<String> masuk() =>
      layanan.masuk(namaPengguna: 'rina.admin', kataSandi: 'sandi contoh');

  Matcher galat(String kode, String pesan) => throwsA(
    isA<GalatLayanan>()
        .having((g) => g.kode, 'kode', kode)
        .having((g) => g.pesan, 'pesan', pesan),
  );

  group('masuk', () {
    test('mengirim platform WEB lalu mengembalikan nama Admin', () async {
      expect(await masuk(), 'Rina Admin');

      expect(terkirim, hasLength(2));
      expect(jsonDecode(terkirim.first.body), {
        'nama_pengguna': 'rina.admin',
        'kata_sandi': 'sandi contoh',
        'platform': 'WEB',
      });
      // Sesi web memakai cookie, bukan token (SEC-7).
      for (final permintaan in terkirim) {
        expect(permintaan.headers, isNot(contains('Authorization')));
      }
    });

    for (final (status, kode, pesan) in [
      (401, 'KREDENSIAL_SALAH', 'Nama pengguna atau kata sandi salah'),
      (
        403,
        'PLATFORM_TIDAK_SESUAI',
        'Gunakan aplikasi yang sesuai untuk peran Anda.',
      ),
      (
        423,
        'AKUN_TERKUNCI',
        'Akun terkunci sementara. Coba lagi dalam 15 menit.',
      ),
    ]) {
      test('$kode diteruskan apa adanya', () async {
        jawaban[_login] = _galat(status, kode, pesan);

        await expectLater(masuk(), galat(kode, pesan));
        expect(terkirim, hasLength(1));
      });
    }

    test('pesan per kolom ikut diteruskan', () async {
      jawaban[_login] = _galat(
        400,
        'KOLOM_KOSONG',
        'Nama pengguna dan kata sandi wajib diisi.',
        kolom: {'kata_sandi': 'Kata sandi wajib diisi.'},
      );

      await expectLater(
        masuk(),
        throwsA(
          isA<GalatLayanan>().having((g) => g.kolom, 'kolom', {
            'kata_sandi': 'Kata sandi wajib diisi.',
          }),
        ),
      );
    });

    test('server mati memberi pesan koneksi', () async {
      jawaban.clear();

      await expectLater(
        masuk(),
        galat(
          'GALAT_KOMUNIKASI',
          'Server tidak dapat dijangkau. Periksa koneksi jaringan.',
        ),
      );
    });

    test('gagal setelah login berhasil: sesinya ditutup lagi', () async {
      const pesan = 'Terjadi gangguan. Coba lagi nanti.';
      jawaban[_saya] = _galat(500, 'GALAT_SERVER', pesan);
      // Logout ikut gagal, tetapi yang diteruskan tetap galat pertama.
      jawaban.remove(_logout);

      await expectLater(masuk(), galat('GALAT_SERVER', pesan));
      expect(terkirim.last.url.path, '/api/v1/auth/logout');
    });

    test('akun selain Admin ditolak', () async {
      jawaban[_saya] = _akunSaya(peran: 'PENGELOLA');

      await expectLater(
        masuk(),
        galat(
          'PLATFORM_TIDAK_SESUAI',
          'Gunakan aplikasi yang sesuai untuk peran Anda.',
        ),
      );
      expect(terkirim.last.url.path, '/api/v1/auth/logout');
    });
  });

  group('pulihkan', () {
    test('sesi masih berlaku mengembalikan nama Admin', () async {
      expect(await layanan.pulihkan(), 'Rina Admin');
    });

    test('sesi habis berarti perlu login', () async {
      jawaban[_saya] = _sesiHabis;

      expect(await layanan.pulihkan(), isNull);
    });

    test('akun selain Admin berarti perlu login', () async {
      jawaban[_saya] = _akunSaya(peran: 'PENGELOLA');

      expect(await layanan.pulihkan(), isNull);
    });
  });

  group('keluar', () {
    test('membawa header anti-CSRF', () async {
      await layanan.keluar();

      expect(terkirim.single.headers, containsPair('X-NelayanKU-Web', '1'));
    });

    test('sesi yang sudah habis dianggap keluar', () async {
      jawaban[_logout] = _sesiHabis;

      await expectLater(layanan.keluar(), completes);
    });

    test('gangguan server tidak dianggap keluar', () async {
      const pesan = 'Terjadi gangguan. Coba lagi nanti.';
      jawaban[_logout] = _galat(500, 'GALAT_SERVER', pesan);

      await expectLater(layanan.keluar(), galat('GALAT_SERVER', pesan));
    });
  });

  testWidgets('nama Admin dari server tampil di bar atas', (tester) async {
    await bukaWeb(tester, layanan);

    expect(find.byType(HalamanBeranda), findsOneWidget);
    expect(find.text('Rina Admin'), findsOneWidget);
    expect(find.text('R'), findsOneWidget);
  });
}
