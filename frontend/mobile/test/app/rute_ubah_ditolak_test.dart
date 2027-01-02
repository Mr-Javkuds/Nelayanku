import 'package:api_client/api_client.dart' as api;
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/klien_sinkron_dummy.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/biaya/biaya.dart';
import 'package:nelayanku/fitur/hasil/hasil.dart';
import 'package:ui_kit/ui_kit.dart';

import '../fitur/biaya/bantuan_biaya.dart' show buatBiaya, kolom, tekan;
import '../fitur/pelayaran/bantuan_pelayaran.dart';

/// Server tiruan yang menolak biaya Rp100 dan jenis ikan bernama Tongkol.
class _KlienMenolak extends KlienSinkronDummy {
  final terkirim = <Map<String, dynamic>>[];

  @override
  Future<List<api.HasilOperasi>> kirimPerubahan(
    List<Map<String, dynamic>> operasi, {
    String? token,
  }) async {
    terkirim.addAll(operasi);
    return [
      for (final o in operasi)
        if ((o['data'] as Map?)?['jumlah'] == 100)
          api.HasilOperasi(
            idOperasi: o['id_operasi'] as String,
            hasil: api.StatusOperasi.ditolak,
            kode: 'ISIAN_TIDAK_SAH',
            pesan: 'Jumlah terlalu kecil.',
            dataServer: null,
          )
        else if ((o['data'] as Map?)?['nama_ikan'] == 'Tongkol')
          api.HasilOperasi(
            idOperasi: o['id_operasi'] as String,
            hasil: api.StatusOperasi.ditolak,
            kode: 'NAMA_IKAN_DIPAKAI',
            pesan: 'Jenis ikan sudah ada.',
            dataServer: null,
          )
        else if ((o['data'] as Map?)?['lokasi'] == 'Pelabuhan Lama')
          api.HasilOperasi(
            idOperasi: o['id_operasi'] as String,
            hasil: api.StatusOperasi.ditolak,
            kode: 'ISIAN_TIDAK_SAH',
            pesan: 'Nama pelabuhan ditolak.',
            dataServer: null,
          )
        else
          ...await super.kirimPerubahan([o]),
    ];
  }
}

ItemAntreanSinkron _item(
  EntitasSinkron entitas, [
  OperasiSinkron operasi = OperasiSinkron.ubah,
]) => ItemAntreanSinkron(
  nomorUrut: 1,
  idOperasi: 'op',
  entitas: entitas,
  operasi: operasi,
  idLokal: 'x',
  data: '{"id_lokal_pelayaran":"p1"}',
  waktuPerubahan: DateTime.utc(2027),
  status: StatusSinkron.ditolak,
);

