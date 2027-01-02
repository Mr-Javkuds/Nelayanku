import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/biaya/biaya.dart';
import 'package:nelayanku/fitur/catatan/kerangka_catatan.dart';
import 'package:nelayanku/fitur/hasil/hasil.dart' show isiHasilProvider;
import 'package:nelayanku/fitur/laba_rugi/laba_rugi.dart'
    show PenjualanDihitung, layananLabaRugiProvider;
import 'package:nelayanku/fitur/laba_rugi/layanan_laba_rugi_tiruan.dart';
import 'package:nelayanku/fitur/pelayaran/halaman_tutup_pelayaran.dart';
import 'package:nelayanku/fitur/perawatan/perawatan.dart';
import 'package:nelayanku/fitur/perbekalan/perbekalan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../biaya/bantuan_biaya.dart' show buatBiaya;
import '../laba_rugi/bantuan_laba_rugi.dart';
import '../perawatan/bantuan_perawatan.dart' show buatIsian;
import '../perbekalan/bantuan_perbekalan.dart' show LayananPerbekalanPalsu;
import 'bantuan_pelayaran.dart' show buatSesi, bukaLayar, tutupLayar;

class _SesiPalsu extends SesiNotifier {
  @override
  Sesi? build() => buatSesi('1');
}

final _tombol = find.widgetWithText(Tombol, 'Tutup pelayaran');

