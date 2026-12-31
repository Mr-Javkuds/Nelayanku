import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/fitur/perawatan/layanan_perawatan_tiruan.dart';
import 'package:nelayanku/fitur/perawatan/perawatan.dart';

import 'bantuan_perawatan.dart';

/// Nomor uji mengikuti SRS-F07.
void main() {
  Matcher ditolak(String pesan) => throwsA(
    isA<GalatCatatan>().having((galat) => galat.pesan, 'pesan', pesan),
  );

  LayananPerawatanPalsu layananDengan(List<CatatanPerawatan> catatan) =>
      LayananPerawatanPalsu(isi: (catatan: catatan, pelayaranAktif: null));

  test('uji 1 dan 2: deskripsi kosong dan biaya negatif ditolak', () async {
    final layanan = layananDengan(const []);

    await expectLater(
      layanan.catat(buatIsian(deskripsi: '  ')),
      ditolak('Deskripsi wajib diisi.'),
    );
    await expectLater(
      layanan.catat(buatIsian(biaya: -1)),
      ditolak('Biaya tidak boleh negatif.'),
    );
    expect((await layanan.muat()).catatan, isEmpty);
  });

  test('terjadwal dari yang terdekat, riwayat dari yang terbaru', () {
    CatatanPerawatan buat(String id, int hari, StatusPerawatan status) => (
      idLokal: id,
      isian: buatIsian(tanggal: DateTime(2026, 12, hari), status: status),
    );
    final semua = [
      buat('j2', 20, StatusPerawatan.terjadwal),
      buat('r1', 1, StatusPerawatan.selesai),
      buat('j1', 10, StatusPerawatan.terjadwal),
      buat('r2', 5, StatusPerawatan.selesai),
    ];

    expect(
      [for (final satu in perawatanTerjadwal(semua)) satu.idLokal],
      ['j1', 'j2'],
    );
    expect(
      [for (final satu in riwayatPerawatan(semua)) satu.idLokal],
      ['r2', 'r1'],
    );
  });

  test('jadwal berikutnya harus setelah tanggal perawatan', () {
    final tanggal = DateTime(2026, 12, 24);
    const pesan = 'Jadwal berikutnya harus setelah tanggal perawatan.';

    expect(periksaJadwal(tanggal, DateTime(2026, 12, 23)), pesan);
    expect(periksaJadwal(tanggal, tanggal), pesan);
    expect(periksaJadwal(tanggal, DateTime(2026, 12, 25)), isNull);
    expect(periksaJadwal(tanggal, null), isNull);
  });

  test('perawatan di pelayaran yang sudah ditutup terkunci', () async {
    final layanan = layananDengan([
      (idLokal: idServis, isian: buatIsian(pelayaran: pelayaranDitutup)),
    ]);
    const pesan = 'Pelayaran sudah ditutup, datanya tidak dapat diubah.';

    await expectLater(layanan.hapus(idServis), ditolak(pesan));
    await expectLater(layanan.ubah(idServis, buatIsian()), ditolak(pesan));
    expect((await layanan.muat()).catatan, hasLength(1));
  });

  test('semua permintaan ditolak di build rilis', () async {
    final layanan = LayananPerawatanTiruan(jeda: Duration.zero, rilis: true);
    final galat = throwsA(isA<GalatCatatan>());

    await expectLater(layanan.muat(), galat);
    await expectLater(layanan.catat(buatIsian()), galat);
    await expectLater(layanan.hapus(idServis), galat);
  });
}
