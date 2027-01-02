import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/fitur/pelayaran/kartu_ringkas_pelayaran.dart';

void main() {
  final berangkat = DateTime.utc(2027, 1, 1, 6);
  final estimasi = DateTime.utc(2027, 1, 11, 6);

  test('mengembalikan null bila waktuBerangkat kosong', () {
    expect(
      hitungProgresPelayaran(
        waktuBerangkat: null,
        estimasiPulang: estimasi,
        sekarang: DateTime.utc(2027, 1, 5, 6),
      ),
      isNull,
    );
  });

  test('mengembalikan null bila estimasiPulang <= waktuBerangkat', () {
    expect(
      hitungProgresPelayaran(
        waktuBerangkat: berangkat,
        estimasiPulang: berangkat,
        sekarang: DateTime.utc(2027, 1, 2, 6),
      ),
      isNull,
    );
    expect(
      hitungProgresPelayaran(
        waktuBerangkat: berangkat,
        estimasiPulang: berangkat.subtract(const Duration(hours: 1)),
        sekarang: DateTime.utc(2027, 1, 2, 6),
      ),
      isNull,
    );
  });

  test('menjepit ke 0 bila sekarang < waktuBerangkat', () {
    expect(
      hitungProgresPelayaran(
        waktuBerangkat: berangkat,
        estimasiPulang: estimasi,
        sekarang: berangkat.subtract(const Duration(hours: 3)),
      ),
      0.0,
    );
  });

  test('menghitung rasio tengah dengan akurat', () {
    expect(
      hitungProgresPelayaran(
        waktuBerangkat: berangkat,
        estimasiPulang: estimasi,
        sekarang: DateTime.utc(2027, 1, 6, 6),
      ),
      closeTo(0.5, 1e-9),
    );
    expect(
      hitungProgresPelayaran(
        waktuBerangkat: berangkat,
        estimasiPulang: estimasi,
        sekarang: DateTime.utc(2027, 1, 3, 18),
      ),
      closeTo(0.25, 1e-9),
    );
  });

  test('menjepit ke 1 bila sekarang > estimasiPulang', () {
    expect(
      hitungProgresPelayaran(
        waktuBerangkat: berangkat,
        estimasiPulang: estimasi,
        sekarang: estimasi.add(const Duration(days: 2)),
      ),
      1.0,
    );
  });
}
