import 'package:domain/domain.dart' show StatusPelayaran;
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/checklist/halaman_checklist.dart';
import 'package:ui_kit/ui_kit.dart';

class _SesiNelayan extends SesiNotifier {
  @override
  Sesi? build() => Sesi(
    token: 'token',
    peran: Peran.nelayan,
    idPengguna: 'u1',
    namaLengkap: 'Sutrisno',
    idKapal: 'k1',
    kedaluwarsa: DateTime.utc(2028),
  );
}

void main() {
  late DatabaseLokal db;

  setUp(() async {
    db = DatabaseLokal(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p1',
            idKapal: 'k1',
            status: 'Persiapan',
            tglRencanaBerangkat: '2027-01-05',
            estimasiPulang: DateTime.utc(2027, 6),
          ),
        );
    await db
        .into(db.checklist)
        .insert(
          ChecklistCompanion.insert(
            idLokal: 'c1',
            idLokalPelayaran: 'p1',
            namaItem: 'Kotak P3K',
            kategori: 'Obat',
            status: 'Belum siap',
          ),
        );
  });
  tearDown(() => db.close());

  Future<void> buka(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseLokalProvider.overrideWithValue(db),
          sesiProvider.overrideWith(_SesiNelayan.new),
        ],
        child: MaterialApp(
          theme: temaTerang(),
          home: HalamanChecklist(idLokalPelayaran: 'p1', onKembali: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tekan(WidgetTester tester, Finder tombol) async {
    await tester.ensureVisible(tombol);
    await tester.pumpAndSettle();
    await tester.tap(tombol);
    await tester.pumpAndSettle();
  }

  Future<DataChecklist> item() => (db.select(
    db.checklist,
  )..where((t) => t.idLokal.equals('c1'))).getSingle();

  testWidgets('menandai siap mengubah ringkasan', (tester) async {
    await buka(tester);
    expect(find.text('1 item belum siap.'), findsOneWidget);
    expect(
      find.text('Pelayaran baru · belum sinkron (Persiapan)'),
      findsOneWidget,
    );

    await tekan(tester, find.text('Siap'));

    expect(find.text('Semua item siap atau dikecualikan.'), findsOneWidget);
    expect((await item()).status, 'Siap');
  });

  testWidgets('dikecualikan baru tersimpan setelah ada alasan', (tester) async {
    await buka(tester);

    await tekan(tester, find.text('Dikecualikan'));
    await tekan(tester, find.text('Simpan alasan'));
    expect(
      find.text('Isi alasan pengecualian untuk item Kotak P3K.'),
      findsOneWidget,
    );
    expect((await item()).status, 'Belum siap');

    await tester.enterText(find.byType(TextField), 'Dibeli di pelabuhan');
    await tekan(tester, find.text('Simpan alasan'));
    final tersimpan = await item();
    expect(tersimpan.status, 'Dikecualikan');
    expect(tersimpan.alasanPengecualian, 'Dibeli di pelabuhan');
  });

  testWidgets('item Siap ke Dikecualikan tanpa alasan disimpan Belum siap', (
    tester,
  ) async {
    await buka(tester);
    await tekan(tester, find.text('Siap'));
    expect((await item()).status, 'Siap');

    await tekan(tester, find.text('Dikecualikan'));
    expect((await item()).status, 'Belum siap');
    expect(find.text('1 item belum siap.'), findsOneWidget);
    final ditolak = await db.ubahStatusPelayaran(
      idLokalPelayaran: 'p1',
      statusBaru: StatusPelayaran.berlayar,
      waktu: DateTime.utc(2027, 1, 5),
      waktuPerubahan: DateTime.utc(2027, 1, 5),
      sesi: _SesiNelayan().build()!,
    );
    expect(ditolak?.kode, 'CHECKLIST_BELUM_SIAP');

    await tester.enterText(find.byType(TextField), 'Dibeli di pelabuhan');
    await tekan(tester, find.text('Simpan alasan'));
    final tersimpan = await item();
    expect(tersimpan.status, 'Dikecualikan');
    expect(tersimpan.alasanPengecualian, 'Dibeli di pelabuhan');
    expect(find.text('Semua item siap atau dikecualikan.'), findsOneWidget);
  });

  testWidgets('tambah item dan hapus dengan konfirmasi', (tester) async {
    await buka(tester);

    await tekan(tester, find.text('+ Tambah item'));
    await tekan(tester, find.text('Tambah'));
    expect(find.text('Nama item wajib diisi.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Senter');
    await tekan(tester, find.text('Tambah'));
    expect(find.text('Senter'), findsOneWidget);
    expect(find.text('2 item belum siap.'), findsOneWidget);

    await tekan(tester, find.byTooltip('Hapus Senter'));
    await tekan(tester, find.text('Hapus'));
    expect(find.text('Senter'), findsNothing);
    expect(await db.ambilAntreanMenunggu(), hasLength(2));
  });

  testWidgets('setelah Berlayar hanya bisa dibaca', (tester) async {
    await db
        .update(db.pelayaran)
        .write(const PelayaranCompanion(status: Value('Berlayar')));
    await buka(tester);

    expect(find.text('Kotak P3K'), findsOneWidget);
    expect(find.text('Dikecualikan'), findsNothing);
    expect(find.text('+ Tambah item'), findsNothing);
    expect(find.byTooltip('Hapus Kotak P3K'), findsNothing);
  });
}
