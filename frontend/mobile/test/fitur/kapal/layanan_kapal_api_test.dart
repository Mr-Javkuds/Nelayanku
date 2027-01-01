import 'dart:async';
import 'dart:convert';

import 'package:api_client/api_client.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/kapal/halaman_kapal.dart';
import 'package:nelayanku/fitur/kapal/halaman_profil_kapal.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart';
import 'package:nelayanku/fitur/kapal/layanan_kapal_api.dart';
import 'package:nelayanku/fitur/kapal/layanan_kapal_tiruan.dart';
import 'package:nelayanku/fitur/pantauan/halaman_pantauan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart'
    show layananPantauanProvider;
import 'package:ui_kit/ui_kit.dart';

import '../pantauan/bantuan_pantauan.dart' show LayananPantauanPalsu;
import 'bantuan_kapal.dart';

const _pesanPeriksaDaftar =
    'Jawaban server tidak diterima. '
    'Periksa daftar kapal sebelum menyimpan lagi.';

Map<String, Object?> _json({
  String id = 'kpl-1',
  String nama = 'KM Sinar Laut Jaya',
  String? status = 'Berlayar',
}) => {
  'id_kapal': id,
  'nama_kapal': nama,
  'nomor_registrasi': 'GT.120 No. 4521/Ba',
  'pangkalan': pangkalanBawaan,
  'catatan': null,
  'nama_pengelola': 'Budi Hartono',
  'nama_nakhoda': 'Sutrisno',
  'status_pelayaran': status,
  'terlambat': true,
  'sinkron_terakhir': null,
};

http.Response _jawab(int status, Object isi) =>
    http.Response(jsonEncode(isi), status);

http.Response _daftar(List<Map<String, Object?>> kapal) =>
    _jawab(200, {'data': kapal});

http.Response _tolak(
  int status,
  String kode,
  String pesan, [
  Map<String, String> kolom = const {},
]) => _jawab(status, {
  'kode': kode,
  'pesan': pesan,
  'kolom': kolom,
  'id_permintaan': 'req-01',
});

api.KlienKapal _klien(MockClientHandler server) => api.KlienKapal(
  alamatServer: 'https://contoh.test',
  platform: api.PlatformLogin.android,
  httpClient: MockClient(server),
  batasWaktu: const Duration(milliseconds: 20),
);

const ProfilKapal _profil = (
  namaKapal: 'KM Bahari',
  nomorRegistrasi: null,
  pangkalan: pangkalanBawaan,
  catatan: null,
);

Sesi _sesi(String id) => Sesi(
  token: 'token-$id',
  peran: Peran.pengelola,
  idPengguna: id,
  namaLengkap: 'Budi Hartono',
  kedaluwarsa: DateTime.utc(2028),
);

class _SesiKontrol extends SesiNotifier {
  @override
  Sesi? build() => _sesi('a');

  void atur(Sesi? sesi) => state = sesi;
}

Matcher _galat(String pesan, [Map<String, String> kolom = const {}]) => throwsA(
  isA<GalatKapal>()
      .having((g) => g.pesan, 'pesan', pesan)
      .having((g) => g.kolom, 'kolom', kolom),
);

