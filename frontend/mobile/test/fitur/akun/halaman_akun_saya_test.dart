import 'dart:async';

import 'package:api_client/api_client.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/koneksi_provider.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/akun/halaman_akun_saya.dart';
import 'package:ui_kit/ui_kit.dart';

class _SesiTetap extends SesiNotifier {
  _SesiTetap(this._awal, {this.gagalKeluar = false});
  final Sesi _awal;
  final bool gagalKeluar;

  @override
  Sesi? build() => _awal;

  @override
  Future<void> keluar({String? idPengguna, String? token}) async {
    if (gagalKeluar) throw Exception('gagal hapus');
    await super.keluar(idPengguna: idPengguna, token: token);
  }

  void ganti(Sesi? baru) => state = baru;
}

class _KlienAkunTiruan extends api.KlienLogin {
  _KlienAkunTiruan({this.galatSandi, this.tundaSandi, this.tundaUbah})
    : super(
        alamatServer: 'https://contoh.test',
        platform: api.PlatformLogin.android,
      );

  final api.GalatServer? galatSandi;
  final Completer<void>? tundaSandi;
  final Completer<void>? tundaUbah;
  int panggilUbah = 0;
  int panggilSandi = 0;
  String? namaDikirim;
  String? tokenDikirim;

  @override
  Future<api.AkunSaya> ubahAkunSaya({
    required String namaLengkap,
    String? token,
  }) async {
    panggilUbah++;
    namaDikirim = namaLengkap;
    tokenDikirim = token;
    if (tundaUbah != null) await tundaUbah!.future;
    return api.AkunSaya(
      idPengguna: 'pgl-1',
      namaPengguna: 'budi',
      namaLengkap: namaLengkap,
      peran: api.Peran.pengelola,
      kapal: null,
    );
  }

  @override
  Future<void> gantiSandi({
    required String sandiLama,
    required String sandiBaru,
    String? token,
  }) async {
    panggilSandi++;
    tokenDikirim = token;
    if (tundaSandi != null) await tundaSandi!.future;
    if (galatSandi != null) throw galatSandi!;
  }

  @override
  Future<void> logout({String? token}) async {}
}

Sesi _sesiNelayan() => Sesi(
  token: 'tkn-nly',
  peran: Peran.nelayan,
  idPengguna: 'nly-1',
  namaPengguna: 'sutrisno',
  namaLengkap: 'Sutrisno',
  idKapal: 'kpl-1',
  namaKapal: 'KM Jaya',
  kedaluwarsa: DateTime.utc(2028),
);

Sesi _sesiPengelola() => Sesi(
  token: 'tkn-pgl',
  peran: Peran.pengelola,
  idPengguna: 'pgl-1',
  namaPengguna: 'budi',
  namaLengkap: 'Budi Hartono',
  kedaluwarsa: DateTime.utc(2028),
);

