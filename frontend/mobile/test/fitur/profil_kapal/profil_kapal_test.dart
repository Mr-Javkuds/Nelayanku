import 'dart:async';

import 'package:api_client/api_client.dart' as api;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/klien_kapal_dummy.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/profil_kapal/halaman_profil_kapal.dart';
import 'package:nelayanku/fitur/profil_kapal/profil_kapal.dart';

void main() {
  test('GET kapal disimpan ke lokal dengan waktu UTC', () async {
    final fixture = await _Fixture.buat(const KlienKapalDummy());
    addTearDown(fixture.tutup);
    final hasil = await fixture.baca();
    expect(hasil?.idKapal, 'dummy-kapal');
    expect(hasil?.sinkronTerakhir?.isUtc, isTrue);
    expect(
      (await fixture.db.select(fixture.db.kapal).get()).single.namaKapal,
      'Kapal Dummy',
    );
  });

  test('tanpa sinyal memakai data lokal setelah server gagal', () async {
    final klien = _Luring();
    final fixture = await _Fixture.buat(klien, isiLokal: true);
    addTearDown(fixture.tutup);
    final hasil = <DataKapal?>[];
    final subscription = fixture.container.listen(
      profilKapalProvider,
      (_, value) => value.whenData(hasil.add),
    );
    addTearDown(subscription.close);
    await klien.gagal.future;
    expect(klien.panggilan, 1);
    expect(hasil.last?.namaKapal, 'Lokal');
    expect(
      (await fixture.db.select(fixture.db.kapal).get()).single.namaKapal,
      'Lokal',
    );
  });

  test('data lokal tampil sebelum jawaban server', () async {
    final klien = _KlienTunda();
    final fixture = await _Fixture.buat(klien, isiLokal: true);
    addTearDown(fixture.tutup);
    final lokal = Completer<void>();
    final hasilBaru = Completer<void>();
    final subscription = fixture.container.listen(profilKapalProvider, (
      _,
      value,
    ) {
      value.whenData((kapal) {
        if (kapal?.namaKapal == 'Lokal' && !lokal.isCompleted) lokal.complete();
        if (kapal?.namaKapal == 'Contoh' && !hasilBaru.isCompleted) {
          hasilBaru.complete();
        }
      });
    });
    addTearDown(subscription.close);
    await lokal.future;
    expect(klien.jawaban.isCompleted, isFalse);
    klien.jawaban.complete([_kapal('dummy-kapal')]);
    await hasilBaru.future;
  });

  test('syarat dummy sama dengan pakaiKlienDummy', () {
    expect(_dummy('dev', true, ''), isTrue);
    expect(_dummy('demo', true, ''), isFalse);
    expect(_dummy('dev', false, ''), isFalse);
    expect(_dummy('dev', true, 'https://server.example'), isFalse);
  });

  test('kapal lain dari server tidak disimpan', () async {
    final fixture = await _Fixture.buat(_Klien([_kapal('asing')]));
    addTearDown(fixture.tutup);
    await fixture.sampaiSelesai();
    expect(await fixture.db.select(fixture.db.kapal).get(), isEmpty);
  });

  test('jawaban server lama dibuang setelah akun berganti', () async {
    final klien = _KlienTunda();
    final fixture = await _Fixture.buat(klien, sesiBerubah: true);
    addTearDown(fixture.tutup);
    await klien.dipanggil.future;
    (fixture.container.read(sesiProvider.notifier) as _SesiBerubah).ubah();
    klien.jawaban.complete([_kapal('dummy-kapal')]);
    await fixture.sampaiSelesai();
    expect(await fixture.db.select(fixture.db.kapal).get(), isEmpty);
  });

  testWidgets('isi profil tampil dan tombol kembali bekerja', (tester) async {
    final fixture = await _Fixture.buat(const KlienKapalDummy());
    addTearDown(fixture.tutup);
    var kembali = 0;
    await tester.pumpWidget(fixture.layar(() => kembali++));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Kapal Dummy'), findsOneWidget);
    expect(find.text('Profil kapal dikelola oleh pengelola.'), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali'));
    expect(kembali, 1);
  });

  testWidgets('galat tanpa cache menyediakan coba lagi', (tester) async {
    final klien = _Luring();
    final fixture = await _Fixture.buat(klien);
    addTearDown(fixture.tutup);
    await tester.pumpWidget(fixture.layar(() {}, klien));
    await klien.gagal.future;
    for (var i = 0; i < 8 && find.text('Coba lagi').evaluate().isEmpty; i++) {
      await tester.pump(Duration.zero);
    }
    expect(
      find.text('Server tidak dapat dijangkau. Periksa koneksi jaringan.'),
      findsOneWidget,
    );
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('503: salinan lokal tetap tampil', (tester) async {
    final klien = _Menolak(503, 'Server sedang terganggu.');
    final fixture = await _Fixture.buat(klien, isiLokal: true);
    addTearDown(fixture.tutup);
    await tester.pumpWidget(fixture.layar(() {}, klien));
    await tester.pumpAndSettle();
    expect(find.text('Lokal'), findsOneWidget);
    expect(find.text('Server sedang terganggu.'), findsNothing);
  });

  // Semua kasus punya salinan lokal, yang tidak boleh tetap tampil.
  for (final (nama, klien, idKapal, pesan) in [
    (
      '401',
      _Menolak(401, 'Sesi habis.'),
      'dummy-kapal',
      const GalatSesiHabis().pesan,
    ),
    ('403', _Menolak(403, 'Akses ditolak.'), 'dummy-kapal', 'Akses ditolak.'),
    (
      'kapal tidak lagi diberikan',
      _Klien([_kapal('asing')]),
      'dummy-kapal',
      'Data tidak ditemukan.',
    ),
    (
      'akun tanpa kapal',
      _Klien([_kapal('dummy-kapal')]),
      null,
      'Akun belum dapat digunakan. Hubungi Admin.',
    ),
  ]) {
    testWidgets('$nama: profil lama tidak tampil', (tester) async {
      final fixture = await _Fixture.buat(klien, isiLokal: true);
      addTearDown(fixture.tutup);
      await tester.pumpWidget(fixture.layar(() {}, klien, idKapal));
      await tester.pumpAndSettle();
      expect(find.text(pesan), findsOneWidget);
      expect(find.text('Lokal'), findsNothing);
      expect(find.textContaining('Periksa koneksi'), findsNothing);
      // Hanya 401 yang meminta login ulang.
      final sesiHabis = nama == '401';
      expect(find.text('Login lagi'), findsNWidgets(sesiHabis ? 1 : 0));
      expect(find.text('Coba lagi'), findsNWidgets(sesiHabis ? 0 : 1));
    });
  }
}

bool _dummy(String flavor, bool debug, String alamat) =>
    pilihKlienKapal(flavor, debug, alamat, _buatKlien) is KlienKapalDummy;

api.KlienKapal _buatKlien() => _Klien([]);

api.Kapal _kapal(String id) => api.Kapal(
  idKapal: id,
  namaKapal: 'Contoh',
  nomorRegistrasi: null,
  pangkalan: 'Juwana',
  catatan: null,
  namaPengelola: 'Pengelola',
  namaNakhoda: null,
  statusPelayaran: null,
  terlambat: false,
  sinkronTerakhir: DateTime.utc(2027),
);

class _Fixture {
  _Fixture(this.db, this.container);
  final DatabaseLokal db;
  final ProviderContainer container;
  late final subscription = container.listen(profilKapalProvider, (_, _) {});

  static Future<_Fixture> buat(
    api.KlienKapal klien, {
    bool isiLokal = false,
    bool sesiBerubah = false,
  }) async {
    final db = DatabaseLokal(NativeDatabase.memory());
    if (isiLokal) await db.into(db.kapal).insert(_lokal());
    final container = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(sesiBerubah ? _SesiBerubah.new : _Sesi.new),
        databaseLokalProvider.overrideWithValue(db),
        klienKapalProvider.overrideWithValue(klien),
      ],
    );
    return _Fixture(db, container)..subscription;
  }

  static KapalCompanion _lokal() => KapalCompanion.insert(
    idKapal: 'dummy-kapal',
    namaKapal: 'Lokal',
    pangkalan: 'Juwana',
    namaPengelola: 'Pengelola',
  );

  Future<DataKapal?> baca() => container.read(profilKapalProvider.future);
  Future<void> sampaiSelesai() async {
    await container.read(profilKapalProvider.future);
    await Future<void>.delayed(Duration.zero);
  }

  Widget layar(
    VoidCallback kembali, [
    api.KlienKapal? klien,
    String? idKapal = 'dummy-kapal',
  ]) => ProviderScope(
    overrides: [
      sesiProvider.overrideWith(() => _Sesi(idKapal)),
      databaseLokalProvider.overrideWithValue(db),
      klienKapalProvider.overrideWithValue(klien ?? const KlienKapalDummy()),
    ],
    child: MaterialApp(home: HalamanProfilKapalNelayan(onKembali: kembali)),
  );

  Future<void> tutup() async {
    subscription.close();
    container.dispose();
    await db.close();
  }
}

class _Klien implements api.KlienKapal {
  _Klien(this.response);
  final List<api.Kapal> response;
  @override
  String get alamatServer => 'https://server.example';
  @override
  api.PlatformLogin get platform => api.PlatformLogin.android;
  @override
  Duration get batasWaktu => const Duration(seconds: 1);
  @override
  Future<List<api.Kapal>> daftar({String? token}) async => response;
  @override
  Future<api.Kapal> buat({
    String? token,
    required String namaKapal,
    String? nomorRegistrasi,
    String? pangkalan,
    String? catatan,
  }) => throw UnimplementedError();
  @override
  Future<api.Kapal> ubah(
    String id,
    Map<String, String?> perubahan, {
    String? token,
  }) => throw UnimplementedError();
}

class _KlienTunda extends _Klien {
  _KlienTunda() : super([]);
  final jawaban = Completer<List<api.Kapal>>();
  final dipanggil = Completer<void>();
  @override
  Future<List<api.Kapal>> daftar({String? token}) {
    if (!dipanggil.isCompleted) dipanggil.complete();
    return jawaban.future;
  }
}

/// Server menjawab dengan galat [status].
class _Menolak extends _Klien {
  _Menolak(this.status, this.pesan) : super([]);
  final int status;
  final String pesan;
  @override
  Future<List<api.Kapal>> daftar({String? token}) async =>
      throw api.GalatServer(status: status, kode: 'DITOLAK', pesan: pesan);
}

class _Luring extends _Klien {
  _Luring() : super([]);
  final gagal = Completer<void>();
  var panggilan = 0;
  @override
  Future<List<api.Kapal>> daftar({String? token}) async {
    panggilan++;
    if (!gagal.isCompleted) gagal.complete();
    throw const api.GalatKomunikasi(
      jenis: api.JenisGalatKomunikasi.tidakTerjangkau,
      pesan: 'Server tidak dapat dijangkau. Periksa koneksi jaringan.',
    );
  }
}

class _Sesi extends SesiNotifier {
  _Sesi([this.idKapal = 'dummy-kapal']);
  final String? idKapal;
  @override
  Sesi? build() => Sesi(
    token: 'dummy-token-dummy-nelayan',
    peran: Peran.nelayan,
    idPengguna: 'u1',
    namaLengkap: 'Nelayan',
    idKapal: idKapal,
    kedaluwarsa: DateTime.utc(2028),
  );
}

class _SesiBerubah extends _Sesi {
  void ubah() => state = null;
}
