import 'dart:io';

import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/pengirim_antrean.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/sinkronisasi/halaman_status_sinkronisasi.dart';
import 'package:ui_kit/ui_kit.dart';

class _SesiTes extends SesiNotifier {
  int keluarDipanggil = 0;

  @override
  Sesi? build() => Sesi(
    token: 't',
    peran: Peran.nelayan,
    idPengguna: 'a',
    namaLengkap: 'Sutrisno',
    idKapal: 'k1',
    kedaluwarsa: DateTime.utc(2027, 1, 30),
  );

  @override
  Future<void> keluar() async => keluarDipanggil++;

  void ganti(String idPengguna) => state = Sesi(
    token: 't-$idPengguna',
    peran: Peran.nelayan,
    idPengguna: idPengguna,
    namaLengkap: 'Nelayan $idPengguna',
    idKapal: 'k1',
    kedaluwarsa: DateTime.utc(2027, 1, 30),
  );

  void kosongkan() => state = null;
}

/// Pengirim dengan keadaan tetap yang hanya mencatat tekanan tombol.
class _PengirimTes extends PengirimAntrean {
  _PengirimTes(this.awal);

  final KeadaanPengirim awal;
  final tekanan = <bool>[];

  @override
  KeadaanPengirim build() => awal;

  @override
  Future<void> sinkronkan({bool ulangTurunan = false}) async =>
      tekanan.add(ulangTurunan);
}

const _semuaTerkirim = 'Semua data sudah terkirim.';

