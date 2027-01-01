import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/persinggahan/halaman_persinggahan.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  final awalRentang = DateTime(2026, 7, 10);
  final akhirRentang = DateTime(2026, 7, 20);

  DataPersinggahanTampilan contoh({
    String id = 'ps1',
    String lokasi = 'Pelabuhan Benoa',
    DateTime? tglTiba,
    DateTime? tglBerangkat,
    String? catatan,
  }) => DataPersinggahanTampilan(
    idLokal: id,
    lokasi: lokasi,
    tglTiba: tglTiba ?? DateTime(2026, 7, 12),
    tglBerangkat: tglBerangkat,
    catatan: catatan,
  );

  Future<void> bukaDaftar(
    WidgetTester tester, {
    List<DataPersinggahanTampilan> daftar = const [],
    bool bisaDiubah = true,
    SimpanPersinggahan? onSimpan,
    HapusPersinggahan? onHapus,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: temaTerang(),
        home: HalamanPersinggahan(
          daftar: daftar,
          bisaDiubah: bisaDiubah,
          awalRentang: awalRentang,
          akhirRentang: akhirRentang,
          onKembali: () {},
          onSimpan: onSimpan ?? (_, _) async => null,
          onHapus: onHapus ?? (_) async => null,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> bukaForm(
    WidgetTester tester, {
    DataPersinggahanTampilan? awal,
    SimpanPersinggahan? onSimpan,
    HapusPersinggahan? onHapus,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: temaTerang(),
        home: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => HalamanFormPersinggahan(
              awal: awal,
              awalRentang: awalRentang,
              akhirRentang: akhirRentang,
              onKembali: () {},
              onSimpan: onSimpan ?? (_, _) async => null,
              onHapus: onHapus ?? (_) async => null,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('daftar kosong menampilkan pesan dan tombol tambah', (
    tester,
  ) async {
    await bukaDaftar(tester);
    expect(find.text('Belum ada persinggahan.'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('daftar mengurutkan tanggal dan menampilkan catatan', (
    tester,
  ) async {
    await bukaDaftar(
      tester,
      daftar: [
        contoh(
          id: 'ps2',
          lokasi: 'Pelabuhan Bitung',
          tglTiba: DateTime(2026, 7, 15),
        ),
        contoh(
          id: 'ps1',
          lokasi: 'Pelabuhan Benoa',
          tglTiba: DateTime(2026, 7, 12),
          tglBerangkat: DateTime(2026, 7, 14),
          catatan: 'Isi es dan BBM',
        ),
      ],
    );

    final posisiBenoa = tester.getTopLeft(find.text('Pelabuhan Benoa')).dy;
    final posisiBitung = tester.getTopLeft(find.text('Pelabuhan Bitung')).dy;
    expect(posisiBenoa, lessThan(posisiBitung));
    expect(
      find.text('tiba 12 Jul 2026 – berangkat 14 Jul 2026\nIsi es dan BBM'),
      findsOneWidget,
    );
  });

  testWidgets('bisaDiubah false menyembunyikan tombol tambah', (tester) async {
    await bukaDaftar(tester, bisaDiubah: false, daftar: [contoh()]);
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.text('Pelabuhan Benoa'));
    await tester.pumpAndSettle();
    expect(find.text('Ubah persinggahan'), findsNothing);
  });

  testWidgets('form menolak lokasi dan tanggal tiba kosong', (tester) async {
    var dipanggil = false;
    await bukaForm(
      tester,
      onSimpan: (_, _) async {
        dipanggil = true;
        return null;
      },
    );

    await tester.tap(find.widgetWithText(Tombol, 'Catat persinggahan'));
    await tester.pumpAndSettle();

    expect(find.text('Lokasi pelabuhan wajib diisi.'), findsOneWidget);
    expect(find.text('Tanggal tiba wajib diisi.'), findsOneWidget);
    expect(dipanggil, isFalse);
  });

  testWidgets('form menolak tanggal berangkat sebelum tanggal tiba', (
    tester,
  ) async {
    var dipanggil = false;
    await bukaForm(
      tester,
      awal: contoh(
        tglTiba: DateTime(2026, 7, 14),
        tglBerangkat: DateTime(2026, 7, 12),
      ),
      onSimpan: (_, _) async {
        dipanggil = true;
        return null;
      },
    );

    await tester.tap(find.text('Simpan perubahan'));
    await tester.pumpAndSettle();

    expect(
      find.text('Tanggal berangkat tidak boleh sebelum tanggal tiba.'),
      findsOneWidget,
    );
    expect(dipanggil, isFalse);
  });

  testWidgets('tanggal di luar rentang meminta konfirmasi sebelum simpan', (
    tester,
  ) async {
    IsianPersinggahan? tersimpan;
    await bukaForm(
      tester,
      awal: contoh(tglTiba: DateTime(2026, 7, 25)),
      onSimpan: (_, isian) async {
        tersimpan = isian;
        return null;
      },
    );

    await tester.tap(find.text('Simpan perubahan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Tanggal di luar rentang pelayaran. Tetap simpan?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    expect(tersimpan, isNull);

    await tester.tap(find.text('Simpan perubahan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tetap simpan'));
    await tester.pumpAndSettle();
    expect(tersimpan?.lokasi, 'Pelabuhan Benoa');
  });

  testWidgets('hapus ditolak menampilkan pesan penolakan di layar', (
    tester,
  ) async {
    const pesanTolak = 'Pelabuhan Benoa sudah dipakai dan tidak bisa dihapus.';
    await bukaForm(
      tester,
      awal: contoh(),
      onHapus: (_) async => pesanTolak,
    );

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(DialogKonfirmasi),
        matching: find.text('Hapus'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(pesanTolak), findsOneWidget);
    expect(find.text('Ubah persinggahan'), findsOneWidget);
  });
}