void main() {
  test('tiap jenis data membuka layarnya', () {
    const alamat = {
      EntitasSinkron.biaya: '/nelayan/biaya/x',
      EntitasSinkron.pembelian: '/nelayan/pembelian/x',
      EntitasSinkron.perbekalan: '/nelayan/perbekalan/x',
      EntitasSinkron.perawatan: '/nelayan/perawatan/x',
      EntitasSinkron.tangkapan: '/nelayan/tangkapan',
      EntitasSinkron.penjualan: '/nelayan/tangkapan',
      EntitasSinkron.jenisIkan: '/nelayan/tangkapan?jenis=x',
      EntitasSinkron.checklist: '/nelayan/pelayaran/p1/checklist',
      EntitasSinkron.persinggahan: '/nelayan/pelayaran/p1/persinggahan?ubah=x',
      EntitasSinkron.estimasi: '/nelayan/pelayaran/p1/estimasi?perbaiki=op',
    };
    for (final jenis in EntitasSinkron.values) {
      // Pelayaran tidak punya layar ubah.
      expect(ruteUbah(_item(jenis)), alamat[jenis], reason: jenis.nilai);
      expect(ruteUbah(_item(jenis, OperasiSinkron.buat)), alamat[jenis]);
      expect(ruteUbah(_item(jenis, OperasiSinkron.hapus)), isNull);
    }
    final khusus = _item(EntitasSinkron.jenisIkan).copyWith(idLokal: 'a&b=1#c');
    final alamatKhusus = ruteUbah(khusus)!;
    expect(alamatKhusus, '/nelayan/tangkapan?jenis=a%26b%3D1%23c');
    expect(Uri.parse(alamatKhusus).queryParameters['jenis'], 'a&b=1#c');
  });

  testWidgets('biaya ditolak, diubah dari daftar, lalu terkirim', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.reset);
    FlutterSecureStorage.setMockInitialValues({});
    final klien = _KlienMenolak();
    final wadah = buatWadah(klien: klien);
    await wadah
        .read(layananBiayaProvider)
        .catat(buatBiaya('', jumlah: 100).isian);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    wadah.read(ruterProvider).go('/nelayan/sinkron');
    await tester.pumpAndSettle();

    await tekan(tester, find.text('Jumlah terlalu kecil.'));
    await tester.enterText(kolom('Jumlah (Rp)'), '5000');
    await tekan(tester, find.text('Simpan'));

    // Kembali ke Sinkron: barisnya hilang dan isi barunya sudah terkirim.
    expect(find.text('Semua data sudah terkirim.'), findsOneWidget);
    expect(find.text('Perlu diperbaiki'), findsNothing);
    final [ditolak, buat, ...] = klien.terkirim;
    expect(buat['operasi'], 'buat');
    expect(buat['id_lokal'], ditolak['id_lokal']);
    expect(buat['id_operasi'], isNot(ditolak['id_operasi']));
    expect((buat['data'] as Map)['jumlah'], 5000);
    await tutupLayar(tester, wadah);
  });

  testWidgets('jenis ikan ditolak, diubah dari daftar, lalu terkirim', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.reset);
    FlutterSecureStorage.setMockInitialValues({});
    final klien = _KlienMenolak();
    final wadah = buatWadah(klien: klien);
    await wadah.read(layananHasilProvider).tambahJenis(nama: 'Tongkol');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    wadah.read(ruterProvider).go('/nelayan/sinkron');
    await tester.pumpAndSettle();

    await tekan(tester, find.text('Jenis ikan sudah ada.'));
    expect(find.text('Ubah jenis ikan'), findsOneWidget);
    await tester.enterText(kolom('Nama ikan'), 'Tongkol Putih');
    await tekan(tester, find.text('Simpan'));

    expect(find.text('Semua data sudah terkirim.'), findsOneWidget);
    expect(find.text('Perlu diperbaiki'), findsNothing);
    final [ditolak, buat, ...] = klien.terkirim;
    expect(buat['operasi'], 'buat');
    expect(buat['id_lokal'], ditolak['id_lokal']);
    expect(buat['id_operasi'], isNot(ditolak['id_operasi']));
    expect((buat['data'] as Map)['nama_ikan'], 'Tongkol Putih');
    await tutupLayar(tester, wadah);
  });

  testWidgets('persinggahan ditolak, diubah dari Sinkron, lalu terkirim', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.reset);
    FlutterSecureStorage.setMockInitialValues({});
    final klien = _KlienMenolak();
    final wadah = buatWadah(klien: klien);
    final db = wadah.read(databaseLokalProvider);
    final sesi = buatSesi('1');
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
    await db.catatPersinggahan(
      idLokalPelayaran: 'p1',
      lokasi: 'Pelabuhan Lama',
      tglTiba: berangkat,
      waktuPerubahan: sekarang.toUtc(),
      sesi: sesi,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    wadah.read(ruterProvider).go('/nelayan/sinkron');
    await tester.pumpAndSettle();

    await tekan(tester, find.text('Nama pelabuhan ditolak.'));
    expect(find.text('Ubah persinggahan'), findsOneWidget);
    await tester.enterText(kolom('Lokasi pelabuhan'), 'Pelabuhan Baru');
    await tekan(tester, find.text('Simpan perubahan'));

    expect(find.text('Semua data sudah terkirim.'), findsOneWidget);
    expect(find.text('Perlu diperbaiki'), findsNothing);
    final [ditolak, buat, ...] = klien.terkirim;
    expect(buat['operasi'], 'buat');
    expect(buat['id_lokal'], ditolak['id_lokal']);
    expect(buat['id_operasi'], isNot(ditolak['id_operasi']));
    expect((buat['data'] as Map)['lokasi'], 'Pelabuhan Baru');
    await tutupLayar(tester, wadah);
  });

  test('ruteUbah persinggahan aman saat data null, rusak, atau tanpa id', () {
    ItemAntreanSinkron buatItem(String? data) => ItemAntreanSinkron(
      nomorUrut: 1,
      idOperasi: 'op-1',
      entitas: EntitasSinkron.persinggahan,
      operasi: OperasiSinkron.buat,
      idLokal: 's-1',
      data: data,
      waktuPerubahan: DateTime.utc(2027),
      status: StatusSinkron.ditolak,
    );

    expect(ruteUbah(buatItem(null)), isNull);
    expect(ruteUbah(buatItem('{rusak')), isNull);
    expect(ruteUbah(buatItem('{"id_lokal_pelayaran":""}')), isNull);
    expect(ruteUbah(buatItem('{}')), isNull);
    expect(
      ruteUbah(buatItem('{"id_lokal_pelayaran":"p1"}')),
      '/nelayan/pelayaran/p1/persinggahan?ubah=s-1',
    );
  });

  testWidgets(
    'estimasi ditolak saat Berlayar membuka layar perbarui estimasi',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 1200);
      addTearDown(tester.view.reset);
      FlutterSecureStorage.setMockInitialValues({});
      final wadah = buatWadah();
      final db = wadah.read(databaseLokalProvider);
      final sesi = buatSesi('1');
      final sekarang = DateTime.now();
      await db
          .into(db.pelayaran)
          .insert(
            PelayaranCompanion.insert(
              idLokal: 'p1',
              idKapal: 'kapal-1',
              status: 'Berlayar',
              tglRencanaBerangkat: '2026-12-01',
              waktuBerangkat: Value(DateTime.utc(2026, 12, 1)),
              estimasiPulang: DateTime.utc(2026, 12, 20),
            ),
          );
      await db.ubahEstimasiPelayaran(
        idLokalPelayaran: 'p1',
        estimasiBaru: DateTime.utc(2026, 12, 25),
        alasan: 'Cuaca buruk',
        waktuPerubahan: sekarang.toUtc(),
        sesi: sesi,
      );
      final op = (await db.ambilAntreanMenunggu()).single;
      await db.terapkanHasilSync([
        HasilSinkronOperasi.ditolak(
          op.idOperasi,
          pesanPenolakan: 'Estimasi ditolak server.',
        ),
      ]);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
      );
      wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
      wadah.read(ruterProvider).go('/nelayan/sinkron');
      await tester.pumpAndSettle();

      expect(find.text('Buang data ini'), findsNothing);
      expect(await db.hitungDitolakPelayaran('p1'), 1);
      await tekan(tester, find.text('Estimasi ditolak server.'));
      expect(find.widgetWithText(BarAtas, 'Perbarui estimasi'), findsOneWidget);

      tester
          .widget<IsianTanggal>(find.byType(IsianTanggal))
          .onPilih(DateTime(2026, 12, 28));
      await tester.enterText(find.byType(TextField), 'Cuaca membaik');
      await tekan(tester, find.text('Simpan'));

      expect(await db.ambilAntreanDitolak(sesi: sesi), isEmpty);
      expect(await db.hitungDitolakPelayaran('p1'), 0);
      expect(find.text('Estimasi ditolak server.'), findsNothing);
      final riwayat = await db.select(db.riwayat).get();
      expect(riwayat, hasLength(1));
      expect(riwayat.single.idLokal, op.idLokal);
      expect(riwayat.single.alasan, 'Cuaca membaik');
      await tutupLayar(tester, wadah);
    },
  );
}
