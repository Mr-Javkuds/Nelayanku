import 'dart:async';
import 'dart:convert';

import 'package:api_client/api_client.dart' as api;
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/klien_sinkron_dummy.dart';
import 'package:nelayanku/app/pengirim_antrean.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';

class _SesiTes extends SesiNotifier {
  @override
  Sesi? build() => null;
  void masukSebagai(String id, {Peran peran = Peran.nelayan, String? token}) =>
      state = Sesi(
        token: token ?? 'token-$id',
        peran: peran,
        idPengguna: id,
        namaLengkap: 'Sutrisno',
        idKapal: peran == Peran.nelayan ? 'k1' : null,
        kedaluwarsa: DateTime.utc(2027, 1, 30),
      );
  void keluarTes() => state = null;
}

/// Server tiruan: mencatat kiriman dan menjawab lewat [jawab].
class _KlienTiruan extends KlienSinkronDummy {
  _KlienTiruan() : super();

  bool terjangkau = true;
  final kiriman = <List<Map<String, dynamic>>>[];
  final token = <String?>[];

  /// Diisi untuk menolak operasi tertentu: id_operasi ke kode.
  final ditolak = <String, String>{};

  /// Diisi untuk menolak semua operasi dengan kode ini.
  String? tolakSemua;

  /// Dijalankan setelah kiriman dicatat; boleh menunggu atau melempar galat.
  Future<void> Function()? gangguan;

  @override
  Future<bool> cekServer() async => terjangkau;

  @override
  Future<List<api.HasilOperasi>> kirimPerubahan(
    List<Map<String, dynamic>> operasi, {
    String? token,
  }) async {
    kiriman.add(operasi);
    this.token.add(token);
    await gangguan?.call();
    return [
      for (final o in operasi)
        api.HasilOperasi(
          idOperasi: o['id_operasi'] as String,
          hasil: (tolakSemua ?? ditolak[o['id_operasi']]) == null
              ? api.StatusOperasi.diterima
              : api.StatusOperasi.ditolak,
          kode: tolakSemua ?? ditolak[o['id_operasi']],
          pesan: null,
          dataServer: null,
        ),
    ];
  }

  List<String> idKiriman(int ke) => [
    for (final o in kiriman[ke]) o['id_operasi'] as String,
  ];
}

const _putus = api.GalatKomunikasi(
  jenis: api.JenisGalatKomunikasi.tidakTerjangkau,
  pesan: 'putus',
);

const _tidakSah = api.GalatKomunikasi(
  jenis: api.JenisGalatKomunikasi.jawabanTidakSah,
  pesan: 'tidak sah',
);

api.GalatServer _galatServer(int status) =>
    api.GalatServer(status: status, kode: 'X', pesan: 'x');

