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
          hasil: ditolak.containsKey(o['id_operasi'])
              ? api.StatusOperasi.ditolak
              : api.StatusOperasi.diterima,
          kode: ditolak[o['id_operasi']],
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

api.GalatServer _galatServer(int status) =>
    api.GalatServer(status: status, kode: 'X', pesan: 'x');

void main() {
  late _KlienTiruan klien;
  late ProviderContainer wadah;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Tiap akun memakai database memori sendiri, jadi peringatannya tidak berlaku.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    FlutterSecureStorage.setMockInitialValues({});
    klien = _KlienTiruan();
  });

  _SesiTes sesi() => wadah.read(sesiProvider.notifier) as _SesiTes;
  DatabaseLokal db() => wadah.read(databaseLokalProvider);
  KeadaanPengirim keadaan() => wadah.read(pengirimAntreanProvider);
  Future<void> sinkronkan() =>
      wadah.read(pengirimAntreanProvider.notifier).sinkronkan();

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

  test('uji 5: 3 data saat offline terkirim setelah tersambung', () async {
    bukaAplikasi();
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
    bukaAplikasi();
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

    // Antrean sudah kosong: tidak ada kiriman lagi.
    await tester.pump(const Duration(minutes: 2));
    expect(klien.kiriman, hasLength(1));
    wadah.dispose();
  });

  for (final galat in [_putus, _galatServer(500)]) {
    test('uji 6: ${galat.runtimeType} di tengah kirim, tidak ada data hilang '
        'dan id_operasi tetap sama', () async {
      bukaAplikasi();
      klien.gangguan = () async => throw galat;
      sesi().masukSebagai('a');
      await tambah('op-1');
      await tunggu();
      expect(klien.kiriman, hasLength(1));
      expect(await sisa(), 1);
      expect(keadaan().perluLogin, isFalse);
      expect(keadaan().serverTerjangkau, galat is api.GalatServer);

      klien.gangguan = null;
      await sinkronkan();
      expect(klien.idKiriman(1), klien.idKiriman(0));
      expect(await sisa(), 0);
    });
  }

  test('uji 7: data ditolak dan turunannya tidak dikirim ulang', () async {
    bukaAplikasi();
    klien.ditolak['op-1'] = 'STOK_TIDAK_CUKUP';
    sesi().masukSebagai('a');
    await tambah('op-1', idLokal: 'biaya-1');
    await tunggu();
    await tambah('op-2', idLokal: 'biaya-1');
    await tunggu();
    await sinkronkan();

    expect(klien.kiriman, hasLength(1));
    final ditolak = await db().ambilAntreanDitolak();
    expect(ditolak.single.kodePenolakan, 'STOK_TIDAK_CUKUP');
    expect(await sisa(), 1);
  });

  test('pelayaran ditolak: checklist INDUK_DITOLAK tetap ada di HP dan '
      'tidak dikirim ulang', () async {
    bukaAplikasi();
    klien.terjangkau = false;
    sesi().masukSebagai('a');
    await db().bukaPelayaran(
      rencanaBerangkat: DateTime(2027, 1, 5),
      estimasiPulang: DateTime.utc(2027, 1, 20),
      waktuPerubahan: DateTime.utc(2027),
      sesi: Sesi(
        token: 't',
        peran: Peran.nelayan,
        idPengguna: 'a',
        namaLengkap: 'Sutrisno',
        idKapal: 'kapal-1',
        kedaluwarsa: DateTime.utc(2027, 1, 30),
      ),
    );
    await tunggu();
    final antrean = await db().ambilAntreanMenunggu();
    for (final o in antrean) {
      klien.ditolak[o.idOperasi] = o.entitas == EntitasSinkron.pelayaran
          ? 'PELAYARAN_AKTIF_ADA'
          : 'INDUK_DITOLAK';
    }
    klien.terjangkau = true;
    await sinkronkan();
    await sinkronkan();

    expect(klien.kiriman, hasLength(1));
    expect(klien.kiriman.single, hasLength(antrean.length));
    // Dibaca dari tabel: ambilAntreanDitolak tidak memuat INDUK_DITOLAK.
    final ditolak = await db().select(db().antreanSinkron).get();
    expect(ditolak, hasLength(antrean.length));
    expect(ditolak.map((o) => o.status).toSet(), {StatusSinkron.ditolak});
    expect(ditolak.last.kodePenolakan, 'INDUK_DITOLAK');
    expect(ditolak.last.data, antrean.last.data);
    expect(
      await db().select(db().checklist).get(),
      hasLength(antrean.length - 1),
    );
  });

  test('401 menjeda pengiriman sampai login ulang, data tetap ada', () async {
    bukaAplikasi();
    klien.gangguan = () async => throw _galatServer(401);
    sesi().masukSebagai('a');
    await tambah('op-1');
    await tunggu();
    await sinkronkan();
    expect(klien.kiriman, hasLength(1));
    expect(keadaan().perluLogin, isTrue);
    expect(await sisa(), 1);

    klien.gangguan = null;
    // Database memori baru, jadi yang diperiksa adalah jeda dan tokennya.
    sesi().masukSebagai('a', token: 'token-baru');
    await tunggu();
    await sinkronkan();
    expect(keadaan().perluLogin, isFalse);
    expect(klien.token.last, 'token-baru');
    expect(await sisa(), 0);
  });

  test('105 operasi dikirim 100 lalu 5, berurutan', () async {
    bukaAplikasi();
    klien.terjangkau = false;
    sesi().masukSebagai('a');
    for (var i = 0; i < 105; i++) {
      await tambah('op-$i');
    }
    await tunggu();
    klien.terjangkau = true;
    await sinkronkan();

    expect(klien.kiriman.map((k) => k.length), [100, 5]);
    expect(
      [...klien.idKiriman(0), ...klien.idKiriman(1)],
      [for (var i = 0; i < 105; i++) 'op-$i'],
    );
  });

  test('kiriman dipecah supaya tidak melewati 1 MB', () async {
    bukaAplikasi();
    klien.terjangkau = false;
    sesi().masukSebagai('a');
    for (var i = 0; i < 3; i++) {
      await tambah('op-$i', data: jsonEncode({'catatan': 'a' * 400000}));
    }
    await tunggu();
    klien.terjangkau = true;
    await sinkronkan();

    expect(klien.kiriman.map((k) => k.length), [2, 1]);
    for (final k in klien.kiriman) {
      final ukuran = utf8.encode(jsonEncode({'operasi': k})).length;
      expect(ukuran, lessThanOrEqualTo(batasUkuranSync));
    }
  });

  test('dua pemicu bersamaan hanya menghasilkan satu pengiriman', () async {
    bukaAplikasi();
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
    bukaAplikasi();
    await sinkronkan();
    sesi().masukSebagai('p', peran: Peran.pengelola);
    await tambah('op-1');
    await tunggu();
    await sinkronkan();

    expect(klien.kiriman, isEmpty);
    expect(keadaan().serverTerjangkau, isNull);
  });

  test(
    'ganti akun lalu keluar di tengah kirim: jawaban lama dibuang',
    () async {
      bukaAplikasi();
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

      sesi().keluarTes();
      await sinkronkan();
      expect(klien.kiriman, hasLength(2));
    },
  );

  test('waktu sinkron terakhir tetap ada setelah aplikasi ditutup', () async {
    bukaAplikasi();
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