Future<ProviderContainer> _pasang(
  WidgetTester tester, {
  required Sesi sesi,
  required _KlienAkunTiruan klien,
  bool terhubung = true,
  bool gagalKeluar = false,
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  final wadah = ProviderContainer(
    overrides: [
      sesiProvider.overrideWith(
        () => _SesiTetap(sesi, gagalKeluar: gagalKeluar),
      ),
      klienLoginProvider.overrideWithValue(klien),
      cekKoneksiProvider.overrideWithValue(() async => terhubung),
    ],
  );
  addTearDown(wadah.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: wadah,
      child: MaterialApp(
        theme: temaTerang(),
        home: HalamanAkunSaya(onKembali: () {}),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return wadah;
}

Future<void> _isiSandiDanKirim(
  WidgetTester tester,
  String lama,
  String baru,
  String konfirmasi,
) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), lama);
  await tester.enterText(fields.at(1), baru);
  await tester.enterText(fields.at(2), konfirmasi);
  final tombol = find.text('Ganti sandi');
  await tester.ensureVisible(tombol);
  await tester.tap(tombol);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('nelayan tampil offline dari sesi tanpa tombol ubah nama', (
    tester,
  ) async {
    final klien = _KlienAkunTiruan();
    await _pasang(tester, sesi: _sesiNelayan(), klien: klien, terhubung: false);

    expect(find.text('sutrisno'), findsOneWidget);
    expect(find.text('Sutrisno'), findsOneWidget);
    expect(find.text('KM Jaya'), findsOneWidget);
    expect(find.textContaining('Tidak ada koneksi'), findsOneWidget);
    expect(find.text('Ubah nama'), findsNothing);
    expect(klien.panggilUbah, 0);
  });

  testWidgets('pengelola bisa ubah nama lengkap saat online', (tester) async {
    final klien = _KlienAkunTiruan();
    await _pasang(tester, sesi: _sesiPengelola(), klien: klien);

    await tester.tap(find.text('Ubah nama'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Budi Baru');
    await tester.tap(find.text('Simpan nama'));
    await tester.pumpAndSettle();

    expect(klien.panggilUbah, 1);
    expect(klien.namaDikirim, 'Budi Baru');
    expect(klien.tokenDikirim, 'tkn-pgl');
    expect(find.text('Budi Baru'), findsOneWidget);
  });

  testWidgets('ganti sandi sukses memanggil keluar dan mengosongkan sesi', (
    tester,
  ) async {
    final klien = _KlienAkunTiruan();
    final wadah = await _pasang(tester, sesi: _sesiNelayan(), klien: klien);

    await _isiSandiDanKirim(tester, 'Lama1234', 'Baru12345', 'Baru12345');

    expect(klien.panggilSandi, 1);
    expect(klien.tokenDikirim, 'tkn-nly');
    expect(wadah.read(sesiProvider), isNull);
  });

  testWidgets('sandi lama salah tampil dari jawaban klien', (tester) async {
    final klien = _KlienAkunTiruan(
      galatSandi: api.GalatServer(
        status: 422,
        kode: 'SANDI_LAMA_SALAH',
        pesan: 'Kata sandi lama salah.',
        kolom: const {'sandi_lama': 'Kata sandi lama salah.'},
      ),
    );
    final wadah = await _pasang(tester, sesi: _sesiNelayan(), klien: klien);

    await _isiSandiDanKirim(tester, 'Salah', 'Baru12345', 'Baru12345');

    expect(find.text('Kata sandi lama salah.'), findsOneWidget);
    expect(wadah.read(sesiProvider), isNotNull);
  });

  testWidgets('sandi pendek tampil dari jawaban klien', (tester) async {
    final klien = _KlienAkunTiruan(
      galatSandi: api.GalatServer(
        status: 422,
        kode: 'ISIAN_TIDAK_SAH',
        pesan: 'Periksa kembali isian Anda.',
        kolom: const {'sandi_baru': 'Kata sandi minimal 8 karakter.'},
      ),
    );
    final wadah = await _pasang(tester, sesi: _sesiNelayan(), klien: klien);

    await _isiSandiDanKirim(tester, 'Lama1234', '1234', '1234');

    expect(find.text('Kata sandi minimal 8 karakter.'), findsOneWidget);
    expect(wadah.read(sesiProvider), isNotNull);
  });

  testWidgets('offline saat ganti sandi tampil pesan tanpa memanggil klien', (
    tester,
  ) async {
    final klien = _KlienAkunTiruan();
    final wadah = await _pasang(
      tester,
      sesi: _sesiNelayan(),
      klien: klien,
      terhubung: false,
    );

    await _isiSandiDanKirim(tester, 'Lama1234', 'Baru12345', 'Baru12345');

    expect(
      find.text('Perlu koneksi untuk mengganti kata sandi.'),
      findsOneWidget,
    );
    expect(klien.panggilSandi, 0);
    expect(wadah.read(sesiProvider), isNotNull);
  });

  testWidgets('ubah nama menyimpan nama baru ke sesiProvider dan penyimpanan', (
    tester,
  ) async {
    final klien = _KlienAkunTiruan();
    final wadah = await _pasang(tester, sesi: _sesiPengelola(), klien: klien);

    await tester.tap(find.text('Ubah nama'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Budi Simpan');
    await tester.tap(find.text('Simpan nama'));
    await tester.pumpAndSettle();

    expect(wadah.read(sesiProvider)?.namaLengkap, 'Budi Simpan');
    expect((await const PenyimpananSesi().baca())?.namaLengkap, 'Budi Simpan');
  });

  testWidgets('validasi kosong lokal menolak tanpa memanggil klien', (
    tester,
  ) async {
    final klien = _KlienAkunTiruan();
    await _pasang(tester, sesi: _sesiPengelola(), klien: klien);

    await tester.tap(find.text('Ubah nama'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '   ');
    await tester.tap(find.text('Simpan nama'));
    await tester.pumpAndSettle();
    expect(find.text('Nama lengkap wajib diisi.'), findsOneWidget);
    expect(klien.panggilUbah, 0);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    await _isiSandiDanKirim(tester, '', '', '');
    expect(find.text('Sandi lama wajib diisi.'), findsOneWidget);
    expect(find.text('Sandi baru wajib diisi.'), findsOneWidget);
    expect(klien.panggilSandi, 0);
  });

  testWidgets(
    'keluar tetap dipanggil saat layar ditutup dan galat hapus sesi terpisah',
    (tester) async {
      final tunda = Completer<void>();
      final klien = _KlienAkunTiruan(tundaSandi: tunda);
      final wadah = await _pasang(tester, sesi: _sesiNelayan(), klien: klien);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Lama1234');
      await tester.enterText(fields.at(1), 'Baru12345');
      await tester.enterText(fields.at(2), 'Baru12345');
      await tester.ensureVisible(find.text('Ganti sandi'));
      await tester.tap(find.text('Ganti sandi'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      tunda.complete();
      await tester.pumpAndSettle();
      expect(wadah.read(sesiProvider), isNull);

      final klien2 = _KlienAkunTiruan();
      await _pasang(
        tester,
        sesi: _sesiNelayan(),
        klien: klien2,
        gagalKeluar: true,
      );
      await _isiSandiDanKirim(tester, 'Lama1234', 'Baru12345', 'Baru12345');
      expect(find.textContaining('Gagal mengganti kata sandi'), findsNothing);
      expect(find.textContaining('Kata sandi sudah diganti.'), findsOneWidget);
    },
  );

  testWidgets('konfirmasi berbeda dan sandi 7 ditolak, sandi 8 diterima', (
    tester,
  ) async {
    final klien = _KlienAkunTiruan();
    final wadah = await _pasang(tester, sesi: _sesiNelayan(), klien: klien);
    expect(find.text('Lupa kata sandi? Hubungi Admin.'), findsOneWidget);

    await _isiSandiDanKirim(tester, 'Lama1234', 'Baru12345', 'Lain12345');
    expect(find.text('Konfirmasi sandi baru tidak sama.'), findsOneWidget);
    expect(klien.panggilSandi, 0);

    await _isiSandiDanKirim(tester, 'Lama1234', '1234567', '1234567');
    expect(find.text('Kata sandi minimal 8 karakter.'), findsOneWidget);
    expect(klien.panggilSandi, 0);

    await _isiSandiDanKirim(tester, 'Lama1234', '12345678', '12345678');
    expect(klien.panggilSandi, 1);
    expect(wadah.read(sesiProvider), isNull);
  });

  testWidgets(
    'tombol Coba lagi offline cek ulang koneksi hingga bisa ganti sandi',
    (tester) async {
      var online = false;
      final klien = _KlienAkunTiruan();
      FlutterSecureStorage.setMockInitialValues({});
      final wadah = ProviderContainer(
        overrides: [
          sesiProvider.overrideWith(() => _SesiTetap(_sesiNelayan())),
          klienLoginProvider.overrideWithValue(klien),
          cekKoneksiProvider.overrideWithValue(() async => online),
        ],
      );
      addTearDown(wadah.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: wadah,
          child: MaterialApp(
            theme: temaTerang(),
            home: HalamanAkunSaya(onKembali: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Coba lagi'), findsOneWidget);

      online = true;
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tidak ada koneksi.'), findsNothing);

      await _isiSandiDanKirim(tester, 'Lama1234', 'Baru12345', 'Baru12345');
      expect(klien.panggilSandi, 1);
      expect(wadah.read(sesiProvider), isNull);
    },
  );

  testWidgets('gantiSandi dan ubahNama saat !mounted tidak ganggu akun baru', (
    tester,
  ) async {
    final tundaSandi = Completer<void>();
    final klienSandi = _KlienAkunTiruan(tundaSandi: tundaSandi);
    final wadah1 = await _pasang(
      tester,
      sesi: _sesiNelayan(),
      klien: klienSandi,
    );
    final akunBaru = Sesi(
      token: 'tkn-baru',
      peran: Peran.nelayan,
      idPengguna: 'nly-2',
      namaLengkap: 'Akun Baru',
      idKapal: 'kpl-2',
      namaKapal: 'KM Baru',
      kedaluwarsa: DateTime.utc(2028),
    );
    final f1 = find.byType(TextField);
    await tester.enterText(f1.at(0), 'Lama1234');
    await tester.enterText(f1.at(1), 'Baru12345');
    await tester.enterText(f1.at(2), 'Baru12345');
    await tester.ensureVisible(find.text('Ganti sandi'));
    await tester.tap(find.text('Ganti sandi'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    (wadah1.read(sesiProvider.notifier) as _SesiTetap).ganti(akunBaru);
    tundaSandi.complete();
    await tester.pumpAndSettle();
    expect(wadah1.read(sesiProvider)?.idPengguna, 'nly-2');

    final tundaUbah = Completer<void>();
    final klienUbah = _KlienAkunTiruan(tundaUbah: tundaUbah);
    final wadah2 = await _pasang(
      tester,
      sesi: _sesiPengelola(),
      klien: klienUbah,
    );
    final pglBaru = Sesi(
      token: 'tkn-pgl-2',
      peran: Peran.pengelola,
      idPengguna: 'pgl-2',
      namaLengkap: 'Pengelola Baru',
      kedaluwarsa: DateTime.utc(2028),
    );
    await tester.tap(find.text('Ubah nama'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Nama Lama');
    await tester.tap(find.text('Simpan nama'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await const PenyimpananSesi().simpan(pglBaru);
    (wadah2.read(sesiProvider.notifier) as _SesiTetap).ganti(pglBaru);
    tundaUbah.complete();
    await tester.pumpAndSettle();
    expect(wadah2.read(sesiProvider)?.namaLengkap, 'Pengelola Baru');
    expect(
      (await const PenyimpananSesi().baca())?.namaLengkap,
      'Pengelola Baru',
    );
  });
}
