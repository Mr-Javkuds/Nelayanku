import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:api_client/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

const _token = 'token-rahasia-akun';
const _lama = 'sandi-lama-rahasia';
const _baru = 'sandi-baru-rahasia';
const _akun = {
  'id_pengguna': 'u-1',
  'nama_pengguna': 'sutrisno.nakhoda',
  'nama_lengkap': 'Sutrisno Baru',
  'peran': 'NELAYAN',
  'kapal': {'id_kapal': 'kpl-1', 'nama_kapal': 'KM Sinar'},
};
late http.Request _req;

KlienLogin _klien(
  Future<http.Response> Function(http.Request) fn, {
  PlatformLogin platform = PlatformLogin.android,
  Duration batas = const Duration(seconds: 5),
}) => KlienLogin(
  alamatServer: 'https://api.nelayanku.example',
  platform: platform,
  batasWaktu: batas,
  httpClient: MockClient((r) => fn(_req = r)),
);
http.Response _res(Object isi, int status) =>
    http.Response(jsonEncode(isi), status);
Matcher _server(String kode, String kolom, String pesan) => throwsA(
  isA<GalatServer>()
      .having((g) => [g.status, g.kode, g.kolom], 'galat', [
        422,
        kode,
        {kolom: pesan},
      ])
      .having(
        (g) => '${g.pesan} $g',
        'aman',
        allOf(
          isNot(contains(_token)),
          isNot(contains(_lama)),
          isNot(contains(_baru)),
        ),
      ),
);
Matcher _kom(JenisGalatKomunikasi jenis) => throwsA(
  isA<GalatKomunikasi>()
      .having((g) => g.jenis, 'jenis', jenis)
      .having((g) => g.pesan, 'aman', isNot(contains(_baru))),
);

void main() {
  test('ubahAkunSaya sukses Android dan Web', () async {
    final h = await _klien((_) async => _res(_akun, 200))
        .ubahAkunSaya(namaLengkap: 'Sutrisno Baru', token: _token);
    expect(
      [
        _req.method,
        _req.url.path,
        _req.headers['Authorization'],
        h.namaLengkap,
      ],
      ['PATCH', '/api/v1/auth/saya', 'Bearer $_token', 'Sutrisno Baru'],
    );
    expect(jsonDecode(_req.body), {'nama_lengkap': 'Sutrisno Baru'});
    await _klien(
      (_) async => _res(_akun, 200),
      platform: PlatformLogin.web,
    ).ubahAkunSaya(namaLengkap: 'Sutrisno Baru', token: _token);
    expect(_req.headers['X-NelayanKU-Web'], '1');
    expect(
      _req.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains('authorization')),
    );
  });

  test('ubahAkunSaya menolak 422, jawaban rusak, dan token kosong', () async {
    await expectLater(
      _klien(
        (_) async => _res({
          'kode': 'ISIAN_TIDAK_SAH',
          'pesan': 'Periksa kembali isian Anda.',
          'kolom': {'nama_lengkap': 'Nama lengkap wajib diisi.'},
        }, 422),
      ).ubahAkunSaya(namaLengkap: '', token: _token),
      _server('ISIAN_TIDAK_SAH', 'nama_lengkap', 'Nama lengkap wajib diisi.'),
    );
    await expectLater(
      _klien((_) async => _res({..._akun}..remove('nama_lengkap'), 200))
          .ubahAkunSaya(namaLengkap: 'Baru', token: _token),
      _kom(JenisGalatKomunikasi.jawabanTidakSah),
    );
    var n = 0;
    await expectLater(
      _klien((_) async => _res(_akun, ++n))
          .ubahAkunSaya(namaLengkap: 'Baru', token: ' '),
      throwsA(isA<GalatPermintaan>()),
    );
    expect(n, 0);
  });

  test('gantiSandi sukses 204 Android dan Web', () async {
    await _klien((_) async => http.Response('', 204))
        .gantiSandi(sandiLama: _lama, sandiBaru: _baru, token: _token);
    expect(
      [_req.method, _req.url.path, _req.headers['Authorization']],
      ['POST', '/api/v1/auth/sandi', 'Bearer $_token'],
    );
    expect(jsonDecode(_req.body), {'sandi_lama': _lama, 'sandi_baru': _baru});
    await _klien(
      (_) async => http.Response('', 204),
      platform: PlatformLogin.web,
    ).gantiSandi(sandiLama: _lama, sandiBaru: _baru, token: _token);
    expect(_req.headers['X-NelayanKU-Web'], '1');
    expect(
      _req.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains('authorization')),
    );
  });

  test('gantiSandi menolak sandi salah, pendek, dan status 200', () async {
    await expectLater(
      _klien(
        (_) async => _res({
          'kode': 'SANDI_LAMA_SALAH',
          'pesan': 'Kata sandi lama salah.',
          'kolom': {'sandi_lama': 'Kata sandi lama salah.'},
        }, 422),
      ).gantiSandi(sandiLama: _lama, sandiBaru: _baru, token: _token),
      _server('SANDI_LAMA_SALAH', 'sandi_lama', 'Kata sandi lama salah.'),
    );
    await expectLater(
      _klien(
        (_) async => _res({
          'kode': 'ISIAN_TIDAK_SAH',
          'pesan': 'Periksa kembali isian Anda.',
          'kolom': {'sandi_baru': 'Kata sandi minimal 8 karakter.'},
        }, 422),
      ).gantiSandi(sandiLama: _lama, sandiBaru: '1234', token: _token),
      _server(
        'ISIAN_TIDAK_SAH',
        'sandi_baru',
        'Kata sandi minimal 8 karakter.',
      ),
    );
    await expectLater(
      _klien((_) async => http.Response('', 200))
          .gantiSandi(sandiLama: _lama, sandiBaru: _baru, token: _token),
      _kom(JenisGalatKomunikasi.jawabanTidakSah),
    );
  });

  test(
    'tak ada sinyal dan batas waktu habis menjadi GalatKomunikasi',
    () async {
      await expectLater(
        _klien((_) => throw const SocketException('Mati'))
            .gantiSandi(sandiLama: _lama, sandiBaru: _baru, token: _token),
        _kom(JenisGalatKomunikasi.tidakTerjangkau),
      );
      await expectLater(
        _klien(
          (_) => Completer<http.Response>().future,
          batas: const Duration(milliseconds: 20),
        ).ubahAkunSaya(namaLengkap: 'Baru', token: _token),
        _kom(JenisGalatKomunikasi.batasWaktuHabis),
      );
    },
  );
}
