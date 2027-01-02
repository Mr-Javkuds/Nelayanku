import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/nelayan/halaman_nelayan.dart';
import 'package:ui_kit/ui_kit.dart';

class _SesiTes extends SesiNotifier {
  @override
  Sesi? build() => null;
  void masukSebagai(String id) => state = Sesi(
    token: 't',
    peran: Peran.nelayan,
    idPengguna: id,
    namaLengkap: 'Sutrisno',
    idKapal: 'k1',
    kedaluwarsa: DateTime.utc(2027, 1, 30),
  );
}

void main() {
  late ProviderContainer wadah;

  /// Membuka halaman Nelayan dengan database memori yang kosong untuk tiap akun.
  Future<void> buka(WidgetTester tester, String akun) async {
    wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiTes.new),
        pembukaDatabaseProvider.overrideWithValue(
          (id) => id == 'rusak'
              ? throw StateError('Database tidak bisa dibuka')
              : DatabaseConnection(
                  NativeDatabase.memory(),
                  closeStreamsSynchronously: true,
                ),
        ),
      ],
    );
    addTearDown(wadah.dispose);
    (wadah.read(sesiProvider.notifier) as _SesiTes).masukSebagai(akun);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: wadah,
        child: MaterialApp(
          home: HalamanNelayan(
            judul: 'Beranda',
            tabAktif: 0,
            onPilihTab: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tambah(
    String id, {
    String? idData,
    OperasiSinkron operasi = OperasiSinkron.buat,
  }) => wadah
      .read(databaseLokalProvider)
      .tambahAntreanSinkron(
        idOperasi: id,
        entitas: EntitasSinkron.biaya,
        operasi: operasi,
        idLokal: idData ?? id,
        waktuPerubahan: DateTime.utc(2027),
      );

  testWidgets('jumlah naik, turun setelah diterima server, hilang saat 0', (
    tester,
  ) async {
    await buka(tester, 'akun-a');
    expect(find.byType(LencanaSinkron), findsNothing);

    await tambah('op-1');
    await tambah('op-2');
    await tester.pumpAndSettle();
    expect(find.text('2 menunggu'), findsOneWidget);
    // Jarak ke tepi layar hanya dari BarAtas, tidak ditambah lagi.
    final tepiKanan = tester.getTopRight(find.byType(BarAtas)).dx;
    final lencana = tester.getTopRight(find.byType(LencanaSinkron)).dx;
    expect(tepiKanan - lencana, 16);

    await wadah.read(databaseLokalProvider).terapkanHasilSync(const [
      HasilSinkronOperasi.diterima('op-1'),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('1 menunggu'), findsOneWidget);

    await wadah.read(databaseLokalProvider).terapkanHasilSync(const [
      HasilSinkronOperasi.diterima('op-2'),
    ]);
    await tester.pumpAndSettle();
    expect(find.byType(LencanaSinkron), findsNothing);
  });

  testWidgets('data yang dicatat lalu diubah saat offline dihitung satu', (
    tester,
  ) async {
    await buka(tester, 'akun-a');
    await tambah('op-1', idData: 'biaya-1');
    await tambah('op-2', idData: 'biaya-1', operasi: OperasiSinkron.ubah);
    await tester.pumpAndSettle();

    expect(find.text('1 menunggu'), findsOneWidget);
  });

  testWidgets('turunan yang tertahan ikut dihitung', (tester) async {
    await buka(tester, 'akun-a');
    await tambah('op-1');
    await tambah('op-2');
    await wadah.read(databaseLokalProvider).terapkanHasilSync(const [
      HasilSinkronOperasi.diterima('op-1'),
      HasilSinkronOperasi.ditolak('op-2', kodePenolakan: 'INDUK_DITOLAK'),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('1 menunggu'), findsOneWidget);
  });

  testWidgets('ada data ditolak: lencana gagal sampai diperbaiki', (
    tester,
  ) async {
    await buka(tester, 'akun-a');
    await tambah('op-1');
    final db = wadah.read(databaseLokalProvider);
    await db.terapkanHasilSync(const [HasilSinkronOperasi.ditolak('op-1')]);
    await tester.pumpAndSettle();
    expect(find.text('Gagal sinkron'), findsOneWidget);

    // Data lain yang menunggu tidak menutupi kegagalannya.
    await tambah('op-lain');
    await tester.pumpAndSettle();
    expect(find.text('Gagal sinkron'), findsOneWidget);

    await db.perbaikiOperasiDitolak(
      idOperasiLama: 'op-1',
      idOperasiBaru: 'op-2',
      waktuPerubahan: DateTime.utc(2027),
      data: '{}',
    );
    await tester.pumpAndSettle();
    expect(find.text('Gagal sinkron'), findsNothing);
    expect(find.text('2 menunggu'), findsOneWidget);
  });

  testWidgets('hapus ditolak: lencana gagal sampai hapus dibatalkan', (
    tester,
  ) async {
    await buka(tester, 'akun-a');
    await tambah('op-1', operasi: OperasiSinkron.hapus);
    final db = wadah.read(databaseLokalProvider);
    await db.terapkanHasilSync(const [HasilSinkronOperasi.ditolak('op-1')]);
    await tester.pumpAndSettle();
    expect(find.text('Gagal sinkron'), findsOneWidget);

    expect(
      await db.batalkanHapus('op-1', sesi: wadah.read(sesiProvider)!),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(find.byType(LencanaSinkron), findsNothing);
  });

  testWidgets('akun lain tidak melihat jumlah akun sebelumnya', (tester) async {
    await buka(tester, 'akun-a');
    await tambah('op-1');
    await tester.pumpAndSettle();
    expect(find.text('1 menunggu'), findsOneWidget);

    (wadah.read(sesiProvider.notifier) as _SesiTes).masukSebagai('akun-b');
    // Diperiksa sejak bingkai pertama, saat jumlah akun baru belum terbaca.
    await tester.pump();
    expect(find.text('1 menunggu'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(LencanaSinkron), findsNothing);

    await tambah('op-1');
    await tambah('op-2');
    await tester.pumpAndSettle();
    expect(find.text('2 menunggu'), findsOneWidget);
  });

  testWidgets('jumlah gagal dibaca: lencana hilang, halaman tetap tampil', (
    tester,
  ) async {
    await buka(tester, 'akun-a');
    await tambah('op-1');
    await tester.pumpAndSettle();
    expect(find.byType(LencanaSinkron), findsOneWidget);

    (wadah.read(sesiProvider.notifier) as _SesiTes).masukSebagai('rusak');
    await tester.pumpAndSettle();

    expect(find.byType(LencanaSinkron), findsNothing);
    expect(find.text('Beranda'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
