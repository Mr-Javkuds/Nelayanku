import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/layanan_checklist_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/pelayaran/dialog_batalkan_pelayaran.dart';
import 'package:nelayanku/fitur/pelayaran/dialog_mulai_berlayar.dart';
import 'package:nelayanku/fitur/pelayaran/halaman_detail_pelayaran.dart';
import 'package:ui_kit/ui_kit.dart';

final _sesi = Sesi(
  token: 'token',
  peran: Peran.nelayan,
  idPengguna: 'pengguna-1',
  namaLengkap: 'Sutrisno',
  idKapal: 'kapal-1',
  kedaluwarsa: DateTime.utc(2028),
);

class _SesiPalsu extends SesiNotifier {
  @override
  Sesi? build() => _sesi;
}

final _berangkat = DateTime(2027, 1, 5, 5);
final _tombolMulai = find.widgetWithText(Tombol, 'Mulai berlayar');
final _tombolSimpan = find.descendant(
  of: find.byType(DialogMulaiBerlayar),
  matching: _tombolMulai,
);
final _tombolBatalkan = find.widgetWithText(Tombol, 'Batalkan pelayaran');

void main() {
  late DatabaseLokal db;
  late ProviderContainer wadah;
  late List<String> ditekan;

  Future<void> ubah(StatusPelayaran ke, [DateTime? waktu]) async {
    final penolakan = await db.ubahStatusPelayaran(
      idLokalPelayaran: 'p1',
      statusBaru: ke,
      waktuPerubahan: DateTime.utc(2027),
      sesi: _sesi,
      waktu: waktu,
      alasan: 'cuaca buruk',
    );
    expect(penolakan, isNull);
  }

  Future<void> tambahItem(String nama, String status, [String? alasan]) =>
      LayananChecklistLokal(db, 'kapal-1').tambah('p1', (
        namaItem: nama,
        kategori: 'Obat',
        status: status,
        alasan: alasan,
      ));

  /// Membuka detail pelayaran `p1` milik [idKapal] setelah menjalankan [isi].
  Future<void> tampilkan(
    WidgetTester tester, {
    String idLokal = 'p1',
    String idKapal = 'kapal-1',
    bool denganAksi = false,
    Future<void> Function()? isi,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.reset);
    ditekan = [];
    wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiPalsu.new),
        pembukaDatabaseProvider.overrideWithValue(
          (_) => NativeDatabase.memory(),
        ),
      ],
    );
    db = wadah.read(databaseLokalProvider);
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p1',
            idKapal: idKapal,
            status: 'Persiapan',
            tglRencanaBerangkat: '2027-01-05',
            estimasiPulang: DateTime(2027, 6, 30, 12).toUtc(),
          ),
        );
    await isi?.call();
    VoidCallback? aksi(String nama) =>
        denganAksi ? () => ditekan.add(nama) : null;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: wadah,
        child: MaterialApp(
          theme: temaTerang(),
          home: HalamanDetailPelayaran(
            idLokal: idLokal,
            onKembali: () {},
            onBukaChecklist: () => ditekan.add('Buka checklist'),
            onPerbaruiEstimasi: aksi('Perbarui estimasi'),
            onTutup: aksi('Tutup pelayaran'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Menutup layar dan database, supaya tidak ada timer drift yang tersisa.
  Future<void> tutup(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    wadah.dispose();
    await tester.pump(const Duration(seconds: 1));
  }

  List<String> labelTombol(WidgetTester tester) => [
    for (final t in tester.widgetList<Tombol>(find.byType(Tombol))) t.label,
  ];

  Future<DataPelayaran> baca() => db.select(db.pelayaran).getSingle();

  testWidgets('Persiapan: ringkasan, tombol, dan tab', (tester) async {
    await tampilkan(tester);
    expect(find.text('Pelayaran baru (belum sinkron)'), findsOneWidget);
    expect(find.text('Persiapan'), findsOneWidget);
    expect(find.text('5 Jan 2027'), findsOneWidget);
    expect(find.text('30 Jun 2027, 12.00'), findsOneWidget);
    // Waktu berangkat, waktu pulang aktual, dan catatan masih kosong.
    expect(find.text('–'), findsNWidgets(3));
    expect(labelTombol(tester), ['Mulai berlayar', 'Batalkan']);

    expect(find.text('Belum ada checklist'), findsOneWidget);
    for (final tab in [
      'Persinggahan',
      'Tangkapan & Penjualan',
      'Biaya',
      'Perawatan',
      'Riwayat estimasi',
    ]) {
      await tester.ensureVisible(find.text(tab));
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(find.text('Belum tersedia'), findsOneWidget, reason: tab);
    }
    await tutup(tester);
  });

  testWidgets('Berlayar: tombol dari luar, pengecualian, dan checklist', (
    tester,
  ) async {
    await tampilkan(
      tester,
      denganAksi: true,
      isi: () async {
        await tambahItem('Kotak P3K', 'Dikecualikan', 'dipinjam');
        await ubah(StatusPelayaran.berlayar, _berangkat);
      },
    );
    expect(find.text('dengan pengecualian'), findsOneWidget);
    expect(find.text('5 Jan 2027, 05.00'), findsOneWidget);
    expect(find.text('Kotak P3K'), findsOneWidget);
    expect(find.text('Obat\ndipinjam'), findsOneWidget);
    expect(labelTombol(tester), ['Perbarui estimasi', 'Tutup pelayaran']);
    await tester.tap(find.text('Perbarui estimasi'));
    await tester.tap(find.text('Tutup pelayaran'));
    expect(ditekan, ['Perbarui estimasi', 'Tutup pelayaran']);
    await tutup(tester);
  });

  testWidgets('Berlayar tanpa aksi: kedua tombol mati', (tester) async {
    await tampilkan(
      tester,
      isi: () => ubah(StatusPelayaran.berlayar, _berangkat),
    );
    expect(labelTombol(tester), [
      'Perbarui estimasi\nBelum tersedia',
      'Tutup pelayaran\nBelum tersedia',
    ]);
    for (final t in tester.widgetList<Tombol>(find.byType(Tombol))) {
      expect(t.onTekan, isNull);
    }
    await tutup(tester);
  });

  testWidgets('Selesai dan Dibatalkan hanya dapat dibaca', (tester) async {
    for (final status in [
      StatusPelayaran.selesai,
      StatusPelayaran.dibatalkan,
    ]) {
      await tampilkan(
        tester,
        denganAksi: true,
        isi: () async {
          if (status == StatusPelayaran.selesai) {
            await ubah(StatusPelayaran.berlayar, _berangkat);
          }
          await ubah(status, DateTime(2027, 6, 29, 10));
        },
      );
      expect(
        find.text('Pelayaran sudah ${status.teks} dan hanya dapat dibaca.'),
        findsOneWidget,
      );
      expect(find.byType(Tombol), findsNothing);
      await tutup(tester);
    }
  });

  testWidgets('mulai berlayar berhasil walau ditekan dua kali', (tester) async {
    await tampilkan(tester);
    await tester.tap(_tombolMulai);
    await tester.pumpAndSettle();
    final kolom = tester.widget<IsianTanggal>(find.byType(IsianTanggal));
    expect(
      DateTime.now().difference(kolom.nilai!).abs(),
      lessThan(const Duration(minutes: 1)),
    );
    kolom.onPilih(_berangkat);
    await tester.pump();
    await tester.tap(_tombolSimpan);
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();

    expect(find.text('Tersimpan di HP · menunggu sinkron'), findsOneWidget);
    expect(find.byType(DialogMulaiBerlayar), findsNothing);
    expect(find.text('Berlayar'), findsOneWidget);
    expect(find.text('5 Jan 2027, 05.00'), findsOneWidget);
    expect((await baca()).waktuBerangkat, _berangkat.toUtc());
    expect(await db.ambilAntreanMenunggu(), hasLength(1));
    await tutup(tester);
  });

  testWidgets('checklist belum siap menawarkan buka checklist', (tester) async {
    await tampilkan(tester, isi: () => tambahItem('Kotak P3K', 'Belum siap'));
    await tester.tap(_tombolMulai);
    await tester.pumpAndSettle();
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(
      find.text(
        '1 item belum siap. Tandai siap atau kecualikan dengan alasan.',
      ),
      findsOneWidget,
    );
    expect((await baca()).status, 'Persiapan');
    await tester.tap(find.text('Buka checklist'));
    await tester.pumpAndSettle();
    expect(ditekan, ['Buka checklist']);
    await tutup(tester);
  });

  testWidgets('penolakan lain tampil sebagai pesan di dialog', (tester) async {
    await tampilkan(tester);
    await tester.tap(_tombolMulai);
    await tester.pumpAndSettle();
    // Misalnya status berubah lewat sinkron selagi dialog terbuka.
    await ubah(StatusPelayaran.dibatalkan);
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(
      find.text('Pelayaran sudah Selesai/Dibatalkan dan hanya dapat dibaca.'),
      findsOneWidget,
    );
    expect((await baca()).status, 'Dibatalkan');
    await tutup(tester);
  });

  /// Membuka dialog batalkan, mengisi [alasan], lalu menekan simpan dua kali.
  Future<void> batalkan(WidgetTester tester, String alasan) async {
    await tester.tap(find.text('Batalkan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), alasan);
    await tester.tap(_tombolBatalkan);
    await tester.tap(_tombolBatalkan);
    await tester.pumpAndSettle();
  }

  testWidgets('batalkan: alasan kosong atau spasi ditolak', (tester) async {
    await tampilkan(tester);
    for (final alasan in ['', '   ']) {
      await batalkan(tester, alasan);
      final kolom = tester.widget<IsianTeks>(find.byType(IsianTeks));
      expect(kolom.galat, 'Alasan pembatalan wajib diisi.');
      expect((await baca()).status, 'Persiapan');
      expect(await db.ambilAntreanMenunggu(), isEmpty);
      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();
    }
    await tutup(tester);
  });

  testWidgets('batalkan berhasil walau ditekan dua kali', (tester) async {
    await tampilkan(tester);
    await batalkan(tester, ' cuaca buruk ');

    expect(find.text('Tersimpan di HP · menunggu sinkron'), findsOneWidget);
    expect(find.byType(DialogBatalkanPelayaran), findsNothing);
    expect(
      find.text('Pelayaran sudah Dibatalkan dan hanya dapat dibaca.'),
      findsOneWidget,
    );
    expect(find.byType(Tombol), findsNothing);
    final data = await baca();
    expect(data.status, 'Dibatalkan');
    expect(data.alasanBatal, 'cuaca buruk');
    expect(await db.ambilAntreanMenunggu(), hasLength(1));
    await tutup(tester);
  });

  testWidgets('batalkan gagal simpan: isian tetap ada', (tester) async {
    await tampilkan(
      tester,
      isi: () => db.customStatement(
        'CREATE TRIGGER gagal BEFORE UPDATE ON pelayaran '
        "BEGIN SELECT RAISE(ABORT, 'gagal'); END",
      ),
    );
    await batalkan(tester, 'cuaca buruk');

    expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);
    expect(find.text('cuaca buruk'), findsOneWidget);
    expect(tester.widget<Tombol>(_tombolBatalkan).onTekan, isNotNull);
    expect((await baca()).status, 'Persiapan');
    await tutup(tester);
  });

  testWidgets('tidak ada atau milik kapal lain: tidak ditemukan', (
    tester,
  ) async {
    for (final (idLokal, idKapal) in [('p2', 'kapal-1'), ('p1', 'kapal-2')]) {
      await tampilkan(tester, idLokal: idLokal, idKapal: idKapal);
      expect(find.text('Data tidak ditemukan.'), findsOneWidget);
      expect(find.text('Persiapan'), findsNothing);
      expect(_tombolMulai, findsNothing);
      await tutup(tester);
    }
  });

  testWidgets('galat database langsung tampil', (tester) async {
    for (final tabel in ['pelayaran', 'checklist']) {
      await tampilkan(
        tester,
        isi: () => db.customStatement('DROP TABLE $tabel'),
      );
      expect(
        find.text('Terjadi gangguan. Coba lagi nanti.'),
        findsOneWidget,
        reason: tabel,
      );
      await tutup(tester);
    }
  });
}
