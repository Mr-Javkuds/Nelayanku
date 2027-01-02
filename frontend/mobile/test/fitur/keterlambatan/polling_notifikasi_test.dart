import 'dart:async';

import 'package:api_client/api_client.dart' as api;
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/klien_login_dummy.dart' show awalanTokenDummy;
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/keterlambatan/klien_notifikasi_dummy.dart';
import 'package:nelayanku/fitur/keterlambatan/polling_notifikasi.dart';

class _SesiTes extends SesiNotifier {
  @override
  Sesi? build() => null;

  void masukSebagai(String id, {Peran peran = Peran.pengelola, String? token}) {
    state = Sesi(
      token: token ?? 'token-$id',
      peran: peran,
      idPengguna: id,
      namaLengkap: 'Pengguna $id',
      kedaluwarsa: DateTime.utc(2028),
    );
  }

  void aturSesi(Sesi? sesi) => state = sesi;

  void keluarTes() => state = null;
}

class _KlienTiruan extends KlienNotifikasiDummy {
  final tokenDiterima = <String?>[];
  Future<List<api.Notifikasi>> Function(String? token)? saatDaftar;

  @override
  Future<List<api.Notifikasi>> daftar({String? token}) async {
    tokenDiterima.add(token);
    if (saatDaftar case final fn?) return fn(token);
    return const [];
  }
}

api.Notifikasi _notif(String idKasus, int ambang) => api.Notifikasi(
  idKasus: idKasus,
  idKapal: 'kpl-1',
  namaKapal: 'KM Sinar Laut Jaya',
  ambangHari: ambang,
  teks: 'Notifikasi $ambang hari',
  dikirimPada: DateTime.utc(2026, 12, 15, 5, 30),
);

Future<void> _beriKesempatan(WidgetTester tester) async {
  // Beri waktu rebuild Riverpod dan microtask polling selesai.
  await tester.pump();
  await tester.pump(Duration.zero);
  await tester.pump(Duration.zero);
}

