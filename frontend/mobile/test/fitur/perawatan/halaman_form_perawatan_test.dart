import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/perawatan/halaman_form_perawatan.dart';
import 'package:nelayanku/fitur/perawatan/perawatan.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_perawatan.dart';

void main() {
  late LayananPerawatanPalsu layanan;
  late ValueNotifier<bool> terbuka;

  setUp(() {
    layanan = LayananPerawatanPalsu();
    terbuka = ValueNotifier(true);
    addTearDown(terbuka.dispose);
  });

  Future<void> buka(
    WidgetTester tester, {
    String? id,
    Size layar = const Size(390, 844),
    double skalaHuruf = 1,
  }) => bukaLayar(
    tester,
    layanan,
    // Kembali benar-benar menutup halaman, seperti di aplikasi.
    ValueListenableBuilder(
      valueListenable: terbuka,
      builder: (_, masihTerbuka, _) => masihTerbuka
          ? HalamanFormPerawatan(id: id, onKembali: () => terbuka.value = false)
          : const Scaffold(body: Text('Daftar perawatan')),
    ),
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  final catat = find.widgetWithText(Tombol, 'Catat perawatan');
  final simpan = find.widgetWithText(Tombol, 'Simpan');
  final hariIni = DateUtils.dateOnly(DateTime.now());

  Future<void> isiFormulir(WidgetTester tester) async {
    await pilihTanggal(tester, 'Tanggal');
    await tester.enterText(kolom('Deskripsi'), ' Ganti oli dan filter ');
    await tester.pump();
  }

  testWidgets('mencatat perawatan lengkap', (tester) async {
    await buka(tester);
    expect(find.text('PLY-2026-014'), findsOneWidget);

    await isiFormulir(tester);
    await tekan(tester, find.text('Perbaikan'));
    await tester.enterText(kolom('Biaya (Rp)'), '1500000');
    await pilihTanggal(tester, 'Jadwal berikutnya');
    await tekan(tester, find.text('Selesai'));
    await tekan(tester, catat);

    expect(terbuka.value, isFalse);
    final baru = (await bacaCatatan(tester, layanan)).last.isian;
    expect(baru, (
      jenis: JenisPerawatan.perbaikan,
      tanggal: hariIni,
      deskripsi: 'Ganti oli dan filter',
      biaya: 1500000,
      status: StatusPerawatan.selesai,
      jadwalBerikutnya: DateUtils.addDaysToDate(hariIni, 1),
      pelayaran: (
        idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f2001',
        kode: 'PLY-2026-014',
        ditutup: false,
      ),
    ));
  });

  testWidgets('kolom wajib yang kosong ditolak', (tester) async {
    await buka(tester);
    await tekan(tester, catat);

    expect(find.text('Tanggal wajib diisi.'), findsOneWidget);
    expect(find.text('Deskripsi wajib diisi.'), findsOneWidget);
    expect(await bacaCatatan(tester, layanan), hasLength(2));

    await isiFormulir(tester);
    expect(find.text('Tanggal wajib diisi.'), findsNothing);
    expect(find.text('Deskripsi wajib diisi.'), findsNothing);
  });

  testWidgets('biaya dan jadwal boleh kosong', (tester) async {
    await buka(tester);
    await isiFormulir(tester);
    await tekan(tester, catat);

    final baru = (await bacaCatatan(tester, layanan)).last.isian;
    expect(baru.biaya, 0);
    expect(baru.jadwalBerikutnya, isNull);
    expect(baru.jenis, JenisPerawatan.rutin);
    expect(baru.status, StatusPerawatan.terjadwal);
  });

  testWidgets('jadwal berikutnya bisa dikosongkan lagi', (tester) async {
    layanan = LayananPerawatanPalsu(
      isi: (
        catatan: [
          (
            idLokal: idServis,
            isian: buatIsian(jadwalBerikutnya: DateTime(2027, 3, 24)),
          ),
        ],
        pelayaranAktif: null,
      ),
    );
    await buka(tester, id: idServis);
    expect(find.text('24 Mar 2027'), findsOneWidget);

    await tekan(tester, find.byTooltip('Kosongkan Jadwal berikutnya'));
    expect(find.text('24 Mar 2027'), findsNothing);
    await tekan(tester, simpan);

    final isian = (await bacaCatatan(tester, layanan)).single.isian;
    expect(isian.jadwalBerikutnya, isNull);
  });

  testWidgets('jadwal sebelum tanggal perawatan ditolak', (tester) async {
    layanan = LayananPerawatanPalsu(
      isi: (
        catatan: [
          (
            idLokal: idServis,
            isian: buatIsian(jadwalBerikutnya: DateTime(2026, 12, 1)),
          ),
        ],
        pelayaranAktif: null,
      ),
    );
    await buka(tester, id: idServis);
    await tekan(tester, simpan);

    expect(
      find.text('Jadwal berikutnya harus setelah tanggal perawatan.'),
      findsOneWidget,
    );
    expect(terbuka.value, isTrue);
  });

  testWidgets('tandai selesai menyimpan isian lainnya', (tester) async {
    await buka(tester, id: idServis);
    await tester.enterText(kolom('Biaya (Rp)'), '500000');
    await tekan(tester, find.text('Tandai selesai'));

    expect(terbuka.value, isFalse);
    final servis = (await bacaCatatan(tester, layanan)).first.isian;
    expect(servis.status, StatusPerawatan.selesai);
    expect(servis.biaya, 500000);
    expect(servis.deskripsi, 'Servis mesin bantu');
    expect(servis.pelayaran, isNull);
  });

  testWidgets('yang sudah selesai tidak punya tombol tandai selesai', (
    tester,
  ) async {
    await buka(tester, id: idImpeller);
    expect(find.text('Hapus perawatan'), findsOneWidget);
    expect(find.text('Tandai selesai'), findsNothing);
  });

  testWidgets('menghapus setelah konfirmasi', (tester) async {
    await buka(tester, id: idServis);
    await tekan(tester, find.text('Hapus perawatan'));
    expect(find.text('Hapus perawatan ini?'), findsOneWidget);
    await tekan(tester, find.text('Hapus'));

    expect(terbuka.value, isFalse);
    expect(await bacaCatatan(tester, layanan), hasLength(1));
  });

  testWidgets('pesan tidak ditemukan tidak berkedip setelah dihapus', (
    tester,
  ) async {
    await bukaLayar(
      tester,
      layanan,
      HalamanFormPerawatan(id: idServis, onKembali: () {}),
    );
    await tekan(tester, find.text('Hapus perawatan'));
    await tester.tap(find.text('Hapus'));
    // Tombolnya masih memuat, jadi pumpAndSettle tidak akan selesai.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('Terhapus'), findsOneWidget);
    expect(find.text('Data tidak ditemukan.'), findsNothing);
  });

  testWidgets('dua ketukan cepat hanya menyimpan sekali', (tester) async {
    await buka(tester);
    await isiFormulir(tester);
    // Tanpa pump di antaranya, jadi tombolnya belum sempat dimatikan.
    await tester.tap(catat);
    await tester.tap(catat);
    await tester.pumpAndSettle();

    expect(await bacaCatatan(tester, layanan), hasLength(3));
  });

  testWidgets('kembali saat menyimpan hanya menutup satu layar', (
    tester,
  ) async {
    final selesai = Completer<void>();
    layanan.tunggu = selesai.future;
    await bukaLayar(
      tester,
      layanan,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => HalamanFormPerawatan(
                  onKembali: () => Navigator.pop(context),
                ),
              ),
            ),
            child: const Text('Buka formulir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka formulir'));
    await tester.pumpAndSettle();
    await isiFormulir(tester);
    await tester.tap(catat);
    await tester.pump();

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pump(const Duration(milliseconds: 50));
    selesai.complete();
    await tester.pumpAndSettle();

    expect(find.text('Buka formulir'), findsOneWidget);
    expect(await bacaCatatan(tester, layanan), hasLength(3));
  });

  testWidgets('kegagalan tak terduga tetap memberi pesan', (tester) async {
    layanan.galatSimpan = StateError('rusak');
    await buka(tester);
    await isiFormulir(tester);
    await tekan(tester, catat);

    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);
    expect(tester.widget<Tombol>(catat).memuat, isFalse);
  });

  testWidgets('pelayaran yang sudah ditutup hanya bisa dibaca', (tester) async {
    layanan = LayananPerawatanPalsu(
      isi: (
        catatan: [
          (idLokal: idServis, isian: buatIsian(pelayaran: pelayaranDitutup)),
        ],
        pelayaranAktif: null,
      ),
    );
    await buka(tester, id: idServis);

    expect(
      find.text('Pelayaran sudah ditutup, datanya tidak dapat diubah.'),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(kolom('Deskripsi')).enabled, isFalse);
    expect(find.byType(Tombol), findsNothing);
  });

  testWidgets('catatan yang tidak ada', (tester) async {
    await buka(tester, id: 'tidak-ada');
    expect(find.text('Data tidak ditemukan.'), findsOneWidget);
  });

  testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
    await buka(
      tester,
      id: idServis,
      layar: const Size(360, 640),
      skalaHuruf: 2,
    );
    await tekan(tester, find.text('Hapus perawatan'));

    expect(find.text('Hapus perawatan ini?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
