import 'dart:async';
import 'dart:convert';

import 'package:api_client/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

const _token = 'token-rahasia-123';
const _contohNotif = <String, dynamic>{
  'id_kasus': '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c5001',
  'id_kapal': '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001',
  'nama_kapal': 'KM Sinar Laut Jaya',
  'ambang_hari': 30,
  'teks':
      'Waktu kepulangan KM Sinar Laut Jaya lebih lambat 1 bulan dari estimasi.',
  'dikirim_pada': '2026-12-15T05:30:00Z',
};

late http.Request _terkirim;

KlienNotifikasi _klien(
  int status,
  Object isi, [
  PlatformLogin platform = PlatformLogin.android,
]) => KlienNotifikasi(
  alamatServer: 'https://api.nelayanku.example',
  platform: platform,
  httpClient: MockClient((req) async {
    _terkirim = req;
    return http.Response(jsonEncode(isi), status);
  }),
);

void main() {
  test('daftar membaca semua kolom notifikasi dan ambang sah', () async {
    final data = [
      for (final ambang in [14, 30, 60, 90])
        {..._contohNotif, 'ambang_hari': ambang},
    ];
    final hasil = await _klien(200, {'data': data}).daftar(token: _token);

    expect(_terkirim.method, 'GET');
    expect(_terkirim.url.path, '/api/v1/notifikasi');
    expect(_terkirim.headers['Authorization'], 'Bearer $_token');
    expect(
      _terkirim.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains('x-nelayanku-web')),
    );

    expect(hasil.map((n) => n.ambangHari), [14, 30, 60, 90]);
    final n = hasil[1];
    expect(n.idKasus, '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c5001');
    expect(n.idKapal, '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c1001');
    expect(n.namaKapal, 'KM Sinar Laut Jaya');
    expect(
      n.teks,
      'Waktu kepulangan KM Sinar Laut Jaya lebih lambat 1 bulan dari estimasi.',
    );
    expect(n.dikirimPada, DateTime.utc(2026, 12, 15, 5, 30));
    expect(n.dikirimPada.isUtc, isTrue);
    expect(n.kunci, '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c5001:30');
  });

  test('daftar kosong', () async {
    expect(await _klien(200, {'data': []}).daftar(token: _token), isEmpty);
  });

  test('status 401, 403, dan 500 jadi GalatServer tanpa bocor token', () async {
    for (final status in [401, 403, 500]) {
      final klien = _klien(status, {
        'kode': 'GALAT',
        'pesan': 'Terjadi galat.',
        'kolom': <String, String>{},
      });
      await expectLater(
        klien.daftar(token: _token),
        throwsA(
          isA<GalatServer>()
              .having((g) => g.status, 'status', status)
              .having((g) => '${g.pesan} $g', 'pesan', isNot(contains(_token))),
        ),
      );
    }
  });

  test('dikirim_pada ber-offset dikonversi ke UTC', () async {
    final hasil = await _klien(200, {
      'data': [
        {..._contohNotif, 'dikirim_pada': '2026-12-15T12:30:00+07:00'},
      ],
    }).daftar(token: _token);
    expect(hasil.single.dikirimPada, DateTime.utc(2026, 12, 15, 5, 30));
    expect(hasil.single.dikirimPada.isUtc, isTrue);
  });

  test('jawaban tidak sah jadi GalatKomunikasi tanpa bocor data', () async {
    for (final isi in [
      {'bukan_data': []},
      {
        'data': [
          {..._contohNotif}..remove('teks'),
        ],
      },
      {
        'data': [
          {..._contohNotif, 'nama_kapal': '  '},
        ],
      },
      {
        'data': [
          {..._contohNotif, 'ambang_hari': 7},
        ],
      },
      {
        'data': [
          {..._contohNotif, 'ambang_hari': 30.0},
        ],
      },
      {
        'data': [
          {..._contohNotif, 'ambang_hari': '30'},
        ],
      },
      {
        'data': [
          {..._contohNotif, 'dikirim_pada': 'bukan-tanggal'},
        ],
      },
    ]) {
      await expectLater(
        _klien(200, isi).daftar(token: _token),
        throwsA(
          isA<GalatKomunikasi>()
              .having(
                (g) => g.jenis,
                'jenis',
                JenisGalatKomunikasi.jawabanTidakSah,
              )
              .having(
                (g) => '${g.pesan} $g',
                'pesan',
                allOf(
                  isNot(contains(_token)),
                  isNot(contains('7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c5001')),
                ),
              ),
        ),
      );
    }
  });

  test('token null atau kosong di Android ditolak sebelum kirim', () async {
    var dipanggil = 0;
    final klien = KlienNotifikasi(
      alamatServer: 'https://api.nelayanku.example',
      platform: PlatformLogin.android,
      httpClient: MockClient((_) async {
        dipanggil++;
        return http.Response(jsonEncode({'data': []}), 200);
      }),
    );
    for (final token in [null, '', '   ']) {
      await expectLater(
        klien.daftar(token: token),
        throwsA(isA<GalatPermintaan>()),
      );
    }
    expect(dipanggil, 0);
  });

  test('gagal jaringan dan batas waktu jadi GalatKomunikasi', () async {
    final putus = KlienNotifikasi(
      alamatServer: 'https://api.nelayanku.example',
      platform: PlatformLogin.android,
      httpClient: MockClient((_) async => throw Exception('rahasia $_token')),
    );
    await expectLater(
      putus.daftar(token: _token),
      throwsA(
        isA<GalatKomunikasi>()
            .having(
              (g) => g.jenis,
              'jenis',
              JenisGalatKomunikasi.tidakTerjangkau,
            )
            .having((g) => '${g.pesan} $g', 'pesan', isNot(contains(_token))),
      ),
    );

    final lambat = KlienNotifikasi(
      alamatServer: 'https://api.nelayanku.example',
      platform: PlatformLogin.android,
      httpClient: MockClient((_) async => throw TimeoutException('lama')),
    );
    await expectLater(
      lambat.daftar(token: _token),
      throwsA(
        isA<GalatKomunikasi>().having(
          (g) => g.jenis,
          'jenis',
          JenisGalatKomunikasi.batasWaktuHabis,
        ),
      ),
    );
  });

  test('header Web tanpa Authorization', () async {
    await _klien(200, {'data': []}, PlatformLogin.web).daftar(token: _token);
    expect(
      _terkirim.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains('authorization')),
    );
  });
}
