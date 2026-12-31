import 'dart:convert';

import 'package:api_client/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

const _token = 'token-rahasia-123';
const _kapal = <String, dynamic>{
  'id_kapal': 'kpl-1',
  'nama_kapal': 'KM Sinar Laut Jaya',
  'nomor_registrasi': 'GT.120 No. 4521/Ba',
  'pangkalan': 'Juwana, Kabupaten Pati',
  'catatan': null,
  'nama_pengelola': 'Budi Hartono',
  'nama_nakhoda': 'Sutrisno',
  'status_pelayaran': 'Berlayar',
  'terlambat': false,
  'sinkron_terakhir': '2026-12-21T00:45:00Z',
};

late http.Request _terkirim;

KlienKapal _klien(
  int status,
  Object isi, [
  PlatformLogin platform = PlatformLogin.android,
]) => KlienKapal(
  alamatServer: 'https://api.nelayanku.example',
  platform: platform,
  httpClient: MockClient((req) async {
    _terkirim = req;
    return http.Response(jsonEncode(isi), status);
  }),
);

String get _alamat => _terkirim.url.path;

Iterable<String> get _header =>
    _terkirim.headers.keys.map((k) => k.toLowerCase());

Matcher _galatServer(int status, Map<String, String> kolom) => throwsA(
  isA<GalatServer>()
      .having((g) => g.status, 'status', status)
      .having((g) => g.kolom, 'kolom', kolom)
      .having((g) => '${g.pesan} $g', 'pesan', isNot(contains(_token))),
);

void main() {
  test('daftar membaca semua kolom kapal', () async {
    final kosong = {
      ..._kapal,
      'nomor_registrasi': null,
      'nama_nakhoda': null,
      'status_pelayaran': null,
      'sinkron_terakhir': null,
    };
    final data = [
      _kapal,
      {..._kapal, 'status_pelayaran': 'Persiapan'},
      kosong,
    ];
    final hasil = await _klien(200, {'data': data}).daftar(token: _token);

    expect(_terkirim.method, 'GET');
    expect(_alamat, '/api/v1/kapal');
    expect(_terkirim.headers['Authorization'], 'Bearer $_token');
    expect(_header, isNot(contains('x-nelayanku-web')));

    final k = hasil.first;
    expect(
      [k.idKapal, k.namaKapal, k.nomorRegistrasi, k.pangkalan, k.catatan],
      [
        'kpl-1',
        'KM Sinar Laut Jaya',
        'GT.120 No. 4521/Ba',
        'Juwana, Kabupaten Pati',
        null,
      ],
    );
    expect(
      [k.namaPengelola, k.namaNakhoda, k.terlambat],
      ['Budi Hartono', 'Sutrisno', false],
    );
    expect(k.sinkronTerakhir, DateTime.utc(2026, 12, 21, 0, 45));
    expect(k.sinkronTerakhir!.isUtc, isTrue);
    expect(hasil.map((e) => e.statusPelayaran), [
      StatusPelayaranAktif.berlayar,
      StatusPelayaranAktif.persiapan,
      null,
    ]);
    final n = hasil.last;
    expect(n.nomorRegistrasi ?? n.namaNakhoda ?? n.sinkronTerakhir, isNull);
  });

  test('daftar kosong', () async {
    expect(await _klien(200, {'data': []}).daftar(token: _token), isEmpty);
  });

  test('buat mengirim kolom terisi saja, 422 jadi GalatServer', () async {
    await _klien(201, _kapal).buat(token: _token, namaKapal: 'KM Baru');
    expect(_terkirim.method, 'POST');
    expect(_alamat, '/api/v1/kapal');
    expect(jsonDecode(_terkirim.body), {'nama_kapal': 'KM Baru'});

    const kolom = {'nama_kapal': 'Nama kapal wajib diisi.'};
    final klien = _klien(422, {
      'kode': 'ISIAN_TIDAK_SAH',
      'pesan': 'Periksa kembali isian Anda.',
      'kolom': kolom,
    });
    await expectLater(
      klien.buat(token: _token, namaKapal: ''),
      _galatServer(422, kolom),
    );
  });

  test('ubah tetap mengirim null, 404 jadi GalatServer', () async {
    await _klien(200, _kapal).ubah('kpl-1', {'catatan': null}, token: _token);
    expect(_terkirim.method, 'PATCH');
    expect(_alamat, '/api/v1/kapal/kpl-1');
    expect(jsonDecode(_terkirim.body), {'catatan': null});

    final klien = _klien(404, {
      'kode': 'TIDAK_DITEMUKAN',
      'pesan': 'Data tidak ditemukan.',
      'kolom': <String, String>{},
    });
    await expectLater(
      klien.ubah('kpl-9', {'catatan': null}, token: _token),
      _galatServer(404, {}),
    );
  });

  test('jawaban tidak sah jadi GalatKomunikasi', () async {
    for (final rusak in [
      {..._kapal}..remove('nama_kapal'),
      {..._kapal, 'status_pelayaran': 'Tenggelam'},
    ]) {
      final klien = _klien(200, {
        'data': [rusak],
      });
      await expectLater(
        klien.daftar(token: _token),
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
                allOf(isNot(contains(_token)), isNot(contains('kpl-1'))),
              ),
        ),
      );
    }
  });

  test('header Web tanpa Authorization', () async {
    const web = PlatformLogin.web;
    await _klien(200, {'data': []}, web).daftar(token: _token);
    expect(_header, isNot(contains('authorization')));
    expect(_header, isNot(contains('x-nelayanku-web')));

    await _klien(201, _kapal, web).buat(token: _token, namaKapal: 'KM Baru');
    expect(_terkirim.headers['X-NelayanKU-Web'], '1');
    expect(_header, isNot(contains('authorization')));

    await _klien(200, _kapal, web).ubah('kpl-1', {'catatan': null});
    expect(_terkirim.headers['X-NelayanKU-Web'], '1');
    expect(_header, isNot(contains('authorization')));
  });
}
