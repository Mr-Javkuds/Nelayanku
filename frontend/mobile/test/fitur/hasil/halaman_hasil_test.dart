import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/hasil/halaman_hasil.dart';
import 'package:nelayanku/fitur/hasil/hasil.dart';
import 'package:nelayanku/fitur/hasil/lembar_jenis_ikan.dart';
import 'package:nelayanku/fitur/laba_rugi/laba_rugi.dart'
    show LabaRugi, labaRugiProvider;
import 'package:nelayanku/fitur/pelayaran/hasil_pelayaran.dart';
import 'package:ui_kit/ui_kit.dart';

import '../biaya/bantuan_biaya.dart' show kolom, pilih, tekan;
import 'layanan_hasil_tiruan.dart';

/// Stok awal Tongkol 1.200 kg dari `LayananHasilTiruan.contoh`.
class _LayananPalsu extends LayananHasilTiruan {
  _LayananPalsu({super.isi});

  Object? galat;
  bool? tanggalDikonfirmasi;

  /// Isi untuk menahan penyimpanan jenis ikan sampai diselesaikan tes.
  Future<void>? tunggu;

  @override
  Future<String> tambahJenis({required String nama, String? keterangan}) async {
    await tunggu;
    return super.tambahJenis(nama: nama, keterangan: keterangan);
  }

  @override
  Future<IsiHasil> muat() async => galat == null ? super.muat() : throw galat!;

  @override
  Future<void> catatPenjualan(
    IsianPenjualan isian, {
    required bool tanggalDikonfirmasi,
  }) {
    this.tanggalDikonfirmasi = tanggalDikonfirmasi;
    return super.catatPenjualan(
      isian,
      tanggalDikonfirmasi: tanggalDikonfirmasi,
    );
  }
}

IsiHasil _isi({DateTime? berangkat}) {
  final contoh = LayananHasilTiruan.contoh();
  return (
    waktuBerangkat: berangkat,
    jenis: contoh.jenis,
    tangkapan: contoh.tangkapan,
    penjualan: contoh.penjualan,
    persinggahan: contoh.persinggahan,
  );
}

Future<void> _buka(
  WidgetTester tester,
  _LayananPalsu layanan, {
  double skalaHuruf = 1,
  List<String>? dimuat,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  tester.platformDispatcher.textScaleFactorTestValue = skalaHuruf;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        layananHasilProvider.overrideWithValue(layanan),
        // Hanya mencatat kapan dimuat.
        hasilPelayaranProvider.overrideWith((ref, _) {
          dimuat?.add('hasil');
          return Completer<HasilPelayaran>().future;
        }),
        labaRugiProvider.overrideWith((ref, _) {
          dimuat?.add('laba rugi');
          return Completer<LabaRugi>().future;
        }),
      ],
      child: MaterialApp(
        theme: temaTerang(),
        home: HalamanHasil(
          onPilihTab: (_) {},
          onJenisBaru: tampilkanJenisIkanBaru,
        ),
      ),
    ),
  );
  if (dimuat != null) {
    ProviderScope.containerOf(tester.element(find.byType(HalamanHasil)))
      ..listen(hasilPelayaranProvider('p1'), (_, _) {})
      ..listen(labaRugiProvider('p1'), (_, _) {});
  }
  await tester.pumpAndSettle();
}

/// Mengisi formulir penjualan Tongkol, lalu menekan tombolnya.
Future<void> _jual(WidgetTester tester, String jumlah, String harga) async {
  await tekan(tester, find.text('Penjualan'));
  await pilih(tester, 'Pilih jenis ikan', 'Tongkol');
  await tester.enterText(kolom('Lokasi/pelabuhan'), 'Ambon');
  await tester.enterText(kolom('Jumlah (kg)'), jumlah);
  await tester.enterText(kolom('Harga/kg (Rp)'), harga);
  await tekan(tester, find.text('Catat penjualan'));
}

const _tersimpan = 'Tersimpan di HP · menunggu sinkron';

