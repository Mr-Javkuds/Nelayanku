import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/layanan_checklist_lokal.dart';
import 'package:nelayanku/fitur/pelayaran/dialog_batalkan_pelayaran.dart';
import 'package:nelayanku/fitur/pelayaran/dialog_mulai_berlayar.dart';
import 'package:nelayanku/fitur/pelayaran/halaman_detail_pelayaran.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_pelayaran.dart';

final _berangkat = DateTime(2026, 1, 5, 5);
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
      waktuPerubahan: DateTime.utc(2026, 7),
      sesi: buatSesi('1'),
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

  /// Berlayar butuh minimal satu item checklist yang siap (D04).
  Future<void> itemSiap() => tambahItem('Kotak P3K', 'Siap');

  /// Membuka detail pelayaran `p1` milik [idKapal] setelah menjalankan [isi].
  Future<void> tampilkan(
    WidgetTester tester, {
    String idLokal = 'p1',
    String idKapal = 'kapal-1',
    bool denganAksi = false,
    double? skalaHuruf,
    Future<void> Function()? isi,
  }) async {
    ditekan = [];
    wadah = buatWadah();
    db = wadah.read(databaseLokalProvider);
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p1',
            idKapal: idKapal,
            status: 'Persiapan',
            tglRencanaBerangkat: '2026-01-05',
            estimasiPulang: DateTime(2026, 6, 30, 12).toUtc(),
          ),
        );
    await isi?.call();
    VoidCallback? aksi(String nama) =>
        denganAksi ? () => ditekan.add(nama) : null;
    await bukaLayar(
      tester,
      wadah,
      HalamanDetailPelayaran(
        idLokal: idLokal,
        onKembali: () {},
        onBukaChecklist: () => ditekan.add('Buka checklist'),
        onBukaHasil: () => ditekan.add('Buka hasil'),
        onPerbaruiEstimasi: aksi('Perbarui estimasi'),
        onTutup: aksi('Tutup pelayaran'),
      ),
      tinggi: 1200,
      skalaHuruf: skalaHuruf,
    );
  }

  List<String> labelTombol(WidgetTester tester) => [
    for (final t in tester.widgetList<Tombol>(find.byType(Tombol))) t.label,
  ];

  Future<DataPelayaran> baca() => db.select(db.pelayaran).getSingle();

  testWidgets('Persiapan: ringkasan, tombol, dan tab', (tester) async {
    await tampilkan(tester);
    expect(find.text('Pelayaran baru (belum sinkron)'), findsOneWidget);
    expect(find.text('Persiapan'), findsOneWidget);
    expect(find.text('5 Jan 2026'), findsOneWidget);
    expect(find.text('30 Jun 2026, 12.00'), findsOneWidget);
    // Waktu berangkat, waktu pulang aktual, dan catatan masih kosong.
    expect(find.text('–'), findsNWidgets(3));
    expect(labelTombol(tester), [
      'Mulai berlayar',
      'Batalkan',
      'Buka checklist',
    ]);
    await tester.tap(find.text('Buka checklist'));
    expect(ditekan, ['Buka checklist']);

    expect(find.text('Belum ada checklist'), findsOneWidget);
    await tester.tap(find.text('Persinggahan'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada persinggahan.'), findsOneWidget);
    await tutupLayar(tester, wadah);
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
    expect(find.text('5 Jan 2026, 05.00'), findsOneWidget);
    expect(find.text('Kotak P3K'), findsOneWidget);
    expect(find.text('Obat\ndipinjam'), findsOneWidget);
    expect(labelTombol(tester), [
      'Perbarui estimasi',
      'Tutup pelayaran',
      'Buka checklist',
    ]);
    // Tombol Perbarui estimasi dan Tutup pelayaran sejajar 2 kolom.
    expect(
      tester.getCenter(find.text('Perbarui estimasi')).dy,
      tester.getCenter(find.text('Tutup pelayaran')).dy,
    );
    await tester.tap(find.text('Perbarui estimasi'));
    await tester.tap(find.text('Tutup pelayaran'));
    expect(ditekan, ['Perbarui estimasi', 'Tutup pelayaran']);
    await tutupLayar(tester, wadah);
  });

  testWidgets('Berlayar saat huruf besar menumpuk tombol aksi dan tanda item', (
    tester,
  ) async {
    await tampilkan(
      tester,
      denganAksi: true,
      skalaHuruf: 1.5,
      isi: () async {
        await itemSiap();
        await ubah(StatusPelayaran.berlayar, _berangkat);
      },
    );
    final perbarui = tester.getRect(
      find.widgetWithText(Tombol, 'Perbarui estimasi'),
    );
    final tutup = tester.getRect(
      find.widgetWithText(Tombol, 'Tutup pelayaran'),
    );
    expect(perbarui.left, tutup.left);
    expect(tutup.top, greaterThanOrEqualTo(perbarui.bottom));
    expect(find.byType(ChipLabel), findsNothing);
    expect(find.text('Obat\nSiap'), findsOneWidget);

    await tester.tap(find.text('Perbarui estimasi'));
    await tester.tap(find.text('Tutup pelayaran'));
    expect(ditekan, ['Perbarui estimasi', 'Tutup pelayaran']);
    await tutupLayar(tester, wadah);
  });

  testWidgets('Berlayar tanpa aksi: kedua tombol mati', (tester) async {
    await tampilkan(
      tester,
      isi: () async {
        await itemSiap();
        await ubah(StatusPelayaran.berlayar, _berangkat);
      },
    );
    expect(labelTombol(tester), [
      'Perbarui estimasi\nBelum tersedia',
      'Tutup pelayaran\nBelum tersedia',
      'Buka checklist',
    ]);
    for (final tombol in find.textContaining('Belum tersedia').evaluate()) {
      expect(tombol.findAncestorWidgetOfExactType<Tombol>()!.onTekan, isNull);
    }
    await tutupLayar(tester, wadah);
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
            await itemSiap();
            await ubah(StatusPelayaran.berlayar, _berangkat);
          }
          await ubah(status, DateTime(2026, 6, 29, 10));
        },
      );
      expect(
        find.text('Pelayaran sudah ${status.teks} dan hanya dapat dibaca.'),
        findsOneWidget,
      );
      expect(labelTombol(tester), ['Buka checklist']);
      await tutupLayar(tester, wadah);
    }
  });

  group('tab Tangkapan & Penjualan', () {
    Future<void> isiHasil() async {
      await itemSiap();
      await ubah(StatusPelayaran.berlayar, _berangkat);
      for (final (id, tanggal, dihapus) in [
        ('t1', '2026-01-06', null),
        ('t2', '2026-01-07', DateTime.utc(2026, 1, 8)),
      ]) {
        await db
            .into(db.tangkapan)
            .insert(
              TangkapanCompanion.insert(
                idLokal: id,
                idLokalPelayaran: 'p1',
                idLokalJenis: 'j1',
                namaIkan: 'Tongkol',
                tanggal: tanggal,
                beratX100: 120000,
                dihapusPada: Value(dihapus),
              ),
            );
      }
      await db
          .into(db.penjualan)
          .insert(
            PenjualanCompanion.insert(
              idLokal: 'j1',
              idLokalPelayaran: 'p1',
              idLokalJenis: 'j1',
              namaIkan: 'Tongkol',
              tanggal: '2026-01-10',
              lokasi: 'Ambon',
              jumlahX100: 50000,
              hargaPerKg: 22000,
            ),
          );
    }

    Future<void> bukaTab(WidgetTester tester) async {
      final tab = find.text('Tangkapan & Penjualan');
      await tester.ensureVisible(tab);
      await tester.tap(tab);
      await tester.pumpAndSettle();
    }

    testWidgets('Berlayar: daftar tanpa yang dihapus dan tombol catat', (
      tester,
    ) async {
      await tampilkan(tester, isi: isiHasil);
      await bukaTab(tester);
      expect(find.text('Tongkol 1.200 kg'), findsOneWidget);
      expect(find.text('Tongkol 500 kg'), findsOneWidget);
      expect(find.text('10 Jan 2026 · Ambon'), findsOneWidget);
      expect(find.text('Rp11.000.000'), findsOneWidget);
      await tester.tap(find.text('Catat tangkapan & penjualan'));
      expect(ditekan, ['Buka hasil']);
      await tutupLayar(tester, wadah);
    });

    testWidgets('Selesai: daftar tetap ada, tanpa tombol catat', (
      tester,
    ) async {
      await tampilkan(
        tester,
        isi: () async {
          await isiHasil();
          await ubah(StatusPelayaran.selesai, DateTime(2026, 6, 29, 10));
        },
      );
      await bukaTab(tester);
      expect(find.text('Tongkol 1.200 kg'), findsOneWidget);
      expect(labelTombol(tester), isEmpty);
      await tutupLayar(tester, wadah);
    });

    testWidgets('Persiapan: kosong, tanpa tombol catat', (tester) async {
      await tampilkan(tester);
      await bukaTab(tester);
      expect(find.text('Belum ada tangkapan dan penjualan'), findsOneWidget);
      expect(find.text('Catat tangkapan & penjualan'), findsNothing);
      await tutupLayar(tester, wadah);
    });
  });

  testWidgets('mulai berlayar berhasil walau ditekan dua kali', (tester) async {
    await tampilkan(tester, isi: itemSiap);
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
    expect(find.text('5 Jan 2026, 05.00'), findsOneWidget);
    expect((await baca()).waktuBerangkat, _berangkat.toUtc());
    // Satu untuk item checklist, satu untuk perubahan status.
    expect(await db.ambilAntreanMenunggu(), hasLength(2));
    await tutupLayar(tester, wadah);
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
    // Yang terakhir ada di dialog, satunya lagi di tab Checklist.
    await tester.tap(find.text('Buka checklist').last);
    await tester.pumpAndSettle();
    expect(ditekan, ['Buka checklist']);
    await tutupLayar(tester, wadah);
  });

  testWidgets('checklist kosong menutup dialog dan menawarkan buka checklist', (
    tester,
  ) async {
    await tampilkan(tester);
    await tester.tap(_tombolMulai);
    await tester.pumpAndSettle();
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();
    expect(find.byType(DialogMulaiBerlayar), findsNothing);
    expect(
      find.text('Checklist masih kosong. Tambahkan minimal 1 item.'),
      findsOneWidget,
    );
    expect((await baca()).status, 'Persiapan');
    await tester.tap(find.text('Buka checklist').last);
    await tester.pumpAndSettle();
    expect(ditekan, ['Buka checklist']);
    await tutupLayar(tester, wadah);
  });

  testWidgets('penolakan lain tampil sebagai pesan di dialog', (tester) async {
    await tampilkan(tester, isi: itemSiap);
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
    await tutupLayar(tester, wadah);
  });

  /// Membuat perubahan status gagal disimpan, tetapi datanya tetap terbaca.
  Future<void> gagalkanSimpan() => db.customStatement(
    'CREATE TRIGGER gagal BEFORE UPDATE ON pelayaran '
    "BEGIN SELECT RAISE(ABORT, 'gagal'); END",
  );

  testWidgets('mulai berlayar gagal simpan: dialog tetap terbuka', (
    tester,
  ) async {
    await tampilkan(
      tester,
      isi: () async {
        await itemSiap();
        await gagalkanSimpan();
      },
    );
    await tester.tap(_tombolMulai);
    await tester.pumpAndSettle();
    await tester.tap(_tombolSimpan);
    await tester.pumpAndSettle();

    expect(find.text(gangguan), findsOneWidget);
    expect(tester.widget<Tombol>(_tombolSimpan).onTekan, isNotNull);
    expect((await baca()).status, 'Persiapan');
    await tutupLayar(tester, wadah);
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
    await tutupLayar(tester, wadah);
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
    expect(labelTombol(tester), ['Buka checklist']);
    final data = await baca();
    expect(data.status, 'Dibatalkan');
    expect(data.alasanBatal, 'cuaca buruk');
    expect(await db.ambilAntreanMenunggu(), hasLength(1));
    await tutupLayar(tester, wadah);
  });

  testWidgets('batalkan gagal simpan: isian tetap ada', (tester) async {
    await tampilkan(tester, isi: gagalkanSimpan);
    await batalkan(tester, 'cuaca buruk');

    expect(find.text(gangguan), findsOneWidget);
    expect(find.text('cuaca buruk'), findsOneWidget);
    expect(tester.widget<Tombol>(_tombolBatalkan).onTekan, isNotNull);
    expect((await baca()).status, 'Persiapan');
    await tutupLayar(tester, wadah);
  });

  testWidgets('tidak ada atau milik kapal lain: tidak ditemukan', (
    tester,
  ) async {
    for (final (idLokal, idKapal) in [('p2', 'kapal-1'), ('p1', 'kapal-2')]) {
      await tampilkan(tester, idLokal: idLokal, idKapal: idKapal);
      expect(find.text('Data tidak ditemukan.'), findsOneWidget);
      expect(find.text('Persiapan'), findsNothing);
      expect(_tombolMulai, findsNothing);
      await tutupLayar(tester, wadah);
    }
  });

  testWidgets('galat database langsung tampil', (tester) async {
    for (final tabel in ['pelayaran', 'checklist']) {
      await tampilkan(
        tester,
        isi: () => db.customStatement('DROP TABLE $tabel'),
      );
      expect(find.text(gangguan), findsOneWidget, reason: tabel);
      await tutupLayar(tester, wadah);
    }
  });

  testWidgets('data akun lama hilang setelah ganti akun', (tester) async {
    await tampilkan(tester);
    expect(find.text('Persiapan'), findsOneWidget);
    gantiAkun(wadah, '2');
    await tester.pump();
    expect(find.text('Persiapan'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Data tidak ditemukan.'), findsOneWidget);
    await tutupLayar(tester, wadah);
  });
}
