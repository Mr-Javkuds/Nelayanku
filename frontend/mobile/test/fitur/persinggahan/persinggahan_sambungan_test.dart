import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/layanan_hasil_lokal.dart';
import 'package:nelayanku/fitur/persinggahan/persinggahan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../pelayaran/bantuan_pelayaran.dart';

void main() {
  testWidgets(
    'catat, konfirmasi tanggal luar rentang, dan tolak hapus saat dipakai',
    (tester) async {
      final wadah = buatWadah();
      final db = wadah.read(databaseLokalProvider);
      final sekarang = DateTime.now();
      final berangkat = DateTime(
        sekarang.year,
        sekarang.month,
        sekarang.day,
      ).subtract(const Duration(days: 5));
      await db
          .into(db.pelayaran)
          .insert(
            PelayaranCompanion.insert(
              idLokal: 'p1',
              idKapal: 'kapal-1',
              status: 'Berlayar',
              tglRencanaBerangkat: berangkat.toIso8601String().substring(0, 10),
              waktuBerangkat: Value(berangkat.toUtc()),
              estimasiPulang: berangkat.add(const Duration(days: 30)).toUtc(),
            ),
          );
      await bukaLayar(
        tester,
        wadah,
        LayarPersinggahan(idLokalPelayaran: 'p1', onKembali: () {}),
        tinggi: 1200,
      );
      expect(find.text('Belum ada persinggahan.'), findsOneWidget);

      // Catat persinggahan dengan tanggal di luar rentang -> konfirmasi dialog.
      await tester.tap(find.byTooltip('Catat persinggahan'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Pelabuhan Ambon');
      final tglLuar = berangkat.subtract(const Duration(days: 2));
      tester
          .widgetList<IsianTanggal>(find.byType(IsianTanggal))
          .first
          .onPilih(tglLuar);
      await tester.tap(find.widgetWithText(Tombol, 'Catat persinggahan'));
      await tester.pumpAndSettle();
      expect(
        find.text('Tanggal di luar rentang pelayaran. Tetap simpan?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();
      expect(await db.select(db.persinggahan).get(), isEmpty);

      await tester.tap(find.widgetWithText(Tombol, 'Catat persinggahan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tetap simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Pelabuhan Ambon'), findsOneWidget);

      // Kaitkan dengan penjualan, lalu coba hapus -> ditolak MASIH_DIPAKAI.
      final idSinggah = (await db.select(db.persinggahan).getSingle()).idLokal;
      final layanan = LayananHasilLokal(db, buatSesi('1'));
      final idJenis = await layanan.tambahJenis(nama: 'Tongkol');
      await layanan.catatTangkapan((
        idJenis: idJenis,
        tanggal: berangkat,
        lokasiPerairan: 'Laut Banda',
        beratX100: 10000,
      ));
      await layanan.catatPenjualan((
        idJenis: idJenis,
        idPersinggahan: idSinggah,
        tanggal: berangkat,
        lokasi: 'Ambon',
        jumlahX100: 5000,
        hargaPerKg: 20000,
        pembeli: null,
      ), tanggalDikonfirmasi: false);

      await tester.tap(find.text('Pelabuhan Ambon'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(Tombol, 'Hapus'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(DialogKonfirmasi),
          matching: find.text('Hapus'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Pelabuhan Ambon sudah dipakai dan tidak bisa dihapus.'),
        findsOneWidget,
      );
      expect(
        (await db.select(db.persinggahan).getSingle()).dihapusPada,
        isNull,
      );
      await tutupLayar(tester, wadah);
    },
  );
}
