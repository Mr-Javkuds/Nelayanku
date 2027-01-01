import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:nelayanku/app/alamat_server.dart';
import 'package:nelayanku/app/koneksi_provider.dart';

class _ClientPantau extends http.BaseClient {
  _ClientPantau(this._kirim);

  final Future<http.StreamedResponse> Function(http.BaseRequest) _kirim;
  int jumlahTutup = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      _kirim(request);

  @override
  void close() {
    jumlahTutup++;
    super.close();
  }
}

http.StreamedResponse _jawabanJson(int status, Map<String, Object?> isi) =>
    http.StreamedResponse(
      Stream.value(utf8.encode(jsonEncode(isi))),
      status,
      headers: const {'content-type': 'application/json'},
    );

void main() {
  test('batasWaktuCekKoneksi berada di rentang 3 sampai 5 detik', () {
    expect(batasWaktuCekKoneksi.inSeconds, inInclusiveRange(3, 5));
  });

  test(
    'buatPemeriksaServer menutup http.Client saat cek selesai sukses',
    () async {
      late _ClientPantau client;
      Uri? alamatDiminta;
      final periksa = buatPemeriksaServer(
        bacaAlamat: () => 'https://api.example',
        buatClient: () => client = _ClientPantau((req) async {
          alamatDiminta = req.url;
          return _jawabanJson(200, {'status': 'ok'});
        }),
      );

      expect(await periksa(), isTrue);
      expect(alamatDiminta?.path, '/health');
      expect(client.jumlahTutup, 1);
    },
  );

  test(
    'buatPemeriksaServer tidak membuat client bila bacaAlamat gagal',
    () async {
      var jumlahBuat = 0;
      final periksa = buatPemeriksaServer(
        bacaAlamat: () => throw const FormatException('alamat tidak sah'),
        buatClient: () {
          jumlahBuat++;
          return _ClientPantau(
            (_) async => _jawabanJson(200, {'status': 'ok'}),
          );
        },
      );

      await expectLater(periksa(), throwsFormatException);
      expect(jumlahBuat, 0);
    },
  );

  test('buatPemeriksaServer mengembalikan false dan menutup client saat gagal atau timeout', () async {
    late _ClientPantau clientGagal;
    final periksaGagal = buatPemeriksaServer(
      bacaAlamat: () => 'https://api.example',
      buatClient: () => clientGagal = _ClientPantau(
        (_) => Future.error(http.ClientException('putus')),
      ),
    );
    expect(await periksaGagal(), isFalse);
    expect(clientGagal.jumlahTutup, 1);

    late _ClientPantau clientTimeout;
    final periksaTimeout = buatPemeriksaServer(
      bacaAlamat: () => 'https://api.example',
      batasWaktu: const Duration(milliseconds: 20),
      buatClient: () => clientTimeout = _ClientPantau(
        (_) => Completer<http.StreamedResponse>().future,
      ),
    );
    expect(await periksaTimeout(), isFalse);
    expect(clientTimeout.jumlahTutup, 1);
  });

  test(
    'client langsung ditutup saat provider autoDispose sebelum cek selesai',
    () async {
      final tunda = Completer<http.StreamedResponse>();
      late _ClientPantau client;
      final wadah = ProviderContainer(
        overrides: [
          cekKoneksiProvider.overrideWith(
            (ref) => buatPemeriksaServer(
              bacaAlamat: () => 'https://api.example',
              buatClient: () => client = _ClientPantau((_) => tunda.future),
              saatDibuang: ref.onDispose,
            ),
          ),
        ],
      );
      addTearDown(wadah.dispose);

      // Saat masih loading, adaKoneksiProvider menganggap terhubung.
      final langganan = wadah.listen(adaKoneksiProvider, (_, _) {});
      expect(langganan.read(), isTrue);
      expect(client.jumlahTutup, 0);

      // Menutup listener memicu autoDispose dan menutup http.Client.
      langganan.close();
      await Future<void>.delayed(Duration.zero);
      expect(client.jumlahTutup, 1);

      // Saat permintaan lama gagal setelah dispose, close() tidak dipanggil ulang.
      tunda.completeError(http.ClientException('dibatalkan'));
      await Future<void>.delayed(Duration.zero);
      expect(client.jumlahTutup, 1);
    },
  );

  test('adaKoneksiProvider autoDispose memeriksa ulang setelah dilepas dan menangani loading, offline, serta galat', () async {
    final tundaPertama = Completer<bool>();
    final tundaKetiga = Completer<bool>();
    var jumlahCek = 0;
    final wadah = ProviderContainer(
      overrides: [
        cekKoneksiProvider.overrideWithValue(() {
          jumlahCek++;
          return switch (jumlahCek) {
            1 => tundaPertama.future,
            2 => Future<bool>.value(true),
            _ => tundaKetiga.future,
          };
        }),
      ],
    );
    addTearDown(wadah.dispose);

    final sub1 = wadah.listen(adaKoneksiProvider, (_, _) {});
    expect(sub1.read(), isTrue);
    expect(jumlahCek, 1);

    // Setelah selesai dengan false, status menjadi offline.
    tundaPertama.complete(false);
    await Future<void>.delayed(Duration.zero);
    expect(sub1.read(), isFalse);

    // Melepas semua pendengar membuang adaKoneksiProvider beserta statusnya.
    sub1.close();
    await Future<void>.delayed(Duration.zero);

    // Mendengarkan lagi memicu pemeriksaan baru, bukan memakai hasil lama.
    final sub2 = wadah.listen(adaKoneksiProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    expect(jumlahCek, 2);
    expect(sub2.read(), isTrue);
    sub2.close();
    await Future<void>.delayed(Duration.zero);

    // Saat pemeriksaan gagal dengan galat, status berubah dari loading (true) ke offline (false).
    final sub3 = wadah.listen(adaKoneksiProvider, (_, _) {});
    expect(sub3.read(), isTrue);
    tundaKetiga.completeError(StateError('gagal cek'));
    await Future<void>.delayed(Duration.zero);
    expect(sub3.read(), isFalse);
    sub3.close();
  });

  test('jalur bacaAlamatServer menolak HTTP cleartext di luar dev/demo tanpa membuat client', () async {
    for (final flavor in ['staging', 'prod', null]) {
      var jumlahClient = 0;
      final pemeriksa = pilihPemeriksaKoneksi(
        flavor,
        false,
        'http://api.example',
        buatPemeriksaServer(
          bacaAlamat: () => periksaAlamatServer(
            'http://api.example',
            flavor: flavor,
          ).toString(),
          buatClient: () {
            jumlahClient++;
            return _ClientPantau(
              (_) async => _jawabanJson(200, {'status': 'ok'}),
            );
          },
        ),
      );
      final wadah = ProviderContainer(
        overrides: [cekKoneksiProvider.overrideWithValue(pemeriksa)],
      );
      addTearDown(wadah.dispose);
      final sub = wadah.listen(adaKoneksiProvider, (_, _) {});
      addTearDown(sub.close);

      await expectLater(
        wadah.read(statusKoneksiProvider.future),
        throwsA(
          isFormatException.having(
            (e) => e.message,
            'pesan',
            contains('wajib https'),
          ),
        ),
      );
      expect(jumlahClient, 0);
      expect(sub.read(), isFalse);
    }

    // Jalur langsung bacaAlamatServer() juga menolak sebelum membuat client.
    var jumlahLangsung = 0;
    final periksaLangsung = buatPemeriksaServer(
      bacaAlamat: () => bacaAlamatServer().toString(),
      buatClient: () {
        jumlahLangsung++;
        return _ClientPantau((_) async => _jawabanJson(200, {'status': 'ok'}));
      },
    );
    await expectLater(periksaLangsung(), throwsFormatException);
    expect(jumlahLangsung, 0);
  });
}