void main() {
  late _KlienTiruan klien;
  late ProviderContainer wadah;

  _SesiTes sesi() => wadah.read(sesiProvider.notifier) as _SesiTes;
  DatabaseLokal db() => wadah.read(databaseLokalProvider);
  KeadaanPengirim keadaan() => wadah.read(pengirimAntreanProvider);
  Future<void> sinkronkan({bool ulangTurunan = false}) => wadah
      .read(pengirimAntreanProvider.notifier)
      .sinkronkan(ulangTurunan: ulangTurunan);

  void bukaAplikasi() {
    wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiTes.new),
        klienSinkronProvider.overrideWithValue(klien),
        pembukaDatabaseProvider.overrideWithValue(
          (_) => DatabaseConnection(
            NativeDatabase.memory(),
            closeStreamsSynchronously: true,
          ),
        ),
      ],
    );
    addTearDown(wadah.dispose);
    wadah.listen(pengirimAntreanProvider, (_, _) {});
  }

  Future<void> tambah(String id, {String? idLokal, String? data = '{}'}) =>
      db().tambahAntreanSinkron(
        idOperasi: id,
        entitas: EntitasSinkron.biaya,
        operasi: data == null ? OperasiSinkron.hapus : OperasiSinkron.buat,
        idLokal: idLokal ?? id,
        waktuPerubahan: DateTime.utc(2027, 1, 1, 8),
        data: data,
      );

  /// Memberi waktu pemicu otomatis untuk selesai.
  Future<void> tunggu() =>
      Future<void>.delayed(const Duration(milliseconds: 100));

  Future<int> sisa() async => (await db().ambilAntreanMenunggu()).length;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Tiap akun memakai database memori sendiri, jadi peringatannya tidak berlaku.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    FlutterSecureStorage.setMockInitialValues({});
    klien = _KlienTiruan();
    bukaAplikasi();
  });

  test('uji 5: 3 data saat offline terkirim setelah tersambung', () async {
    klien.terjangkau = false;
    sesi().masukSebagai('a');
    await tambah('op-1', data: '{"jumlah":5000}');
    await tambah('op-2');
    await tambah('op-3', data: null);
    await tunggu();
    expect(klien.kiriman, isEmpty);
    expect(keadaan().serverTerjangkau, isFalse);
    expect(await sisa(), 3);

    klien.terjangkau = true;
    // Kembali ke depan memicu pengiriman tanpa menekan tombol.
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(s);
    }
    await tunggu();

    expect(klien.idKiriman(0), ['op-1', 'op-2', 'op-3']);
    expect(klien.token, ['token-a']);
    expect(klien.kiriman[0].first, {
      'id_operasi': 'op-1',
      'entitas': 'biaya',
      'operasi': 'buat',
      'id_lokal': 'op-1',
      'data': {'jumlah': 5000},
      'waktu_perubahan': '2027-01-01T08:00:00.000Z',
    });
    expect(klien.kiriman[0].last.containsKey('data'), isFalse);
    expect(await sisa(), 0);
    expect(keadaan().serverTerjangkau, isTrue);
    expect(keadaan().mengirim, isFalse);
  });

  testWidgets('antrean berisi dicoba lagi tiap 30 detik', (tester) async {
    klien.terjangkau = false;
    sesi().masukSebagai('a');
    await tambah('op-1');
    // Pemicu pertama selesai dulu dan gagal karena server tidak terjangkau.
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(keadaan().serverTerjangkau, isFalse);
    klien.terjangkau = true;

    await tester.pump(const Duration(seconds: 28));
    expect(klien.kiriman, isEmpty);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(klien.idKiriman(0), ['op-1']);
    wadah.dispose();
  });

  testWidgets('antrean kosong: sambungan dicek lagi sampai server terjangkau', (
    tester,
  ) async {
    klien.terjangkau = false;
    sesi().masukSebagai('a');
    await sinkronkan();
    expect(keadaan().serverTerjangkau, isFalse);

    klien.terjangkau = true;
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(keadaan().serverTerjangkau, isTrue);
    expect(klien.kiriman, isEmpty);
    wadah.dispose();
  });

  for (final (nama, galat) in [
    ('putus', _putus),
    ('jawaban tidak sah', _tidakSah),
    ('400', _galatServer(400)),
    ('500', _galatServer(500)),
  ]) {
    test('uji 6: $nama di tengah kirim, tidak ada data hilang '
        'dan id_operasi tetap sama', () async {
      klien.gangguan = () async => throw galat;
      sesi().masukSebagai('a');
      await tambah('op-1');
      await tunggu();
      expect(klien.kiriman, hasLength(1));
      expect(await sisa(), 1);
      expect(keadaan().perluLogin, isFalse);
      expect(keadaan().serverTerjangkau, galat != _putus);
      expect(keadaan().kirimanGagal, galat != _putus);

      klien.gangguan = null;
      await sinkronkan();
      expect(klien.idKiriman(1), klien.idKiriman(0));
      expect(await sisa(), 0);
      expect(keadaan().kirimanGagal, isFalse);
    });
  }

  test('uji 7: data ditolak dan turunannya tidak dikirim ulang', () async {
    klien.ditolak['op-1'] = 'STOK_TIDAK_CUKUP';
    sesi().masukSebagai('a');
    await tambah('op-1', idLokal: 'biaya-1');
    await tunggu();
    await tambah('op-2', idLokal: 'biaya-1');
    await tunggu();
    await sinkronkan();

    expect(klien.kiriman, hasLength(1));
    final ditolak = await db().ambilAntreanDitolak(sesi: sesi().state!);
    expect(ditolak.single.kodePenolakan, 'STOK_TIDAK_CUKUP');
    expect(await sisa(), 1);
  });

  testWidgets('turunan yang terus dijawab INDUK_DITOLAK hanya dikirim ulang '
      'lewat tombol, sekali tiap ditekan', (tester) async {
    klien.tolakSemua = 'INDUK_DITOLAK';
    sesi().masukSebagai('a');
    await tambah('op-1');
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 2));
    expect(klien.kiriman, hasLength(1));

    await sinkronkan(ulangTurunan: true);
    await tester.pump(const Duration(minutes: 2));
    expect(klien.kiriman, hasLength(2));
    // Id baru, karena server menjawab id lama dengan penolakan lama.
    expect(klien.idKiriman(1), isNot(contains('op-1')));

    klien.tolakSemua = null;
    await sinkronkan(ulangTurunan: true);
    expect(klien.kiriman, hasLength(3));
    final baris = await db().select(db().antreanSinkron).get();
    expect(baris.single.status, StatusSinkron.diterima);
    wadah.dispose();
  });

  test(
    'tombol mengirim ulang turunan walau ada data yang belum diperbaiki',
    () async {
      klien.ditolak.addAll({
        'op-1': 'STOK_TIDAK_CUKUP',
        'op-2': 'INDUK_DITOLAK',
      });
      klien.terjangkau = false;
      sesi().masukSebagai('a');
      await tambah('op-1');
      await tambah('op-2');
      await tunggu();
      klien.terjangkau = true;
      await sinkronkan();
      klien.tolakSemua = 'INDUK_DITOLAK';
      await sinkronkan(ulangTurunan: true);

      // Hanya turunannya, sekali, lalu tertahan lagi.
      expect(klien.kiriman, hasLength(2));
      expect(klien.kiriman.last.single['id_lokal'], 'op-2');
      await tunggu();
      await sinkronkan();
      expect(klien.kiriman, hasLength(2));

      // Induknya ternyata sudah diterima server.
      klien.tolakSemua = null;
      await sinkronkan(ulangTurunan: true);
      expect(klien.kiriman.last.single['id_lokal'], 'op-2');
      await sinkronkan(ulangTurunan: true);
      expect(klien.kiriman, hasLength(3));
      final ditolak = await db().ambilAntreanDitolak(sesi: sesi().state!);
      expect(ditolak.single.idOperasi, 'op-1');
      expect(await sisa(), 0);
    },
  );

  test('401 menjeda pengiriman sampai login ulang, data tetap ada', () async {
    klien.gangguan = () async => throw _galatServer(401);
    sesi().masukSebagai('a');
    await tambah('op-1');
    await tunggu();
    await sinkronkan();
    expect(klien.kiriman, hasLength(1));
    expect(keadaan().perluLogin, isTrue);
    expect(await sisa(), 1);

    // Login ulang saat offline: data yang sama masih ada di antrean.
    klien.gangguan = null;
    klien.terjangkau = false;
    sesi().masukSebagai('a', token: 'token-baru');
    await tunggu();
    expect(keadaan().perluLogin, isFalse);
    expect((await db().ambilAntreanMenunggu()).single.idOperasi, 'op-1');

    klien.terjangkau = true;
    await sinkronkan();
    expect(klien.idKiriman(1), ['op-1']);
    expect(klien.token.last, 'token-baru');
    expect(await sisa(), 0);
  });

  test('403 tidak menghapus atau menandai data, lalu dicoba lagi', () async {
    klien.gangguan = () async => throw _galatServer(403);
    sesi().masukSebagai('a');
    await tambah('op-1');
    final sebelum = await db().ambilAntreanMenunggu();
    await tunggu();
    expect(klien.kiriman, hasLength(1));
    expect(await db().ambilAntreanMenunggu(), sebelum);
    expect(keadaan().perluLogin, isFalse);
    expect(keadaan().kirimanGagal, isTrue);

    klien.gangguan = null;
    await sinkronkan();
    expect(klien.idKiriman(1), ['op-1']);
    expect(await sisa(), 0);
  });

  test('kiriman dipecah supaya tidak melewati 1 MB', () async {
    klien.terjangkau = false;
    sesi().masukSebagai('a');
    for (var i = 0; i < 3; i++) {
      await tambah('op-$i', data: jsonEncode({'catatan': 'a' * 400000}));
    }
    await tunggu();
    klien.terjangkau = true;
    await sinkronkan();

    expect(klien.idKiriman(0), ['op-0', 'op-1']);
    expect(klien.idKiriman(1), ['op-2']);
    for (final k in klien.kiriman) {
      final ukuran = utf8.encode(jsonEncode({'operasi': k})).length;
      expect(ukuran, lessThanOrEqualTo(batasUkuranSync));
    }
  });

  test('dua pemicu bersamaan hanya menghasilkan satu pengiriman', () async {
    final jeda = Completer<void>();
    klien.gangguan = () => jeda.future;
    sesi().masukSebagai('a');
    await tambah('op-1');
    await tunggu();
    expect(keadaan().mengirim, isTrue);
    await Future.wait([sinkronkan(), sinkronkan()]);
    jeda.complete();
    await tunggu();

    expect(klien.kiriman, hasLength(1));
    expect(await sisa(), 0);
  });

  test('Pengelola dan pengguna yang belum masuk tidak mengirim', () async {
    await sinkronkan();
    sesi().masukSebagai('p', peran: Peran.pengelola);
    await tambah('op-1');
    await tunggu();
    await sinkronkan();

    expect(klien.kiriman, isEmpty);
    expect(keadaan().serverTerjangkau, isNull);
  });

  test('ganti akun di tengah kirim: jawaban lama dibuang', () async {
    final jeda = Completer<void>();
    klien.gangguan = () => jeda.future;
    sesi().masukSebagai('a');
    await tambah('op-1');
    await tunggu();

    sesi().masukSebagai('b');
    // id_operasi sengaja sama: jawaban akun A tidak boleh mengubah data B.
    klien.terjangkau = false;
    await tambah('op-1');
    jeda.complete();
    await tunggu();
    expect(await sisa(), 1);
    expect(keadaan().terakhirSinkron, isNull);

    klien.terjangkau = true;
    await sinkronkan();
    expect(klien.token, ['token-a', 'token-b']);
  });

  test(
    'keluar di tengah kirim: jawaban dibuang, tidak ada kiriman lagi',
    () async {
      final jeda = Completer<void>();
      klien.gangguan = () => jeda.future;
      sesi().masukSebagai('a');
      await tambah('op-1');
      await tunggu();
      expect(keadaan().mengirim, isTrue);

      sesi().keluarTes();
      jeda.complete();
      await tunggu();
      await sinkronkan();

      expect(klien.kiriman, hasLength(1));
      expect(keadaan().mengirim, isFalse);
      expect(keadaan().terakhirSinkron, isNull);
    },
  );

  test('waktu sinkron terakhir tetap ada setelah aplikasi ditutup', () async {
    sesi().masukSebagai('a');
    await tambah('op-1');
    await tunggu();
    final waktu = keadaan().terakhirSinkron;
    expect(waktu, isNotNull);
    wadah.dispose();

    bukaAplikasi();
    sesi().masukSebagai('a');
    keadaan();
    await tunggu();
    expect(keadaan().terakhirSinkron, waktu);

    // Akun lain tidak melihat waktu akun sebelumnya.
    sesi().masukSebagai('b');
    keadaan();
    await tunggu();
    expect(keadaan().terakhirSinkron, isNull);
  });
}