void main() {
  late DatabaseLokal db;
  late ProviderContainer wadah;
  late int selesai;

  Future<void> tampilkan(
    WidgetTester tester, {
    String idKapal = 'kapal-1',
    String statusAwal = 'Berlayar',
    LayananBiayaPalsu? biaya,
    LayananPerawatanPalsu? perawatan,
    List<PenjualanDihitung>? penjualan,
    bool stokGagal = false,
  }) async {
    selesai = 0;
    wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiPalsu.new),
        pembukaDatabaseProvider.overrideWithValue(
          (_) => NativeDatabase.memory(),
        ),
        layananLabaRugiProvider.overrideWithValue(
          LayananLabaRugiTiruan(
            jeda: Duration.zero,
            rilis: false,
            isi: {'p1': buatPenjualan(penjualan: penjualan)},
          ),
        ),
        layananBiayaProvider.overrideWithValue(biaya ?? LayananBiayaPalsu()),
        layananPerawatanProvider.overrideWithValue(
          perawatan ?? LayananPerawatanPalsu(),
        ),
        layananPerbekalanProvider.overrideWithValue(LayananPerbekalanPalsu()),
      ],
    );
    db = wadah.read(databaseLokalProvider);
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p1',
            idKapal: idKapal,
            status: statusAwal,
            tglRencanaBerangkat: '2026-01-05',
            waktuBerangkat: Value(DateTime(2026, 1, 5, 5).toUtc()),
            estimasiPulang: DateTime(2026, 6, 30).toUtc(),
          ),
        );
    await db
        .into(db.tangkapan)
        .insert(
          TangkapanCompanion.insert(
            idLokal: 't1',
            idLokalPelayaran: 'p1',
            idLokalJenis: 'j1',
            namaIkan: 'Tongkol',
            tanggal: '2026-01-06',
            beratX100: 120000,
          ),
        );
    if (stokGagal) {
      await db.customStatement('ALTER TABLE tangkapan RENAME TO disimpan');
    }
    await bukaLayar(
      tester,
      wadah,
      HalamanTutupPelayaran(
        idLokal: 'p1',
        onKembali: () {},
        onSelesai: () => selesai++,
      ),
      tinggi: 1400,
    );
    await tungguMuat(tester);
  }

  Future<void> tutup(WidgetTester tester) => tutupLayar(tester, wadah);

  Future<void> pilihWaktu(WidgetTester tester, DateTime waktu) async {
    tester.widget<IsianTanggal>(find.byType(IsianTanggal)).onPilih(waktu);
    await tester.pump();
  }

  Future<void> tekanTutup(WidgetTester tester) async {
    await tester.tap(_tombol.last);
    await tester.pumpAndSettle();
  }

  Future<String> status() async =>
      (await db.select(db.pelayaran).getSingle()).status;

  testWidgets('rekap menampilkan stok sisa dan keuangan', (tester) async {
    await tampilkan(tester);
    expect(find.text('Tongkol'), findsOneWidget);
    expect(find.text('1.200 kg'), findsOneWidget);
    expect(find.text('Pendapatan penjualan'), findsOneWidget);
    expect(find.text('Biaya operasional'), findsOneWidget);
    expect(find.text('Biaya perawatan'), findsOneWidget);
    await tutup(tester);
  });

  testWidgets('angka rekap benar dan bertanda sementara', (tester) async {
    const pelayaran = (idLokal: 'p1', kode: null, ditutup: false);
    await tampilkan(
      tester,
      penjualan: [(jumlahX100: 750000, hargaPerKg: 20000, total: 150000000)],
      biaya: LayananBiayaPalsu(
        isi: (
          catatan: [buatBiaya('b1', jumlah: 55000000, pelayaran: pelayaran)],
          pelayaranAktif: pelayaran,
        ),
      ),
      perawatan: LayananPerawatanPalsu(
        isi: (
          catatan: [
            (
              idLokal: 'r1',
              isian: buatIsian(biaya: 5000000, pelayaran: pelayaran),
            ),
          ],
          pelayaranAktif: pelayaran,
        ),
      ),
    );
    expect(find.text('Rp150.000.000'), findsOneWidget);
    expect(find.text('−Rp55.000.000'), findsOneWidget);
    expect(find.text('−Rp5.000.000'), findsOneWidget);
    expect(find.text('Laba'), findsOneWidget);
    expect(find.text('Rp90.000.000'), findsOneWidget);
    expect(find.widgetWithText(ChipLabel, 'sementara'), findsOneWidget);
    await tutup(tester);
  });

  testWidgets('waktu kosong atau sebelum berangkat ditolak', (tester) async {
    await tampilkan(tester);
    await tekanTutup(tester);
    expect(find.text('Waktu pulang aktual wajib diisi.'), findsOneWidget);
    expect(find.byType(DialogKonfirmasi), findsNothing);

    await pilihWaktu(tester, DateTime(2026, 1, 4));
    await tekanTutup(tester);
    expect(
      find.text('Waktu tidak boleh lebih awal dari 5 Jan 2026, 05.00.'),
      findsOneWidget,
    );
    expect(await status(), 'Berlayar');
    await tutup(tester);
  });

  testWidgets('waktu di masa depan ditolak', (tester) async {
    await tampilkan(tester);
    await pilihWaktu(tester, DateTime.now().add(const Duration(days: 1)));
    await tekanTutup(tester);
    expect(
      find.text('Waktu tidak boleh lebih dari waktu sekarang.'),
      findsOneWidget,
    );
    expect(find.byType(DialogKonfirmasi), findsNothing);
    expect(await status(), 'Berlayar');
    expect(selesai, 0);
    await tutup(tester);
  });

  testWidgets('Coba lagi memuat ulang stok yang gagal', (tester) async {
    await tampilkan(tester, stokGagal: true);
    expect(find.byType(KeadaanGalat), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
    expect(find.text('Stok sisa ikan'), findsNothing);
    expect(_tombol, findsNothing);

    await db.customStatement('ALTER TABLE disimpan RENAME TO tangkapan');
    await tester.tap(find.text('Coba lagi'));
    await tungguMuat(tester);
    expect(find.byType(KeadaanGalat), findsNothing);
    expect(find.text('1.200 kg'), findsOneWidget);
    expect(_tombol, findsOneWidget);
    await tutup(tester);
  });

  testWidgets('Coba lagi memuat ulang biaya yang gagal', (tester) async {
    final biaya = LayananBiayaPalsu()..galat = Exception('gagal');
    await tampilkan(tester, biaya: biaya);
    expect(_tombol, findsNothing);

    biaya.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tungguMuat(tester);
    expect(find.text('Pendapatan penjualan'), findsOneWidget);
    expect(_tombol, findsOneWidget);
    await tutup(tester);
  });

  testWidgets('kapal lain dan belum Berlayar tanpa tombol', (tester) async {
    await tampilkan(tester, idKapal: 'kapal-2');
    expect(find.text('Data tidak ditemukan.'), findsOneWidget);
    expect(_tombol, findsNothing);
    await tutup(tester);

    await tampilkan(tester, statusAwal: 'Persiapan');
    expect(_tombol, findsNothing);
    await tutup(tester);
  });

  testWidgets('Selesai hanya dapat dibaca', (tester) async {
    await tampilkan(tester, statusAwal: 'Selesai');
    expect(
      find.text('Pelayaran sudah Selesai dan hanya dapat dibaca.'),
      findsOneWidget,
    );
    expect(find.textContaining('sementara'), findsNothing);
    expect(_tombol, findsNothing);
    await tutup(tester);
  });

  testWidgets('berhasil menjadi Selesai', (tester) async {
    await tampilkan(tester);
    await pilihWaktu(tester, DateTime(2026, 2, 1, 8));
    await tekanTutup(tester);
    await tekanTutup(tester);
    expect(await status(), StatusPelayaran.selesai.teks);
    expect(selesai, 1);
    await tutup(tester);
  });

  /// Satu data yang ditolak server.
  Future<void> tambahDitolak(EntitasSinkron entitas, String idLokal) async {
    await db.tambahAntreanSinkron(
      idOperasi: 'op-1',
      entitas: entitas,
      operasi: OperasiSinkron.buat,
      idLokal: idLokal,
      waktuPerubahan: DateTime.utc(2026, 1, 6),
    );
    await db.terapkanHasilSync(const [HasilSinkronOperasi.ditolak('op-1')]);
  }

  testWidgets('data ditolak diperingatkan dan tetap bisa ditutup', (
    tester,
  ) async {
    await tampilkan(tester);
    await tambahDitolak(EntitasSinkron.tangkapan, 't1');
    await pilihWaktu(tester, DateTime(2026, 2, 1));
    await tekanTutup(tester);
    expect(
      find.text(
        '1 data pelayaran ini ditolak server. '
        'Setelah pelayaran ditutup, data itu tidak dapat diubah. '
        'Perbaiki dulu di tab Sinkron, atau tetap tutup.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    expect(await status(), 'Berlayar');

    await tekanTutup(tester);
    await tekanTutup(tester);
    expect(await status(), 'Selesai');
    expect(selesai, 1);
    await tutup(tester);
  });

  testWidgets('tanpa data ditolak di pelayaran ini tidak ada peringatan', (
    tester,
  ) async {
    await tampilkan(tester);
    // Jenis ikan milik kapal, bukan milik pelayaran.
    await tambahDitolak(EntitasSinkron.jenisIkan, 'j1');
    await pilihWaktu(tester, DateTime(2026, 2, 1));
    await tekanTutup(tester);
    expect(find.textContaining('ditolak server'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(DialogKonfirmasi),
        matching: find.text(
          'Setelah ditutup, data pelayaran tidak dapat diubah.',
        ),
      ),
      findsOneWidget,
    );
    await tutup(tester);
  });

  testWidgets('pulang sebelum tangkapan terakhir perlu dikonfirmasi', (
    tester,
  ) async {
    await tampilkan(tester);
    // Tangkapan terakhir 6 Jan 2026.
    await pilihWaktu(tester, DateTime(2026, 1, 5, 23));
    await tekanTutup(tester);
    expect(find.text('Waktu pulang lebih awal'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.byType(DialogKonfirmasi), findsNothing);
    expect(await status(), 'Berlayar');

    await tekanTutup(tester);
    await tester.tap(find.text('Tetap lanjut'));
    await tester.pumpAndSettle();
    await tekanTutup(tester);
    expect(await status(), 'Selesai');
    await tutup(tester);
  });

  testWidgets('pulang di hari tangkapan terakhir tidak ditanya', (
    tester,
  ) async {
    await tampilkan(tester);
    await pilihWaktu(tester, DateTime(2026, 1, 6));
    await tekanTutup(tester);
    expect(find.text('Waktu pulang lebih awal'), findsNothing);
    expect(find.text('Tutup pelayaran ini?'), findsOneWidget);
    await tutup(tester);
  });

  testWidgets('isi NEL-11 dimuat ulang setelah ditutup', (tester) async {
    await tampilkan(tester);
    var dimuat = 0;
    wadah.listen(isiHasilProvider, (_, isi) {
      if (isi is AsyncData && !isi.isLoading) dimuat++;
    });
    await tester.pumpAndSettle();
    expect(dimuat, 1);
    await pilihWaktu(tester, DateTime(2026, 2, 1, 8));
    await tekanTutup(tester);
    await tekanTutup(tester);
    expect(dimuat, 2);
    await tutup(tester);
  });

  testWidgets('gagal simpan tidak menghapus isian', (tester) async {
    await tampilkan(tester);
    await pilihWaktu(tester, DateTime(2026, 2, 1, 8));
    await tekanTutup(tester);
    // Tanpa tabel antrean, penyimpanan gagal di tengah transaksi.
    await db.customStatement('DROP TABLE antrean_sinkron');
    await tekanTutup(tester);
    expect(find.byType(PesanGalat), findsOneWidget);
    expect(await status(), 'Berlayar');
    expect(selesai, 0);
    expect(
      tester.widget<IsianTanggal>(find.byType(IsianTanggal)).nilai,
      DateTime(2026, 2, 1, 8),
    );
    await tutup(tester);
  });

  testWidgets('lencana antrean tampil di bar atas saat antrean berisi', (
    tester,
  ) async {
    await tampilkan(tester);
    expect(find.byType(LencanaSinkron), findsNothing);

    await db.tambahAntreanSinkron(
      idOperasi: 'op-1',
      entitas: EntitasSinkron.tangkapan,
      operasi: OperasiSinkron.buat,
      idLokal: 't1',
      waktuPerubahan: DateTime.utc(2026, 1, 6),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BarAtas),
        matching: find.text('1 menunggu'),
      ),
      findsOneWidget,
    );

    await db.terapkanHasilSync(const [HasilSinkronOperasi.ditolak('op-1')]);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BarAtas),
        matching: find.text('Gagal sinkron'),
      ),
      findsOneWidget,
    );
    await tutup(tester);
  });
}
