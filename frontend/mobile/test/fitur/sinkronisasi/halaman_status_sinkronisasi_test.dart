import 'package:drift/drift.dart' show DatabaseConnection;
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
    kedaluwarsa: DateTime.utc(2027, 1, 30),
  );

  @override
  Future<void> keluar() async => keluarDipanggil++;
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

  Future<void> buka(WidgetTester tester, KeadaanPengirim keadaan) async {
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
            onUbah: (_) => null,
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
    final ditolak = await db.ambilAntreanDitolak();
    expect(ditolak.single.idOperasi, 'j-1');
    expect((await db.ambilAntreanMenunggu()).single.idLokal, 'p-1');
  });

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
}