void main() {
  late _KlienTiruan klien;
  late ProviderContainer wadah;

  _SesiTes sesi() => wadah.read(sesiProvider.notifier) as _SesiTes;
  KeadaanNotifikasi keadaan() => wadah.read(pollingNotifikasiProvider);

  void buka() {
    wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiTes.new),
        klienNotifikasiProvider.overrideWithValue(klien),
      ],
    );
    addTearDown(wadah.dispose);
    wadah.listen(pollingNotifikasiProvider, (_, _) {});
  }

  setUp(() {
    klien = _KlienTiruan();
    buka();
  });

  testWidgets('sesi null, nelayan, id kosong, dan token kosong tidak polling', (
    tester,
  ) async {
    await tester.pump(jedaPollingNotifikasi * 2);
    expect(klien.tokenDiterima, isEmpty);

    sesi().masukSebagai('nel-1', peran: Peran.nelayan);
    await _beriKesempatan(tester);
    await tester.pump(jedaPollingNotifikasi * 2);
    expect(klien.tokenDiterima, isEmpty);

    sesi().masukSebagai('');
    await _beriKesempatan(tester);
    await tester.pump(jedaPollingNotifikasi * 2);
    expect(klien.tokenDiterima, isEmpty);

    sesi().masukSebagai('pgl-1', token: '   ');
    await _beriKesempatan(tester);
    await tester.pump(jedaPollingNotifikasi * 2);
    expect(klien.tokenDiterima, isEmpty);
  });

  testWidgets('pengelola polling saat dibuka lalu tiap 1 menit', (
    tester,
  ) async {
    klien.saatDaftar = (_) async => [_notif('kasus-1', 30)];
    sesi().masukSebagai('pgl-1');
    await _beriKesempatan(tester);
    expect(klien.tokenDiterima, ['token-pgl-1']);
    expect(keadaan().daftar, hasLength(1));
    expect(keadaan().baru, hasLength(1));
    expect(keadaan().terakhirBerhasil, isNotNull);

    await tester.pump(const Duration(seconds: 59));
    expect(klien.tokenDiterima, hasLength(1));

    await tester.pump(const Duration(seconds: 1));
    await _beriKesempatan(tester);
    expect(klien.tokenDiterima, ['token-pgl-1', 'token-pgl-1']);

    // Saat aplikasi tidak aktif (inactive/hidden/paused/detached) tidak polling.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump(jedaPollingNotifikasi * 2);
    expect(klien.tokenDiterima, hasLength(2));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(jedaPollingNotifikasi * 2);
    expect(klien.tokenDiterima, hasLength(2));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _beriKesempatan(tester);
    expect(klien.tokenDiterima, hasLength(3));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.detached);
    await tester.pump(jedaPollingNotifikasi * 2);
    expect(klien.tokenDiterima, hasLength(3));
    wadah.dispose();
  });

  testWidgets('berhenti saat logout atau berubah ke nelayan', (tester) async {
    klien.saatDaftar = (_) async => [_notif('kasus-1', 14)];
    sesi().masukSebagai('pgl-1');
    await _beriKesempatan(tester);
    expect(klien.tokenDiterima, hasLength(1));
    expect(keadaan().daftar, hasLength(1));

    sesi().keluarTes();
    await _beriKesempatan(tester);
    expect(keadaan().daftar, isEmpty);
    await tester.pump(jedaPollingNotifikasi * 3);
    expect(klien.tokenDiterima, hasLength(1));

    sesi().masukSebagai('pgl-2');
    await _beriKesempatan(tester);
    expect(klien.tokenDiterima, hasLength(2));

    sesi().masukSebagai('nel-1', peran: Peran.nelayan);
    await _beriKesempatan(tester);
    expect(keadaan().daftar, isEmpty);
    await tester.pump(jedaPollingNotifikasi * 3);
    expect(klien.tokenDiterima, hasLength(2));
  });

  testWidgets('tidak memicu request paralel yang bertumpuk', (tester) async {
    final tahan = Completer<List<api.Notifikasi>>();
    klien.saatDaftar = (_) => tahan.future;
    sesi().masukSebagai('pgl-1');
    await _beriKesempatan(tester);
    expect(klien.tokenDiterima, hasLength(1));
    expect(keadaan().mengambil, isTrue);

    await tester.pump(jedaPollingNotifikasi);
    await wadah.read(pollingNotifikasiProvider.notifier).periksa();
    expect(klien.tokenDiterima, hasLength(1));

    tahan.complete([_notif('kasus-1', 14)]);
    await _beriKesempatan(tester);
    expect(keadaan().mengambil, isFalse);
    expect(keadaan().daftar, hasLength(1));
    wadah.dispose();
  });

  testWidgets('respons usang diabaikan saat logout dan ganti akun', (
    tester,
  ) async {
    final tahanA = Completer<List<api.Notifikasi>>();
    klien.saatDaftar = (token) async {
      if (token == 'token-pgl-a') return tahanA.future;
      return [_notif('kasus-b', 60)];
    };

    sesi().masukSebagai('pgl-a');
    await _beriKesempatan(tester);
    expect(klien.tokenDiterima, ['token-pgl-a']);

    sesi().keluarTes();
    await _beriKesempatan(tester);
    tahanA.complete([_notif('kasus-a', 30)]);
    await _beriKesempatan(tester);
    expect(keadaan().daftar, isEmpty);

    // Ganti akun saat request akun lama masih menunggu.
    final tahanLama = Completer<List<api.Notifikasi>>();
    klien.saatDaftar = (token) async {
      if (token == 'token-pgl-1') return tahanLama.future;
      return [_notif('kasus-2', 90)];
    };
    sesi().masukSebagai('pgl-1');
    await _beriKesempatan(tester);
    sesi().masukSebagai('pgl-2');
    await _beriKesempatan(tester);
    expect(keadaan().daftar.map((n) => n.idKasus), ['kasus-2']);

    tahanLama.complete([_notif('kasus-1', 14)]);
    await _beriKesempatan(tester);
    expect(keadaan().daftar.map((n) => n.idKasus), ['kasus-2']);
    expect(keadaan().mengambil, isFalse);
    wadah.dispose();
  });

  testWidgets('gagal jaringan dan 500 aman, 401 menghentikan polling', (
    tester,
  ) async {
    klien.saatDaftar = (_) async => [_notif('kasus-1', 14)];
    sesi().masukSebagai('pgl-1');
    await _beriKesempatan(tester);
    expect(keadaan().daftar, hasLength(1));

    klien.saatDaftar = (_) async => throw const api.GalatKomunikasi(
      jenis: api.JenisGalatKomunikasi.tidakTerjangkau,
      pesan: 'putus',
    );
    await tester.pump(jedaPollingNotifikasi);
    await _beriKesempatan(tester);
    expect(keadaan().gagalTerakhir, isTrue);
    expect(keadaan().perluLogin, isFalse);
    expect(keadaan().daftar, hasLength(1));

    klien.saatDaftar = (_) async => throw Exception('galat tak terduga');
    await tester.pump(jedaPollingNotifikasi);
    await _beriKesempatan(tester);
    expect(keadaan().gagalTerakhir, isTrue);

    klien.saatDaftar = (_) async =>
        throw api.GalatServer(status: 500, kode: 'ERR', pesan: 'err');
    await tester.pump(jedaPollingNotifikasi);
    await _beriKesempatan(tester);
    expect(keadaan().gagalTerakhir, isTrue);
    expect(keadaan().perluLogin, isFalse);

    final jumlahSebelum401 = klien.tokenDiterima.length;
    klien.saatDaftar = (_) async =>
        throw api.GalatServer(status: 401, kode: 'HABIS', pesan: 'habis');
    await tester.pump(jedaPollingNotifikasi);
    await _beriKesempatan(tester);
    expect(keadaan().perluLogin, isTrue);
    expect(keadaan().daftar, isEmpty);
    expect(keadaan().baru, isEmpty);
    expect(klien.tokenDiterima, hasLength(jumlahSebelum401 + 1));

    await tester.pump(jedaPollingNotifikasi * 3);
    await wadah.read(pollingNotifikasiProvider.notifier).periksa();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _beriKesempatan(tester);
    expect(klien.tokenDiterima, hasLength(jumlahSebelum401 + 1));
  });

  testWidgets('401 non-JSON menghentikan polling dan mengosongkan data', (
    tester,
  ) async {
    klien.saatDaftar = (_) async => [_notif('kasus-1', 14)];
    sesi().masukSebagai('pgl-1');
    await _beriKesempatan(tester);
    expect(keadaan().daftar, hasLength(1));
    expect(keadaan().baru, hasLength(1));

    klien.saatDaftar = (_) async => throw const api.GalatKomunikasi(
      jenis: api.JenisGalatKomunikasi.jawabanTidakSah,
      status: 401,
      pesan: 'Jawaban server tidak dapat dibaca.',
    );
    await tester.pump(jedaPollingNotifikasi);
    await _beriKesempatan(tester);
    expect(keadaan().perluLogin, isTrue);
    expect(keadaan().gagalTerakhir, isTrue);
    expect(keadaan().daftar, isEmpty);
    expect(keadaan().baru, isEmpty);
    expect(klien.tokenDiterima, hasLength(2));

    await tester.pump(jedaPollingNotifikasi * 3);
    await wadah.read(pollingNotifikasiProvider.notifier).periksa();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _beriKesempatan(tester);
    expect(klien.tokenDiterima, hasLength(2));
  });

  testWidgets('galat usang tidak menimpa state sesi baru', (tester) async {
    for (final galat in <Object>[
      api.GalatServer(status: 401, kode: 'HABIS', pesan: 'habis'),
      api.GalatServer(status: 500, kode: 'ERR', pesan: 'err'),
      Exception('tak terduga'),
    ]) {
      final tahan = Completer<List<api.Notifikasi>>();
      klien.saatDaftar = (token) async {
        if (token == 'token-lama') return tahan.future;
        return [_notif('kasus-baru', 30)];
      };
      sesi().masukSebagai('pgl-1', token: 'token-lama');
      await _beriKesempatan(tester);

      sesi().masukSebagai('pgl-2', token: 'token-baru');
      await _beriKesempatan(tester);
      expect(keadaan().daftar.map((n) => n.idKasus), ['kasus-baru']);

      tahan.completeError(galat);
      await _beriKesempatan(tester);
      expect(keadaan().perluLogin, isFalse);
      expect(keadaan().gagalTerakhir, isFalse);
      expect(keadaan().daftar.map((n) => n.idKasus), ['kasus-baru']);
      sesi().keluarTes();
      await _beriKesempatan(tester);
    }
  });

  testWidgets('sesiA -> null -> sesiA mengabaikan respons putaran lama', (
    tester,
  ) async {
    final sesiA = Sesi(
      token: 'token-a',
      peran: Peran.pengelola,
      idPengguna: 'pgl-a',
      namaLengkap: 'Pengelola A',
      kedaluwarsa: DateTime.utc(2028),
    );
    final tahanLama = Completer<List<api.Notifikasi>>();
    var panggilan = 0;
    klien.saatDaftar = (_) {
      panggilan++;
      if (panggilan == 1) return tahanLama.future;
      return Future.value([_notif('kasus-baru', 60)]);
    };

    sesi().aturSesi(sesiA);
    await _beriKesempatan(tester);
    sesi().keluarTes();
    await _beriKesempatan(tester);
    sesi().aturSesi(sesiA);
    await _beriKesempatan(tester);
    expect(keadaan().daftar.map((n) => n.idKasus), ['kasus-baru']);

    tahanLama.complete([_notif('kasus-lama', 14)]);
    await _beriKesempatan(tester);
    expect(keadaan().daftar.map((n) => n.idKasus), ['kasus-baru']);
    wadah.dispose();
  });

  testWidgets('dispose saat await tidak melempar galat', (tester) async {
    final tahan = Completer<List<api.Notifikasi>>();
    klien.saatDaftar = (_) => tahan.future;
    sesi().masukSebagai('pgl-1');
    await _beriKesempatan(tester);

    wadah.dispose();
    tahan.complete([_notif('kasus-1', 14)]);
    await _beriKesempatan(tester);

    // Selesai dengan galat setelah dispose juga tidak melempar galat.
    buka();
    final tahanGalat = Completer<List<api.Notifikasi>>();
    klien.saatDaftar = (_) => tahanGalat.future;
    sesi().masukSebagai('pgl-2');
    await _beriKesempatan(tester);

    wadah.dispose();
    tahanGalat.completeError(
      api.GalatServer(status: 401, kode: 'HABIS', pesan: 'habis'),
    );
    await _beriKesempatan(tester);
  });

  testWidgets('anti-duplikat memakai pasangan id_kasus dan ambang_hari', (
    tester,
  ) async {
    klien.saatDaftar = (_) async => [
      _notif('kasus-1', 30),
      _notif('kasus-1', 30),
      _notif('kasus-1', 14),
    ];
    sesi().masukSebagai('pgl-1');
    await _beriKesempatan(tester);
    expect(keadaan().baru.map((n) => n.kunci), ['kasus-1:30', 'kasus-1:14']);

    wadah
        .read(pollingNotifikasiProvider.notifier)
        .tandaiSudahDitampilkan(keadaan().baru);
    expect(keadaan().baru, isEmpty);

    klien.saatDaftar = (_) async => [
      _notif('kasus-1', 30),
      _notif('kasus-1', 14),
      _notif('kasus-1', 60),
    ];
    await tester.pump(jedaPollingNotifikasi);
    await _beriKesempatan(tester);
    expect(keadaan().baru.map((n) => n.kunci), ['kasus-1:60']);
    wadah.dispose();
  });

  test('klien dummy hanya mengizinkan token pengelola dummy', () async {
    const dummy = KlienNotifikasiDummy();
    final hasil = await dummy.daftar(
      token: '${awalanTokenDummy}dummy-pengelola',
    );
    expect(hasil.map((n) => n.ambangHari), [30, 14]);
    await expectLater(
      dummy.daftar(token: '${awalanTokenDummy}dummy-nelayan'),
      throwsA(isA<api.GalatServer>().having((g) => g.status, 'status', 401)),
    );
  });
}