void main() {
  late DatabaseLokal db;
  late _PengirimTes pengirim;
  late _SesiTes sesi;

  setUp(() {
    db = DatabaseLokal(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
  });

  Future<void> tambah(String id, EntitasSinkron entitas, {String? kode}) async {
    await db.tambahAntreanSinkron(
      idOperasi: id,
      entitas: entitas,
      operasi: OperasiSinkron.buat,
      idLokal: id,
      waktuPerubahan: DateTime.utc(2027),
    );
    if (kode == null) return;
    await db.ubahStatusAntrean(
      idOperasi: id,
      status: StatusSinkron.ditolak,
      kodePenolakan: kode,
      pesanPenolakan: 'Pesan $kode',
    );
  }

  Future<void> buka(
    WidgetTester tester,
    KeadaanPengirim keadaan, {
    VoidCallback? Function(ItemAntreanSinkron)? onUbah,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sesiProvider.overrideWith(() => sesi = _SesiTes()),
          databaseLokalProvider.overrideWithValue(db),
          pengirimAntreanProvider.overrideWith(
            () => pengirim = _PengirimTes(keadaan),
          ),
        ],
        child: MaterialApp(
          home: HalamanStatusSinkronisasi(
            onPilihTab: (_) {},
            onUbah: onUbah ?? (_) => null,
          ),
        ),
      ),
    );
    // Bukan pumpAndSettle: tombol yang sedang memuat beranimasi terus.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
  }

  Future<List<bool>> tekan(WidgetTester tester) async {
    await tester.tap(find.byType(Tombol));
    await tester.pump();
    return pengirim.tekanan;
  }

  testWidgets('data menunggu dihitung per jenis dan tombol mengirim', (
    tester,
  ) async {
    await tambah('t-1', EntitasSinkron.tangkapan);
    await tambah('t-2', EntitasSinkron.tangkapan);
    await tambah('i-1', EntitasSinkron.jenisIkan);
    final waktu = DateTime(2026, 12, 21, 7, 45);
    await buka(tester, KeadaanPengirim(terakhirSinkron: waktu.toUtc()));

    expect(find.text('Sinkron terakhir: 21 Des 2026, 07.45'), findsOneWidget);
    expect(find.text('Data terkirim otomatis saat tersambung'), findsOneWidget);
    BarisDaftar baris(String judul) =>
        tester.widget(find.widgetWithText(BarisDaftar, judul));
    expect(baris('Tangkapan').nilai, '2');
    expect(baris('Jenis ikan').nilai, '1');
    expect(find.text(_semuaTerkirim), findsNothing);
    expect(tester.widget<MenuBawah>(find.byType(MenuBawah)).aktif, 4);
    expect(await tekan(tester), [true]);
  });

  testWidgets('semua terkirim', (tester) async {
    await buka(tester, const KeadaanPengirim(serverTerjangkau: true));
    expect(find.text(_semuaTerkirim), findsOneWidget);
    expect(find.text('Belum pernah sinkron'), findsOneWidget);
    expect(find.text('Data menunggu'), findsNothing);
  });

  for (final (nama, keadaan, pesan) in const [
    (
      'tidak ada sinyal',
      KeadaanPengirim(serverTerjangkau: false),
      'Tidak ada sinyal',
    ),
    ('sedang sinkron', KeadaanPengirim(mengirim: true), 'Sedang mengirim data'),
    ('sesi habis', KeadaanPengirim(perluLogin: true), 'Login lagi'),
  ]) {
    testWidgets('$nama: pesan tampil dan tombol mati', (tester) async {
      await tambah('t-1', EntitasSinkron.tangkapan);
      await buka(tester, keadaan);
      expect(find.text(pesan), findsOneWidget);
      expect(await tekan(tester), isEmpty);
    });
  }

  testWidgets('sesi habis: "Login lagi" keluar tanpa menghapus antrean', (
    tester,
  ) async {
    await tambah('t-1', EntitasSinkron.tangkapan);
    await buka(tester, const KeadaanPengirim(perluLogin: true));
    await tester.tap(find.text('Login lagi'));
    expect(sesi.keluarDipanggil, 1);
    expect(await db.ambilAntreanMenunggu(), hasLength(1));
  });

  testWidgets('kiriman gagal diberi tanda dan tombol tetap aktif', (
    tester,
  ) async {
    await tambah('t-1', EntitasSinkron.tangkapan);
    await buka(tester, const KeadaanPengirim(kirimanGagal: true));
    expect(find.textContaining('Server belum dapat menerima'), findsOneWidget);
    expect(await tekan(tester), [true]);
  });

  testWidgets('data ditolak tampil dengan pesan server, turunannya tidak', (
    tester,
  ) async {
    await tambah('p-1', EntitasSinkron.penjualan, kode: 'STOK_TIDAK_CUKUP');
    await tambah('b-1', EntitasSinkron.biaya, kode: 'INDUK_DITOLAK');
    await buka(tester, const KeadaanPengirim(serverTerjangkau: true));
    expect(find.text('Perlu diperbaiki'), findsOneWidget);
    expect(find.text('Pesan STOK_TIDAK_CUKUP'), findsOneWidget);
    expect(find.text('Pesan INDUK_DITOLAK'), findsNothing);
    expect(find.text(_semuaTerkirim), findsNothing);
  });

  testWidgets('tombol hanya ada di "hapus" dan pelayaran yang ditolak', (
    tester,
  ) async {
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p-1',
            idKapal: 'k1',
            status: 'Persiapan',
            tglRencanaBerangkat: '2026-12-20',
            estimasiPulang: DateTime.utc(2027),
          ),
        );
    await tambah('p-1', EntitasSinkron.pelayaran, kode: 'PELAYARAN_AKTIF_ADA');
    await tambah('j-1', EntitasSinkron.penjualan, kode: 'STOK_TIDAK_CUKUP');
    await db.tambahAntreanSinkron(
      idOperasi: 'h-1',
      entitas: EntitasSinkron.perbekalan,
      operasi: OperasiSinkron.hapus,
      idLokal: 'h-1',
      waktuPerubahan: DateTime.utc(2027),
    );
    await db.ubahStatusAntrean(
      idOperasi: 'h-1',
      status: StatusSinkron.ditolak,
      pesanPenolakan: 'Masih dipakai.',
    );
    await buka(tester, const KeadaanPengirim(serverTerjangkau: true));
    expect(find.text('Masih dipakai.'), findsOneWidget);

    for (final label in ['Batalkan hapus', 'Kirim ulang']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text(label), findsNothing);
    }
    final ditolak = await db.ambilAntreanDitolak(sesi: sesi.state!);
    expect(ditolak.single.idOperasi, 'j-1');
    expect((await db.ambilAntreanMenunggu()).single.idLokal, 'p-1');
  });

  Future<void> tambahBiayaDitolak(DatabaseLokal target) async {
    await target
        .into(target.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p1',
            idKapal: 'k1',
            status: 'Selesai',
            tglRencanaBerangkat: '2026-12-20',
            waktuBerangkat: Value(DateTime.utc(2026, 12, 20)),
            estimasiPulang: DateTime.utc(2027),
          ),
        );
    await target.tambahAntreanSinkron(
      idOperasi: 'b-1',
      entitas: EntitasSinkron.biaya,
      operasi: OperasiSinkron.buat,
      idLokal: 'b-1',
      waktuPerubahan: DateTime.utc(2027),
      data: '{"id_lokal_pelayaran":"p1","tanggal":"2026-12-21","jumlah":50000}',
    );
    await target
        .into(target.biaya)
        .insert(
          BiayaCompanion.insert(
            idLokal: 'b-1',
            idLokalPelayaran: const Value('p1'),
            kategori: 'Pelabuhan',
            tanggal: '2026-12-21',
            jumlah: 50000,
          ),
        );
    await target.terapkanHasilSync(const [HasilSinkronOperasi.ditolak('b-1')]);
  }

  testWidgets('"Buang data ini" bertanya dulu, lalu menghapus barisnya', (
    tester,
  ) async {
    await tambahBiayaDitolak(db);
    // Penjualannya tidak ada di HP, jadi membatalkan hapusnya pasti gagal.
    await db.tambahAntreanSinkron(
      idOperasi: 'h-1',
      entitas: EntitasSinkron.penjualan,
      operasi: OperasiSinkron.hapus,
      idLokal: 'h-1',
      waktuPerubahan: DateTime.utc(2027),
    );
    await db.terapkanHasilSync(const [HasilSinkronOperasi.ditolak('h-1')]);
    var diubah = 0;
    await buka(
      tester,
      const KeadaanPengirim(serverTerjangkau: true),
      onUbah: (_) =>
          () => diubah++,
    );

    expect(
      tester
          .widget<BarisDaftar>(find.widgetWithText(BarisDaftar, 'Biaya'))
          .onTekan,
      isNull,
    );
    await tester.tap(find.text('Biaya'));
    await tester.pump();
    expect(diubah, 0);

    Future<void> pilih(String jawaban) async {
      await tester.tap(find.text('Buang data ini'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Biaya (21 Des 2026, Rp50.000)'),
        findsOneWidget,
      );
      expect(find.textContaining('tidak bisa dibatalkan'), findsOneWidget);
      await tester.tap(find.text(jawaban));
      await tester.pumpAndSettle();
    }

    await pilih('Kembali');
    expect(await db.ambilAntreanDitolak(sesi: sesi.state!), hasLength(2));
    await pilih('Buang');
    expect(find.text('Buang data ini'), findsNothing);
    expect(await db.select(db.biaya).get(), isEmpty);
    expect(
      (await db.ambilAntreanDitolak(sesi: sesi.state!)).single.idOperasi,
      'h-1',
    );

    await tester.tap(find.text('Batalkan hapus'));
    await tester.pump();
    expect(find.textContaining('Terjadi gangguan'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  Future<({ProviderContainer wadah, VoidCallback tutup})> bukaPerAkun(
    WidgetTester tester,
  ) async {
    final peringatanAwal = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = peringatanAwal;
    });

    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    File berkas(String id) =>
        File('${dir.path}/${namaBerkasDatabase(id)}.sqlite');

    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(() => sesi = _SesiTes()),
        pembukaDatabaseProvider.overrideWithValue(
          (id) => DatabaseConnection(
            NativeDatabase(berkas(id)),
            closeStreamsSynchronously: true,
          ),
        ),
        pengirimAntreanProvider.overrideWith(
          () => _PengirimTes(const KeadaanPengirim(serverTerjangkau: true)),
        ),
      ],
    );
    var ditutup = false;
    void tutup() {
      if (!ditutup) {
        ditutup = true;
        wadah.dispose();
      }
    }

    addTearDown(tutup);

    await tambahBiayaDitolak(wadah.read(databaseLokalProvider));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: wadah,
        child: MaterialApp(
          home: HalamanStatusSinkronisasi(
            onPilihTab: (_) {},
            onUbah: (_) => null,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    return (wadah: wadah, tutup: tutup);
  }

  testWidgets(
    'akun berganti saat dialog "Buang data ini" terbuka: kedua akun aman',
    (tester) async {
      final (:wadah, :tutup) = await bukaPerAkun(tester);

      await tester.tap(find.text('Buang data ini'));
      await tester.pumpAndSettle();

      sesi.ganti('b');
      final dbB = wadah.read(databaseLokalProvider);
      await tambahBiayaDitolak(dbB);
      await tester.pump();

      await tester.tap(find.text('Buang'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Terjadi gangguan'), findsNothing);
      expect(await dbB.select(dbB.biaya).get(), hasLength(1));
      expect(await dbB.ambilAntreanDitolak(sesi: sesi.state!), hasLength(1));

      sesi.ganti('a');
      final dbA = wadah.read(databaseLokalProvider);
      expect(await dbA.select(dbA.biaya).get(), hasLength(1));
      expect(await dbA.ambilAntreanDitolak(sesi: sesi.state!), hasLength(1));

      await tester.pumpWidget(const SizedBox());
      tutup();
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets(
    'keluar saat dialog "Buang data ini" terbuka: data akun awal tetap utuh',
    (tester) async {
      final (:wadah, :tutup) = await bukaPerAkun(tester);

      await tester.tap(find.text('Buang data ini'));
      await tester.pumpAndSettle();

      sesi.kosongkan();
      await tester.pump();

      await tester.tap(find.text('Buang'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Terjadi gangguan'), findsNothing);

      sesi.ganti('a');
      final dbA = wadah.read(databaseLokalProvider);
      expect(await dbA.select(dbA.biaya).get(), hasLength(1));
      expect(await dbA.ambilAntreanDitolak(sesi: sesi.state!), hasLength(1));

      await tester.pumpWidget(const SizedBox());
      tutup();
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('hanya turunan tersisa: dihitung menunggu dan tombol aktif', (
    tester,
  ) async {
    await tambah('b-1', EntitasSinkron.biaya, kode: 'INDUK_DITOLAK');
    await buka(tester, const KeadaanPengirim(serverTerjangkau: true));
    expect(find.text('Data menunggu'), findsOneWidget);
    expect(find.text('Perlu diperbaiki'), findsNothing);
    expect(find.text(_semuaTerkirim), findsNothing);
    expect(await tekan(tester), [true]);
  });

  testWidgets('dialog "Buang data ini" aman saat payload JSON rusak', (
    tester,
  ) async {
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p1',
            idKapal: 'k1',
            status: 'Selesai',
            tglRencanaBerangkat: '2026-12-20',
            waktuBerangkat: Value(DateTime.utc(2026, 12, 20)),
            estimasiPulang: DateTime.utc(2027),
          ),
        );
    await db
        .into(db.biaya)
        .insert(
          BiayaCompanion.insert(
            idLokal: 'b-rusak',
            idLokalPelayaran: const Value('p1'),
            kategori: 'Pelabuhan',
            tanggal: '2026-12-21',
            jumlah: 50000,
          ),
        );
    await db.tambahAntreanSinkron(
      idOperasi: 'op-rusak',
      entitas: EntitasSinkron.biaya,
      operasi: OperasiSinkron.buat,
      idLokal: 'b-rusak',
      waktuPerubahan: DateTime.utc(2027),
      data: '{json rusak',
    );
    await db.terapkanHasilSync(const [HasilSinkronOperasi.ditolak('op-rusak')]);
    await buka(tester, const KeadaanPengirim(serverTerjangkau: true));

    await tester.tap(find.text('Buang data ini'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Biaya akan dihapus dari HP'), findsOneWidget);
    await tester.tap(find.text('Buang'));
    await tester.pumpAndSettle();
    expect(await db.select(db.biaya).get(), isEmpty);
    expect(await db.ambilAntreanDitolak(sesi: sesi.state!), isEmpty);
  });
}
