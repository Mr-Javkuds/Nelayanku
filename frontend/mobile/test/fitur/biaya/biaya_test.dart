import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/fitur/biaya/biaya.dart';
import 'package:nelayanku/fitur/biaya/layanan_biaya_tiruan.dart';
import 'package:nelayanku/fitur/perbekalan/layanan_perbekalan_tiruan.dart';

import 'bantuan_biaya.dart';

/// Nomor uji mengikuti SRS-F11.
void main() {
  const PelayaranCatatan aktif = (
    idLokal: 'p2',
    kode: 'PLY-2026-014',
    ditutup: false,
  );

  Matcher ditolak(String pesan) => throwsA(
    isA<GalatCatatan>().having((galat) => galat.pesan, 'pesan', pesan),
  );

  LayananBiayaPalsu layananDengan(List<CatatanBiaya> catatan) =>
      LayananBiayaPalsu(isi: (catatan: catatan, pelayaranAktif: aktif));

  test('uji 2: biaya umum tidak masuk ke pelayaran', () {
    final kelompok = kelompokkanBiaya((
      catatan: [
        buatBiaya('lama', tanggal: DateTime(2026, 7), pelayaran: aktif),
        buatBiaya('umum', jumlah: 3200000),
        buatBiaya('baru', tanggal: DateTime(2026, 12), pelayaran: aktif),
        buatBiaya('lain', pelayaran: pelayaranDitutup),
      ],
      pelayaranAktif: aktif,
    ));
    List<String> id(List<CatatanBiaya> catatan) => [
      for (final satu in catatan) satu.idLokal,
    ];

    expect(id(kelompok.pelayaranIni), ['baru', 'lama']);
    expect(id(kelompok.umum), ['umum']);
    expect(id(kelompok.pelayaranLain), ['lain']);
    expect(totalBiaya(kelompok.pelayaranIni), 200000);
    expect(totalBiaya(const []), 0);
  });

  test('pembelian perbekalan menjadi biaya kategori Perbekalan', () {
    final biaya = biayaPembelian(LayananPerbekalanTiruan.contoh).single;

    expect(biaya.pembelian, isTrue);
    expect(biaya.isian, (
      kategori: KategoriBiaya.perbekalan,
      tanggal: DateTime(2026, 12, 20),
      jumlah: 750000,
      keterangan: 'Beli Es balok 30 balok',
      pelayaran: LayananPerbekalanTiruan.pelayaranContoh,
    ));
  });

  test('jumlah 0 dan negatif ditolak', () async {
    final layanan = layananDengan(const []);
    const pesan = 'Jumlah harus lebih dari 0.';

    await expectLater(
      layanan.catat(buatBiaya('a', jumlah: 0).isian),
      ditolak(pesan),
    );
    await expectLater(
      layanan.catat(buatBiaya('a', jumlah: -1).isian),
      ditolak(pesan),
    );
    expect((await layanan.muat()).catatan, isEmpty);
  });

  test('biaya di pelayaran yang sudah ditutup terkunci', () async {
    final terkunci = buatBiaya('a', pelayaran: pelayaranDitutup);
    final layanan = layananDengan([terkunci]);
    const pesan = 'Pelayaran sudah ditutup, datanya tidak dapat diubah.';

    await expectLater(layanan.hapus('a'), ditolak(pesan));
    await expectLater(layanan.ubah('a', buatBiaya('a').isian), ditolak(pesan));
    await expectLater(layanan.catat(terkunci.isian), ditolak(pesan));
    expect((await layanan.muat()).catatan, hasLength(1));
  });

  test('semua permintaan ditolak di build rilis', () async {
    final layanan = LayananBiayaTiruan(jeda: Duration.zero, rilis: true);
    final galat = throwsA(isA<GalatCatatan>());

    await expectLater(layanan.muat(), galat);
    await expectLater(layanan.catat(buatBiaya('a').isian), galat);
    await expectLater(layanan.hapus(idSolar), galat);
  });
}
