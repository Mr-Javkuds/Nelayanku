import 'dart:async';
import 'dart:convert';

import 'package:api_client/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

const _token = 'token-rahasia-123';
const _isiRahasia = 'Laut Banda';
const _operasi = <Map<String, dynamic>>[
  {
    'id_operasi': 'op-1',
    'entitas': 'tangkapan',
    'operasi': 'buat',
    'id_lokal': 'lokal-1',
    'waktu_perubahan': '2026-12-17T03:00:00Z',
    'data': {'lokasi_perairan': _isiRahasia, 'berat_x100': 40000},
  },
];
final _duaOperasi = [
  ..._operasi,
  {..._operasi.first, 'id_operasi': 'op-2', 'id_lokal': 'lokal-2'},
];
const _diterima = <String, dynamic>{
  'id_operasi': 'op-1',
  'hasil': 'diterima',
  'kode': null,
  'pesan': null,
  'data_server': {
    'entitas': 'tangkapan',
    'data': {'id_lokal': 'lokal-1', 'berat_x100': 40000},
  },
};
const _ditolak = <String, dynamic>{
  'id_operasi': 'op-2',
  'hasil': 'ditolak',
  'kode': 'STOK_TIDAK_CUKUP',
  'pesan': 'Stok Tongkol tersedia 1.200 kg; jumlah dijual 1.500 kg.',
  'data_server': null,
};

late http.Request _terkirim;

KlienSinkron _klien(Future<http.Response> Function() jawab) => KlienSinkron(
  alamatServer: 'https://api.nelayanku.example',
  platform: PlatformLogin.android,
  batasWaktu: const Duration(milliseconds: 50),
  httpClient: MockClient((req) {
    _terkirim = req;
    return jawab();
  }),
);

KlienSinkron _menjawab(int status, Object isi) =>
    _klien(() async => http.Response(jsonEncode(isi), status));

KlienSinkron _halamanWifi() =>
    _klien(() async => http.Response('<html>Login WiFi</html>', 200));

KlienSinkron _putus() =>
    _klien(() async => throw http.ClientException('putus $_token'));

KlienSinkron _diam() => _klien(() => Completer<http.Response>().future);

/// Token dan isi data tidak boleh ikut di pesan maupun toString.
final _tanpaRahasia = allOf(
  isNot(contains(_token)),
  isNot(contains(_isiRahasia)),
);

Matcher _galatKomunikasi(JenisGalatKomunikasi jenis) => throwsA(
  isA<GalatKomunikasi>()
      .having((g) => g.jenis, 'jenis', jenis)
      .having((g) => '${g.pesan} $g', 'pesan', _tanpaRahasia),
);

void main() {
  group('cekServer', () {
    test('200 berarti terjangkau, tanpa /api/v1 dan tanpa token', () async {
      expect(await _menjawab(200, {'status': 'ok'}).cekServer(), isTrue);
      expect(_terkirim.method, 'GET');
      expect(_terkirim.url.path, '/health');
      expect(
        _terkirim.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains('authorization')),
      );
    });

    test('500, jaringan putus, dan batas waktu: tidak terjangkau', () async {
      expect(await _menjawab(500, {}).cekServer(), isFalse);
      expect(await _putus().cekServer(), isFalse);
      expect(await _diam().cekServer(), isFalse);
    });

    test(
      '200 tanpa status ok, misalnya halaman login WiFi: tidak terjangkau',
      () async {
        expect(await _halamanWifi().cekServer(), isFalse);
        expect(await _menjawab(200, {}).cekServer(), isFalse);
        expect(await _menjawab(200, {'status': 'mati'}).cekServer(), isFalse);
      },
    );
  });

  group('kirimPerubahan', () {
    test('mengirim operasi apa adanya dan membaca hasilnya', () async {
      final hasil = await _menjawab(200, {
        'hasil': [_diterima, _ditolak],
      }).kirimPerubahan(_duaOperasi, token: _token);

      expect(_terkirim.method, 'POST');
      expect(_terkirim.url.path, '/api/v1/sync');
      expect(_terkirim.headers['Authorization'], 'Bearer $_token');
      expect(jsonDecode(_terkirim.body), {'operasi': _duaOperasi});

      final [terima, tolak] = hasil;
      expect(terima.idOperasi, 'op-1');
      expect(terima.hasil, StatusOperasi.diterima);
      expect(terima.kode ?? terima.pesan, isNull);
      expect(terima.dataServer, _diterima['data_server']);
      expect(tolak.idOperasi, 'op-2');
      expect(tolak.hasil, StatusOperasi.ditolak);
      expect(tolak.kode, 'STOK_TIDAK_CUKUP');
      expect(tolak.pesan, _ditolak['pesan']);
      expect(tolak.dataServer, isNull);
    });

    for (final status in [400, 401, 403, 500]) {
      test('$status jadi GalatServer', () async {
        final klien = _menjawab(status, {
          'kode': 'KODE_$status',
          'pesan': 'Pesan server.',
          'kolom': <String, String>{},
        });
        await expectLater(
          klien.kirimPerubahan(_operasi, token: _token),
          throwsA(
            isA<GalatServer>()
                .having((g) => g.status, 'status', status)
                .having((g) => g.kode, 'kode', 'KODE_$status')
                .having((g) => '${g.pesan} $g', 'pesan', _tanpaRahasia),
          ),
        );
      });
    }

    test('jaringan putus dan batas waktu jadi GalatKomunikasi', () async {
      await expectLater(
        _putus().kirimPerubahan(_operasi, token: _token),
        _galatKomunikasi(JenisGalatKomunikasi.tidakTerjangkau),
      );
      await expectLater(
        _diam().kirimPerubahan(_operasi, token: _token),
        _galatKomunikasi(JenisGalatKomunikasi.batasWaktuHabis),
      );
    });

    test('jawaban yang tidak sesuai kontrak ditolak', () async {
      for (final rusak in [
        {..._diterima, 'hasil': 'entah'},
        {..._diterima}..remove('id_operasi'),
      ]) {
        final klien = _menjawab(200, {
          'hasil': [rusak],
        });
        await expectLater(
          klien.kirimPerubahan(_operasi, token: _token),
          _galatKomunikasi(JenisGalatKomunikasi.jawabanTidakSah),
        );
      }
    });

    final hasilTidakCocok = <String, List<Map<String, dynamic>>>{
      'kosong': [],
      'kurang satu': [_diterima],
      'id asing': [
        _diterima,
        {..._ditolak, 'id_operasi': 'op-asing'},
      ],
      'urutan tertukar': [_ditolak, _diterima],
    };
    for (final MapEntry(key: nama, value: hasil) in hasilTidakCocok.entries) {
      test('hasil $nama ditolak', () async {
        await expectLater(
          _menjawab(200, {
            'hasil': hasil,
          }).kirimPerubahan(_duaOperasi, token: _token),
          _galatKomunikasi(JenisGalatKomunikasi.jawabanTidakSah),
        );
      });
    }

    test('200 berupa HTML ditolak', () async {
      await expectLater(
        _halamanWifi().kirimPerubahan(_operasi, token: _token),
        _galatKomunikasi(JenisGalatKomunikasi.jawabanTidakSah),
      );
    });

    test('tanpa token ditolak sebelum dikirim', () async {
      await expectLater(
        _menjawab(200, {'hasil': []}).kirimPerubahan(_operasi),
        throwsA(isA<GalatPermintaan>()),
      );
    });
  });
}
