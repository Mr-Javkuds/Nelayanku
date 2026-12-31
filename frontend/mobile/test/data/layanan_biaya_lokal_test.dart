import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/layanan_biaya_lokal.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/biaya/biaya.dart';

const PelayaranCatatan pelayaran = (idLokal: 'p1', kode: null, ditutup: false);

IsianBiaya isian({int jumlah = 50000, PelayaranCatatan? tautan}) => (
  kategori: KategoriBiaya.bahanBakar,
  tanggal: DateTime(2026, 7, 14),
  jumlah: jumlah,
  keterangan: ' Solar ',
  pelayaran: tautan,
);

void main() {
  late DatabaseLokal db;
  late LayananBiayaLokal layanan;

  setUp(() {
    db = DatabaseLokal.memori();
    layanan = LayananBiayaLokal(db);
  });
  tearDown(() => db.close());

  Matcher ditolak(String pesan) =>
      throwsA(isA<GalatCatatan>().having((g) => g.pesan, 'pesan', pesan));

  test('catat, ubah, hapus beserta antreannya', () async {
    await layanan.catat(isian());
    final id = (await layanan.muat()).catatan.single.idLokal;
    await layanan.ubah(id, isian(jumlah: 70000));
    expect((await layanan.muat()).catatan.single.isian.jumlah, 70000);
    await layanan.hapus(id);

    expect((await layanan.muat()).catatan, isEmpty);
    expect((await db.select(db.biaya).getSingle()).dihapusPada, isNotNull);
    final antrean = await db.ambilAntreanMenunggu();
    expect(antrean.map((a) => (a.entitas, a.operasi, a.idLokal)), [
      (EntitasSinkron.biaya, OperasiSinkron.buat, id),
      (EntitasSinkron.biaya, OperasiSinkron.ubah, id),
      (EntitasSinkron.biaya, OperasiSinkron.hapus, id),
    ]);
    expect(jsonDecode(antrean.first.data!), {
      'id_lokal_pelayaran': null,
      'kategori': 'Bahan bakar',
      'tanggal': '2026-07-14',
      'jumlah': 50000,
      'keterangan': 'Solar',
    });
    expect(antrean.last.data, isNull);
    await expectLater(layanan.hapus(id), ditolak('Data tidak ditemukan.'));
  });

  test('jumlah kurang dari 1 ditolak', () async {
    await expectLater(
      layanan.catat(isian(jumlah: 0)),
      ditolak('Jumlah harus lebih dari 0.'),
    );
    expect(await db.select(db.biaya).get(), isEmpty);
    expect(await db.ambilAntreanMenunggu(), isEmpty);
  });

  test('baris pembelian tidak dimuat, diubah, atau dihapus', () async {
    await db
        .into(db.biaya)
        .insert(
          BiayaCompanion.insert(
            idLokal: 'beli-1',
            kategori: 'Perbekalan',
            tanggal: '2026-07-14',
            jumlah: 1000,
            idLokalPerbekalan: const Value('es'),
          ),
        );

    expect((await layanan.muat()).catatan, isEmpty);
    final pesan = ditolak('Data tidak ditemukan.');
    await expectLater(layanan.ubah('beli-1', isian()), pesan);
    await expectLater(layanan.hapus('beli-1'), pesan);
  });

  test('pelayaran yang sudah ditutup ditolak, asal maupun tujuan', () async {
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p1',
            idKapal: 'k1',
            status: 'Berlayar',
            tglRencanaBerangkat: '2026-07-10',
            estimasiPulang: DateTime.utc(2026, 9),
          ),
        );
    await layanan.catat(isian(tautan: pelayaran));
    await layanan.catat(isian());
    final catatan = (await layanan.muat()).catatan;
    await db
        .update(db.pelayaran)
        .write(const PelayaranCompanion(status: Value('Selesai')));
    final sebelum = await db.select(db.biaya).get();

    final pesan = ditolak(pesanPelayaranDitutup);
    final tertaut = catatan.first.idLokal;
    final umum = catatan.last.idLokal;
    await expectLater(layanan.catat(isian(tautan: pelayaran)), pesan);
    await expectLater(layanan.ubah(tertaut, isian()), pesan);
    await expectLater(layanan.ubah(umum, isian(tautan: pelayaran)), pesan);
    await expectLater(layanan.hapus(tertaut), pesan);
    expect(await db.select(db.biaya).get(), sebelum);
    expect(await db.ambilAntreanMenunggu(), hasLength(2));
  });

  test('antrean gagal ditulis membatalkan perubahan data', () async {
    await layanan.catat(isian());
    final sebelum = await db.select(db.biaya).get();
    final id = sebelum.single.idLokal;
    await db.customStatement('DROP TABLE antrean_sinkron');

    await expectLater(layanan.catat(isian()), throwsA(anything));
    await expectLater(layanan.ubah(id, isian(jumlah: 1)), throwsA(anything));
    await expectLater(layanan.hapus(id), throwsA(anything));
    expect(await db.select(db.biaya).get(), sebelum);
  });
}