void main() {
  group('permintaan', () {
    late http.Request terkirim;

    LayananKapalApi layanan(http.Response jawaban) => LayananKapalApi(
      _klien((permintaan) async {
        terkirim = permintaan;
        return jawaban;
      }),
      'token-a',
    );

    void periksa(String metode, String jalur) {
      expect(terkirim.method, metode);
      expect(terkirim.url.path, jalur);
      expect(terkirim.headers['Authorization'], 'Bearer token-a');
    }

    test('daftar membaca semua isi kapal', () async {
      final kapal = await layanan(
        _daftar([
          _json(),
          _json(id: 'kpl-2', status: 'Persiapan'),
          _json(id: 'kpl-3', status: null),
        ]),
      ).daftar();

      periksa('GET', '/api/v1/kapal');
      expect(kapal.first, (
        id: 'kpl-1',
        profil: (
          namaKapal: 'KM Sinar Laut Jaya',
          nomorRegistrasi: 'GT.120 No. 4521/Ba',
          pangkalan: pangkalanBawaan,
          catatan: null,
        ),
        namaNakhoda: 'Sutrisno',
        status: StatusAktif.berlayar,
        terlambat: true,
      ));
      expect(kapal.map((k) => k.status), [
        StatusAktif.berlayar,
        StatusAktif.persiapan,
        null,
      ]);
    });

    test('buat mengirim profil', () async {
      final kapal = await layanan(_jawab(201, _json())).buat(_profil);

      periksa('POST', '/api/v1/kapal');
      expect(jsonDecode(terkirim.body), {
        'nama_kapal': 'KM Bahari',
        'pangkalan': pangkalanBawaan,
      });
      expect(kapal.id, 'kpl-1');
    });

    test('ubah hanya mengirim perubahan, termasuk null', () async {
      await layanan(_jawab(200, _json()))
          .ubah('kpl-1', {KolomKapal.catatan: null});

      periksa('PATCH', '/api/v1/kapal/kpl-1');
      expect(jsonDecode(terkirim.body), {'catatan': null});
    });
  });

  group('galat', () {
    for (final (status, kode, pesan) in [
      (401, 'SESI_HABIS', 'Sesi berakhir. Silakan login lagi.'),
      (403, 'AKSES_DITOLAK', 'Hak akses tidak mencukupi.'),
      (404, 'TIDAK_DITEMUKAN', 'Data tidak ditemukan.'),
    ]) {
      test('$status tampil dengan pesan server', () async {
        final layanan = LayananKapalApi(
          _klien((_) async => _tolak(status, kode, pesan)),
          'token-a',
        );
        await expectLater(layanan.daftar(), _galat(pesan));
        await expectLater(layanan.buat(_profil), _galat(pesan));
        await expectLater(layanan.ubah('x', {'catatan': ''}), _galat(pesan));
      });
    }

    test('422 membawa pesan per kolom', () async {
      const kolom = {KolomKapal.nama: 'Nama kapal wajib diisi.'};
      const pesan = 'Periksa kembali isian Anda.';
      final layanan = LayananKapalApi(
        _klien((_) async => _tolak(422, 'ISIAN_TIDAK_SAH', pesan, kolom)),
        'token-a',
      );
      await expectLater(layanan.buat(_profil), _galat(pesan, kolom));
    });

    // Kapal mungkin sudah tersimpan walau jawabannya tidak sampai.
    final tanpaJawaban = <(String, MockClientHandler, String)>[
      (
        'koneksi putus',
        (_) => throw http.ClientException('putus'),
        'Server tidak dapat dijangkau. Periksa koneksi jaringan.',
      ),
      (
        'waktu habis',
        (_) => Completer<http.Response>().future,
        'Waktu tunggu habis. Coba lagi.',
      ),
      (
        'jawaban 201 tidak terbaca',
        (_) async => http.Response('<html>', 201),
        'Jawaban server tidak dapat dibaca.',
      ),
      (
        'galat 502 dari perantara',
        (_) async => http.Response('<html>', 502),
        'Jawaban server tidak dapat dibaca.',
      ),
    ];
    for (final (nama, server, pesan) in tanpaJawaban) {
      test('$nama: hanya buat yang meminta periksa daftar', () async {
        final layanan = LayananKapalApi(_klien(server), 'token-a');
        await expectLater(layanan.buat(_profil), _galat(_pesanPeriksaDaftar));
        await expectLater(layanan.daftar(), _galat(pesan));
        await expectLater(
          layanan.ubah('kpl-1', {'catatan': ''}),
          _galat(pesan),
        );
      });
    }
  });

  test('data tiruan hanya untuk dev debug tanpa alamat server', () {
    final server = LayananKapalApi(_klien((_) async => _daftar([])), 'token-a');
    LayananKapal pilih(String? flavor, bool debug, String alamat) =>
        pilihLayananKapal(flavor, debug, alamat, () => server);

    expect(pilih('dev', true, ''), isA<LayananKapalTiruan>());
    expect(pilih('dev', true, 'https://contoh.test'), same(server));
    expect(pilih('dev', false, ''), same(server));
    for (final flavor in ['demo', 'staging', 'prod', null]) {
      expect(pilih(flavor, true, ''), same(server), reason: '$flavor');
    }
  });

  test('token mengikuti akun yang sedang masuk', () async {
    final token = <String?>[];
    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiKontrol.new),
        // Tes berjalan dengan flavor dev, yang bawaannya data tiruan.
        layananKapalProvider.overrideWith(
          (ref) => ref.watch(layananKapalServerProvider),
        ),
        klienKapalProvider.overrideWithValue(
          _klien((permintaan) async {
            token.add(permintaan.headers['Authorization']);
            return _daftar([_json()]);
          }),
        ),
      ],
    );
    addTearDown(wadah.dispose);

    expect(await wadah.read(daftarKapalProvider.future), hasLength(1));
    (wadah.read(sesiProvider.notifier) as _SesiKontrol).atur(_sesi('b'));
    await wadah.read(daftarKapalProvider.future);
    expect(token, ['Bearer token-a', 'Bearer token-b']);

    // Setelah keluar tidak ada permintaan lagi.
    (wadah.read(sesiProvider.notifier) as _SesiKontrol).atur(null);
    await expectLater(wadah.read(daftarKapalProvider.future), throwsStateError);
    expect(token, hasLength(2));
  });

  group('layar', () {
    Future<ProviderContainer> buka(
      WidgetTester tester,
      LayananKapal Function(String idPengelola) layanan,
      Widget halaman,
    ) async {
      final wadah = ProviderContainer(
        overrides: [
          sesiProvider.overrideWith(_SesiKontrol.new),
          layananKapalProvider.overrideWith(
            (ref) => layanan(butuhSesiPengelola(ref)),
          ),
          layananPantauanProvider.overrideWithValue(LayananPantauanPalsu()),
        ],
      );
      addTearDown(wadah.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: wadah,
          child: MaterialApp(theme: temaTerang(), home: halaman),
        ),
      );
      // Kapal dimuat dulu, baru pelayarannya.
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();
      return wadah;
    }

    final halaman = {
      'daftar': HalamanKapal(
        onPilihTab: (_) {},
        onTambah: () {},
        onBuka: (_) {},
      ),
      // Id kapalnya sama di kedua akun, supaya yang diuji pemiliknya.
      'profil': HalamanProfilKapal(
        id: idJaya,
        onPilihTab: (_) {},
        onKembali: () {},
      ),
      'pelayaran': HalamanPantauan(onPilihTab: (_) {}, onBuka: (_) {}),
    };
    for (final MapEntry(key: nama, value: layar) in halaman.entries) {
      final milikA = find.text(
        nama == 'pelayaran' ? 'Pelayaran PLY-2026-014' : 'KM Sinar Laut Jaya',
      );
      testWidgets('$nama: data akun lama hilang setelah ganti akun', (
        tester,
      ) async {
        final akunB = Completer<List<KapalSaya>>();
        final wadah = await buka(
          tester,
          (id) => id == 'a' ? LayananKapalPalsu() : _DaftarTertahan(akunB),
          layar,
        );
        expect(milikA, findsOneWidget);

        (wadah.read(sesiProvider.notifier) as _SesiKontrol).atur(_sesi('b'));
        await tester.pump();
        expect(milikA, findsNothing);
        expect(find.byType(KeadaanMemuat), findsOneWidget);

        const pesan = 'Hak akses tidak mencukupi.';
        akunB.completeError(const GalatKapal(pesan));
        await tester.pumpAndSettle();
        expect(milikA, findsNothing);
        expect(find.text(pesan), findsOneWidget);
      });
    }

    testWidgets('tambah kapal gagal: daftar dimuat ulang, isian tetap', (
      tester,
    ) async {
      final layanan = LayananKapalPalsu();
      final wadah = await buka(
        tester,
        (_) => layanan,
        HalamanProfilKapal(onPilihTab: (_) {}, onKembali: () {}),
      );
      // Meniru layar daftar yang masih terbuka di bawah formulir.
      var dimuat = 0;
      wadah.listen(daftarKapalProvider, (_, hasil) {
        if (!hasil.isLoading) dimuat++;
      });
      await tester.pumpAndSettle();
      expect(dimuat, 1);

      layanan.galat = const GalatKapal(_pesanPeriksaDaftar);
      await tester.enterText(find.byType(TextField).first, 'KM Bahari');
      await tester.ensureVisible(find.text('Simpan'));
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(find.text(_pesanPeriksaDaftar), findsOneWidget);
      expect(find.text('KM Bahari'), findsOneWidget);
      expect(dimuat, 2);
    });
  });
}

class _DaftarTertahan extends LayananKapalPalsu {
  _DaftarTertahan(this._hasil);

  final Completer<List<KapalSaya>> _hasil;

  @override
  Future<List<KapalSaya>> daftar() => _hasil.future;
}