void main() {
  testWidgets('tangkapan 400 kg menambah stok dan masuk daftar', (
    tester,
  ) async {
    await _buka(tester, _LayananPalsu());
    await pilih(tester, 'Pilih jenis ikan', 'Tongkol');
    expect(find.text('1.200 kg'), findsOneWidget);

    await tester.enterText(kolom('Lokasi perairan'), 'Laut Seram');
    await tester.enterText(kolom('Berat (kg)'), '400');
    await tekan(tester, find.text('Catat tangkapan'));
    // Lokasi tetap ada setelah daftarnya dimuat ulang.
    expect(find.text('Laut Seram'), findsOneWidget);

    expect(find.text(_tersimpan), findsOneWidget);
    expect(find.text('1.600 kg'), findsOneWidget);
    expect(find.text('Tongkol 400 kg'), findsOneWidget);
  });

  testWidgets('tangkapan tanpa jenis dan berat 0 ditolak', (tester) async {
    await _buka(tester, _LayananPalsu());
    await tester.enterText(kolom('Berat (kg)'), '0');
    await tekan(tester, find.text('Catat tangkapan'));

    expect(find.text('Jenis ikan wajib dipilih.'), findsOneWidget);
    expect(find.text('Harus lebih dari 0.'), findsOneWidget);
    expect(find.text(_tersimpan), findsNothing);
  });

  testWidgets('jenis baru langsung terpilih', (tester) async {
    await _buka(tester, _LayananPalsu());
    await tester.enterText(kolom('Berat (kg)'), '400');
    await tekan(tester, find.text('baru'));
    expect(find.text('Jenis ikan baru'), findsOneWidget);
    await tester.enterText(kolom('Nama ikan'), 'Layang');
    await tekan(tester, find.text('Tambah jenis ikan'));
    expect(find.text('Stok tersedia – Layang'), findsOneWidget);
    expect(find.text('400'), findsOneWidget);
  });

  testWidgets('lembar ditutup saat menyimpan: jenisnya tetap masuk pilihan', (
    tester,
  ) async {
    final selesai = Completer<void>();
    await _buka(tester, _LayananPalsu()..tunggu = selesai.future);
    await tekan(tester, find.text('baru'));
    await tester.enterText(kolom('Nama ikan'), 'Layang');
    await tester.tap(find.text('Tambah jenis ikan'));
    await tester.pump();
    // Ketuk di luar lembar.
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(find.text('Jenis ikan baru'), findsNothing);

    selesai.complete();
    await tester.pumpAndSettle();
    await pilih(tester, 'Pilih jenis ikan', 'Layang');
    expect(find.text('Stok tersedia – Layang'), findsOneWidget);
  });

  testWidgets('penjualan dihitung totalnya dan mengurangi stok', (
    tester,
  ) async {
    final layanan = _LayananPalsu();
    await _buka(tester, layanan);
    await _jual(tester, '500', '22000');

    expect(find.text('Rp11.000.000'), findsOneWidget);
    expect(find.text('700 kg'), findsOneWidget);
    expect(layanan.tanggalDikonfirmasi, isFalse);
  });

  testWidgets('penjualan melebihi stok ditolak', (tester) async {
    final layanan = _LayananPalsu();
    await _buka(tester, layanan);
    await _jual(tester, '1500', '22000');

    expect(find.text('Total: Rp33.000.000'), findsOneWidget);
    expect(
      find.text('Ditolak: melebihi stok (tersedia 1.200 kg)'),
      findsOneWidget,
    );
    expect(layanan.tanggalDikonfirmasi, isNull);
  });

  testWidgets('jumlah dan harga 0 atau terlalu besar ditolak', (tester) async {
    await _buka(tester, _LayananPalsu());
    await _jual(tester, '500', '');
    expect(find.text('Total: -'), findsOneWidget);
    await tester.enterText(kolom('Jumlah (kg)'), '0');
    await tester.enterText(kolom('Harga/kg (Rp)'), '0');
    await tekan(tester, find.text('Catat penjualan'));
    expect(find.text('Harus lebih dari 0.'), findsNWidgets(2));

    await tester.enterText(kolom('Jumlah (kg)'), '100000,01');
    await tester.enterText(kolom('Harga/kg (Rp)'), '10000001');
    await tekan(tester, find.text('Catat penjualan'));
    expect(find.text('Maksimal 100.000 kg.'), findsOneWidget);
    expect(find.text('Maksimal Rp10.000.000.'), findsOneWidget);
    expect(find.text('Total: -'), findsOneWidget);
  });

  testWidgets('daftar di detail dan laba/rugi dimuat ulang', (tester) async {
    final dimuat = <String>[];
    await _buka(tester, _LayananPalsu(), dimuat: dimuat);
    expect(dimuat, ['hasil', 'laba rugi']);
    await _jual(tester, '500', '22000');
    expect(dimuat, ['hasil', 'laba rugi', 'hasil', 'laba rugi']);
  });

  testWidgets('tanggal di luar rentang hanya tersimpan bila disetujui', (
    tester,
  ) async {
    // Berangkat besok, jadi hari ini di luar rentang.
    final besok = DateTime.now().add(const Duration(days: 1));
    final layanan = _LayananPalsu(isi: _isi(berangkat: besok.toUtc()));
    await _buka(tester, layanan);
    await _jual(tester, '500', '22000');
    await tekan(tester, find.text('Batal'));
    expect(layanan.tanggalDikonfirmasi, isNull);

    await tekan(tester, find.text('Catat penjualan'));
    await tekan(tester, find.text('Tetap simpan'));
    expect(layanan.tanggalDikonfirmasi, isTrue);
  });

  testWidgets('penjualan bisa diubah sampai sebesar stok, lalu dihapus', (
    tester,
  ) async {
    await _buka(tester, _LayananPalsu());
    await _jual(tester, '500', '22000');
    await tekan(tester, find.text('Tongkol 500 kg'));
    await tester.enterText(kolom('Jumlah (kg)'), '1200');
    await tekan(tester, find.text('Simpan'));
    expect(find.text('0 kg'), findsOneWidget);
    // Pesan singkatnya menutupi tombol sampai hilang sendiri.
    await tester.pump(const Duration(seconds: 5));

    await tekan(tester, find.text('Tongkol 1.200 kg'));
    await tekan(tester, find.text('Hapus penjualan'));
    await tekan(tester, find.text('Hapus'));
    expect(find.text('Belum ada penjualan.'), findsOneWidget);
  });

  testWidgets('tangkapan yang sudah terjual tidak bisa dihapus', (
    tester,
  ) async {
    await _buka(tester, _LayananPalsu());
    await _jual(tester, '500', '22000');
    // Bukan tab bernama sama di menu bawah.
    await tekan(
      tester,
      find.descendant(
        of: find.byType(TabKapsul),
        matching: find.text('Tangkapan'),
      ),
    );
    await tekan(tester, find.text('Tongkol 1.200 kg'));
    await tekan(tester, find.text('Hapus tangkapan'));
    await tekan(tester, find.text('Hapus'));

    expect(find.textContaining('Tidak bisa diubah.'), findsOneWidget);
    expect(find.text('Ubah tangkapan'), findsOneWidget);
  });

  testWidgets('bukan Berlayar tidak menampilkan formulir', (tester) async {
    await _buka(tester, _LayananPalsu(isi: _isi()));
    expect(
      find.text('Tangkapan dan penjualan dicatat saat pelayaran Berlayar.'),
      findsOneWidget,
    );
    expect(find.text('Catat tangkapan'), findsNothing);
  });

  testWidgets('gagal dimuat bisa dicoba lagi', (tester) async {
    final layanan = _LayananPalsu()..galat = Exception();
    await _buka(tester, layanan);
    layanan.galat = null;
    await tekan(tester, find.text('Coba lagi'));
    expect(find.text('Catat tangkapan'), findsOneWidget);
  });

  testWidgets('huruf besar tetap muat', (tester) async {
    await _buka(tester, _LayananPalsu(), skalaHuruf: 2);
    await _jual(tester, '1500', '22000');
    expect(tester.takeException(), isNull);
  });

  testWidgets('jenis terpilih dihapus di tangkapan: pilihan dikosongkan', (
    tester,
  ) async {
    await _buka(tester, _LayananPalsu());
    await pilih(tester, 'Pilih jenis ikan', 'Cakalang');
    expect(find.text('Stok tersedia – Cakalang'), findsOneWidget);

    await tekan(tester, find.text('baru'));
    await tekan(tester, find.byTooltip('Hapus Cakalang'));
    await tekan(tester, find.text('Hapus'));
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Stok tersedia – pilih jenis ikan'), findsOneWidget);
    expect(find.text('Pilih jenis ikan'), findsOneWidget);

    await tester.enterText(kolom('Berat (kg)'), '10');
    await tekan(tester, find.text('Catat tangkapan'));
    expect(find.text('Jenis ikan wajib dipilih.'), findsOneWidget);
    expect(find.text(_tersimpan), findsNothing);

    await pilih(tester, 'Pilih jenis ikan', 'Tongkol');
    expect(find.text('Stok tersedia – Tongkol'), findsOneWidget);
    expect(find.text('1.200 kg'), findsOneWidget);
  });

  testWidgets('jenis terpilih dihapus di penjualan: pilihan dikosongkan', (
    tester,
  ) async {
    await _buka(tester, _LayananPalsu());
    await tekan(tester, find.text('Penjualan'));
    await pilih(tester, 'Pilih jenis ikan', 'Cakalang');
    expect(find.text('Stok tersedia – Cakalang'), findsOneWidget);

    await tekan(tester, find.text('baru'));
    await tekan(tester, find.byTooltip('Hapus Cakalang'));
    await tekan(tester, find.text('Hapus'));
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Stok tersedia – pilih jenis ikan'), findsOneWidget);
    expect(find.text('Pilih jenis ikan'), findsOneWidget);

    await tester.enterText(kolom('Lokasi/pelabuhan'), 'Ambon');
    await tester.enterText(kolom('Jumlah (kg)'), '10');
    await tester.enterText(kolom('Harga/kg (Rp)'), '20000');
    await tekan(tester, find.text('Catat penjualan'));
    expect(find.text('Jenis ikan wajib dipilih.'), findsOneWidget);
    expect(find.text('Melebihi stok tersedia.'), findsNothing);
    expect(find.text(_tersimpan), findsNothing);

    await pilih(tester, 'Pilih jenis ikan', 'Tongkol');
    expect(find.text('Stok tersedia – Tongkol'), findsOneWidget);
    expect(find.text('1.200 kg'), findsOneWidget);
  });
}
