import 'package:domain/domain.dart';
import 'package:test/test.dart';

/// Nomor uji mengikuti SRS-F11 dan SRS-F07.
void main() {
  Keuangan hitung({
    bool ditutup = false,
    List<PenjualanDihitung> penjualan = const [],
    List<BiayaDihitung> biaya = const [],
    List<BiayaDihitung> perawatan = const [],
  }) => hitungKeuangan(
    idPelayaran: 'p1',
    ditutup: ditutup,
    penjualan: penjualan,
    biaya: biaya,
    perawatan: perawatan,
  );

  /// 5.000 kg dengan harga Rp30.000.
  const seratusLimaPuluhJuta = (
    jumlahX100: 500000,
    hargaPerKg: 30000,
    total: 150000000,
  );

  test('uji 1: 150 jt − 55 jt − 5 jt = 90 jt', () {
    final hasil = hitung(
      penjualan: [seratusLimaPuluhJuta],
      biaya: [
        (idPelayaran: 'p1', jumlah: 50000000),
        (idPelayaran: 'p1', jumlah: 5000000),
      ],
      perawatan: [(idPelayaran: 'p1', jumlah: 5000000)],
    );

    expect(hasil.pendapatan, 150000000);
    expect(hasil.biayaOperasional, 55000000);
    expect(hasil.biayaPerawatan, 5000000);
    expect(hasil.labaRugi, 90000000);
    expect(hasil.perluDicek, isFalse);
  });

  test('uji 2: tanpa pelayaran menjadi biaya umum dan tidak mengurangi', () {
    final hasil = hitung(
      penjualan: [seratusLimaPuluhJuta],
      biaya: [(idPelayaran: null, jumlah: 3200000)],
      perawatan: [(idPelayaran: null, jumlah: 800000)],
    );

    expect(hasil.biayaUmum, 4000000);
    expect(hasil.labaRugi, 150000000);
  });

  test('uji 3: final hanya bila pelayarannya sudah ditutup', () {
    expect(hitung().isFinal, isFalse);
    expect(hitung(ditutup: true).isFinal, isTrue);
  });

  test('SRS-F07 uji 3: perawatan bertaut mengurangi laba', () {
    final hasil = hitung(perawatan: [(idPelayaran: 'p1', jumlah: 2750000)]);

    expect(hasil.biayaPerawatan, 2750000);
    expect(hasil.labaRugi, -2750000);
    expect(hasil.biayaUmum, 0);
  });

  test('biaya pelayaran lain dilewati', () {
    final hasil = hitung(
      biaya: [(idPelayaran: 'p2', jumlah: 1000000)],
      perawatan: [(idPelayaran: 'p2', jumlah: 1000000)],
    );

    expect(hasil.labaRugi, 0);
    expect(hasil.biayaUmum, 0);
  });

  test('total yang tidak cocok dihitung ulang dan ditandai', () {
    final hasil = hitung(
      penjualan: [(jumlahX100: 50000, hargaPerKg: 22000, total: 10000000)],
    );

    expect(hasil.pendapatan, 11000000);
    expect(hasil.perluDicek, isTrue);
  });

  test('total yang belum dihitung bukan kesalahan', () {
    final hasil = hitung(
      penjualan: [(jumlahX100: 50000, hargaPerKg: 22000, total: null)],
    );

    expect(hasil.pendapatan, 11000000);
    expect(hasil.perluDicek, isFalse);
  });

  test('total penjualan dibulatkan ke rupiah terdekat', () {
    // 1,25 kg × Rp10.001 = Rp12.501,25 dan 1,5 kg × Rp10.001 = Rp15.001,5.
    expect(hitungTotalPenjualan(jumlahX100: 125, hargaPerKg: 10001), 12501);
    expect(hitungTotalPenjualan(jumlahX100: 150, hargaPerKg: 10001), 15002);
  });
}
