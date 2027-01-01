import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/fitur/perbekalan/layanan_perbekalan_tiruan.dart';
import 'package:nelayanku/fitur/perbekalan/perbekalan.dart';

import 'bantuan_perbekalan.dart';

/// Nomor uji mengikuti SRS-F10.
void main() {
  Matcher ditolak(String pesan) => throwsA(
    isA<GalatPerbekalan>().having((galat) => galat.pesan, 'pesan', pesan),
  );

  LayananPerbekalanPalsu layananDenganStok(int stokX100) =>
      LayananPerbekalanPalsu(
        isi: (
          item: [buatItem(stokX100: stokX100)],
          pembelian: const [],
          pelayaranAktif: null,
        ),
      );

  Future<int> stok(LayananPerbekalan layanan) async =>
      (await layanan.muat()).item.first.stokX100;

  test('uji 1: penyesuaian tanpa alasan ditolak', () async {
    final layanan = layananDenganStok(5000);

    await expectLater(
      layanan.sesuaikanStok(idSolar, stokBaruX100: 100, alasan: '  '),
      ditolak('Alasan penyesuaian wajib diisi.'),
    );
    expect(await stok(layanan), 5000);
  });

  test('uji 2: stok negatif ditolak', () async {
    final layanan = layananDenganStok(5000);

    await expectLater(
      layanan.sesuaikanStok(idSolar, stokBaruX100: -1, alasan: 'Tumpah'),
      ditolak('Stok tidak boleh negatif.'),
    );
    await expectLater(
      layanan.tambahItem(buatItem().isian, stokAwalX100: -1),
      ditolak('Stok tidak boleh negatif.'),
    );
    expect(await stok(layanan), 5000);
  });

  test('uji 3: stok sama dengan atau di bawah minimum ditandai', () {
    expect(stokRendah(buatItem(stokX100: 99, minimumX100: 100)), isTrue);
    expect(stokRendah(buatItem(stokX100: 100, minimumX100: 100)), isTrue);
    expect(stokRendah(buatItem(stokX100: 101, minimumX100: 100)), isFalse);
  });

  test('uji 4 dan 5: pembelian menambah stok, lalu diubah', () async {
    final layanan = layananDenganStok(5000);

    await layanan.catatPembelian(buatIsian());
    expect(await stok(layanan), 15000);
    final pembelian = (await layanan.muat()).pembelian.single;

    await layanan.ubahPembelian(
      pembelian.idLokal,
      buatIsian(kuantitasX100: 8000),
    );
    expect(await stok(layanan), 13000);
    expect((await layanan.muat()).pembelian.single.isian.kuantitasX100, 8000);
  });

  test('uji 6: pembelian yang membuat stok negatif tidak terhapus', () async {
    final layanan = layananDenganStok(0);
    await layanan.catatPembelian(buatIsian());
    await layanan.sesuaikanStok(idSolar, stokBaruX100: 3000, alasan: 'Dipakai');
    final id = (await layanan.muat()).pembelian.single.idLokal;

    await expectLater(
      layanan.hapusPembelian(id),
      ditolak('Stok Solar tinggal 30 liter. Sesuaikan stok lebih dulu.'),
    );
    expect(await stok(layanan), 3000);
    expect((await layanan.muat()).pembelian, hasLength(1));
  });

  test('pembelian pindah item memindahkan stoknya', () {
    final hasil = terapkanPembelian(
      [buatItem(stokX100: 10000), buatItem(id: idEsBalok, stokX100: 0)],
      lama: buatIsian(),
      baru: buatIsian(idItem: idEsBalok, kuantitasX100: 2000),
    );

    expect([for (final item in hasil) item.stokX100], [0, 2000]);
  });

  test('item yang punya pembelian tidak bisa dihapus (SYS-DATA-2)', () async {
    final layanan = layananDenganStok(5000);
    await layanan.catatPembelian(buatIsian());

    await expectLater(
      layanan.hapusItem(idSolar),
      ditolak('Solar sudah dipakai dan tidak bisa dihapus.'),
    );

    final id = (await layanan.muat()).pembelian.single.idLokal;
    await layanan.hapusPembelian(id);
    await layanan.hapusItem(idSolar);
    expect((await layanan.muat()).item, isEmpty);
  });

  test('pembelian di pelayaran yang sudah ditutup terkunci', () async {
    const pelayaran = (idLokal: 'p1', kode: 'PLY-2026-013', ditutup: true);
    final layanan = LayananPerbekalanPalsu(
      isi: (
        item: [buatItem(stokX100: 20000)],
        pembelian: [
          (idLokal: idPembelian, isian: buatIsian(pelayaran: pelayaran)),
        ],
        pelayaranAktif: null,
      ),
    );
    const pesan = 'Pelayaran sudah ditutup, datanya tidak dapat diubah.';

    await expectLater(layanan.hapusPembelian(idPembelian), ditolak(pesan));
    await expectLater(
      layanan.ubahPembelian(idPembelian, buatIsian()),
      ditolak(pesan),
    );
    expect(await stok(layanan), 20000);
  });

  test('total dibulatkan ke rupiah terdekat', () {
    expect(totalPembelian(kuantitasX100: 3000, hargaSatuan: 25000), 750000);
    expect(totalPembelian(kuantitasX100: 50, hargaSatuan: 25001), 12501);
    expect(totalPembelian(kuantitasX100: 33, hargaSatuan: 1), 0);
    expect(totalPembelian(kuantitasX100: 0, hargaSatuan: 25000), 0);
    // Tanpa pemeriksaan, hasil kalinya melewati batas dan menjadi negatif.
    expect(
      totalPembelian(kuantitasX100: 99999999999999, hargaSatuan: 999999999999),
      isNull,
    );
  });

  test('semua permintaan ditolak di build rilis', () async {
    final layanan = LayananPerbekalanTiruan(jeda: Duration.zero, rilis: true);
    final galat = throwsA(isA<GalatPerbekalan>());

    await expectLater(layanan.muat(), galat);
    await expectLater(
      layanan.tambahItem(buatItem().isian, stokAwalX100: 0),
      galat,
    );
    await expectLater(layanan.catatPembelian(buatIsian()), galat);
  });
}
