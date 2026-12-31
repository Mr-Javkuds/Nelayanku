import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/pelayaran/halaman_buka_pelayaran.dart';
import 'package:nelayanku/fitur/pelayaran/halaman_pelayaran.dart';
import 'package:ui_kit/ui_kit.dart';

Sesi _sesi(String nomor) => Sesi(
  token: 'token',
  peran: Peran.nelayan,
  idPengguna: 'pengguna-$nomor',
  namaLengkap: 'Sutrisno',
  idKapal: 'kapal-$nomor',
  kedaluwarsa: DateTime.utc(2028),
);

class _SesiPalsu extends SesiNotifier {
  @override
  Sesi? build() => _sesi('1');

  void ganti(Sesi sesi) => state = sesi;
}

final _tombolBuka = find.byType(FloatingActionButton);
final _tombolSimpan = find.widgetWithText(Tombol, 'Buka pelayaran');
const _gangguan = 'Terjadi gangguan. Coba lagi nanti.';

void main() {
  late DatabaseLokal db;

  setUp(() {
    // Tes ganti akun membuka dua database, masing-masing di memori sendiri.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<Penolakan?> buka() => db.bukaPelayaran(
    rencanaBerangkat: DateTime(2027, 1, 5),
    estimasiPulang: DateTime(2027, 6, 30, 12).toUtc(),
    waktuPerubahan: DateTime.utc(2027),
    sesi: _sesi('1'),
  );

  Future<void> ubah(StatusPelayaran ke, {DateTime? waktu}) async =>
      db.ubahStatusPelayaran(
        idLokalPelayaran: (await db.select(db.pelayaran).get()).last.idLokal,
        statusBaru: ke,
        itemBelumSiap: 0,
        waktuPerubahan: DateTime.utc(2027),
        sesi: _sesi('1'),
        waktu: waktu,
        alasan: 'cuaca buruk',
      );

  /// Menghapus tabelnya supaya baca dan simpan benar-benar gagal.
  Future<void> rusakkan() => db.customStatement('DROP TABLE pelayaran');

  /// Membuka daftar. Tombol "Buka pelayaran" membuka formulir di atasnya.
  Future<ProviderContainer> tampilkan(
    WidgetTester tester, {
    Future<void> Function()? isi,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiPalsu.new),
        pembukaDatabaseProvider.overrideWithValue(
          (_) => NativeDatabase.memory(),
        ),
      ],
    );
    db = wadah.read(databaseLokalProvider);
    await isi?.call();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: wadah,
        child: MaterialApp(
          theme: temaTerang(),
          home: Builder(
            builder: (context) => HalamanPelayaran(
              onPilihTab: (_) {},
              onBukaPelayaran: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => HalamanBukaPelayaran(
                    onKembali: () => Navigator.pop(context),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return wadah;
  }

  /// Menutup layar dan database, supaya tidak ada timer drift yang tersisa.
  Future<void> tutup(WidgetTester tester, ProviderContainer wadah) async {
    await tester.pumpWidget(const SizedBox());
    wadah.dispose();
    await tester.pump(const Duration(seconds: 1));
  }

  /// Mengisi kedua tanggal langsung lewat kolomnya, tanpa membuka kalender.
  Future<void> isiFormulir(
    WidgetTester tester,
    DateTime estimasi, {
    String catatan = 'Bawa es tambahan',
  }) async {
    await tester.tap(_tombolBuka);
    await tester.pumpAndSettle();
    final kolom = tester.widgetList<IsianTanggal>(find.byType(IsianTanggal));
    kolom.first.onPilih(DateTime(2027, 1, 5));
    kolom.last.onPilih(estimasi);
    await tester.enterText(find.byType(TextField), catatan);
    await tester.pump();
  }

  testWidgets('daftar kosong menawarkan buka pelayaran', (tester) async {
    final wadah = await tampilkan(tester);
    expect(find.text('Belum ada pelayaran'), findsOneWidget);
    expect(_tombolBuka, findsOneWidget);
    await tutup(tester, wadah);
  });

  testWidgets('daftar terisi, tombol hilang saat ada yang aktif', (
    tester,
  ) async {
    final wadah = await tampilkan(
      tester,
      isi: () async {
        await buka();
        await ubah(StatusPelayaran.dibatalkan);
        await buka();
        await ubah(StatusPelayaran.berlayar, waktu: DateTime(2027, 1, 5, 5));
        await ubah(StatusPelayaran.selesai, waktu: DateTime(2027, 6, 29, 10));
        await buka();
      },
    );
    for (final status in ['Persiapan', 'Selesai', 'Dibatalkan']) {
      expect(find.text(status), findsOneWidget);
    }
    expect(find.text('hanya-baca'), findsNWidgets(2));
    expect(find.text('Pelayaran baru (belum sinkron)'), findsNWidgets(3));
    expect(find.text('Rencana berangkat: 5 Jan 2027'), findsNWidgets(3));
    expect(find.text('Estimasi pulang: 30 Jun 2027, 12.00'), findsNWidgets(3));
    expect(
      find.text('Waktu pulang aktual: 29 Jun 2027, 10.00'),
      findsOneWidget,
    );
    expect(_tombolBuka, findsNothing);
    await tutup(tester, wadah);
  });

  testWidgets('tombol tersembunyi saat Berlayar', (tester) async {
    final wadah = await tampilkan(
      tester,
      isi: () async {
        await buka();
        await ubah(StatusPelayaran.berlayar, waktu: DateTime(2027, 1, 5, 5));
      },
    );
    expect(find.text('Berlayar'), findsOneWidget);
    expect(find.text('hanya-baca'), findsNothing);
    expect(_tombolBuka, findsNothing);
    await tutup(tester, wadah);
  });

  testWidgets('database gagal dibaca langsung menampilkan coba lagi', (
    tester,
  ) async {
    final wadah = await tampilkan(tester, isi: rusakkan);
    expect(find.text(_gangguan), findsOneWidget);
    expect(find.byType(KeadaanMemuat), findsNothing);
    expect(_tombolBuka, findsNothing);

    await db.createMigrator().createTable(db.pelayaran);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pelayaran'), findsOneWidget);
    await tutup(tester, wadah);
  });

  testWidgets('simpan berhasil walau tombol ditekan dua kali', (tester) async {
    final wadah = await tampilkan(tester);
    await isiFormulir(tester, DateTime(2027, 6, 30, 12));
    await tester.tap(_tombolSimpan);
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();

    expect(find.text('Tersimpan di HP · menunggu sinkron'), findsOneWidget);
    expect(find.byType(HalamanBukaPelayaran), findsNothing);
    expect(find.text('Persiapan'), findsOneWidget);
    expect(_tombolBuka, findsNothing);
    final baris = await db.select(db.pelayaran).getSingle();
    expect(baris.tglRencanaBerangkat, '2027-01-05');
    expect(baris.estimasiPulang, DateTime(2027, 6, 30, 12).toUtc());
    expect(baris.catatan, 'Bawa es tambahan');
    await tutup(tester, wadah);
  });

  testWidgets('estimasi sehari dengan rencana dan catatan berisi spasi', (
    tester,
  ) async {
    final wadah = await tampilkan(tester);
    await isiFormulir(tester, DateTime(2027, 1, 5, 12), catatan: '   ');
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(find.byType(HalamanBukaPelayaran), findsNothing);
    final baris = await db.select(db.pelayaran).getSingle();
    expect(baris.estimasiPulang, DateTime(2027, 1, 5, 12).toUtc());
    expect(baris.catatan, isNull);
    await tutup(tester, wadah);
  });

  testWidgets('galat database saat simpan tidak menghapus isian', (
    tester,
  ) async {
    final wadah = await tampilkan(tester);
    await isiFormulir(tester, DateTime(2027, 6, 30, 12));
    await rusakkan();
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(find.text(_gangguan), findsOneWidget);
    expect(find.text('5 Jan 2027'), findsOneWidget);
    expect(find.text('30 Jun 2027, 12.00'), findsOneWidget);
    expect(find.text('Bawa es tambahan'), findsOneWidget);
    expect(tester.widget<Tombol>(_tombolSimpan).memuat, isFalse);
    await tutup(tester, wadah);
  });

  testWidgets('tanggal kosong atau salah ditolak di isiannya', (tester) async {
    final wadah = await tampilkan(tester);
    await tester.tap(_tombolBuka);
    await tester.pumpAndSettle();
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(find.text('Tanggal rencana berangkat wajib diisi.'), findsOneWidget);
    expect(find.text('Estimasi pulang wajib diisi.'), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    await isiFormulir(tester, DateTime(2027, 1, 3, 12));
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(
      tester.widget<IsianTanggal>(find.byType(IsianTanggal).last).galat,
      'Estimasi pulang tidak boleh sebelum rencana berangkat.',
    );
    expect(find.text('3 Jan 2027, 12.00'), findsOneWidget);
    expect(find.text('Bawa es tambahan'), findsOneWidget);
    expect(await db.select(db.pelayaran).get(), isEmpty);
    await tutup(tester, wadah);
  });

  testWidgets('pelayaran aktif ganda ditolak dengan dialog', (tester) async {
    final wadah = await tampilkan(tester);
    await isiFormulir(tester, DateTime(2027, 6, 30, 12));
    // Misalnya masuk lewat sinkron selagi formulir terbuka.
    await buka();
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(
      find.text('Masih ada pelayaran aktif. Tutup atau batalkan dulu.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
    expect(find.text('30 Jun 2027, 12.00'), findsOneWidget);
    expect(find.text('Bawa es tambahan'), findsOneWidget);
    await tutup(tester, wadah);
  });

  testWidgets('data akun lama tidak tampil setelah ganti akun', (tester) async {
    final wadah = await tampilkan(tester, isi: buka);
    expect(find.text('Persiapan'), findsOneWidget);
    (wadah.read(sesiProvider.notifier) as _SesiPalsu).ganti(_sesi('2'));
    await tester.pump();
    expect(find.text('Persiapan'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pelayaran'), findsOneWidget);
    await tutup(tester, wadah);
  });
}
