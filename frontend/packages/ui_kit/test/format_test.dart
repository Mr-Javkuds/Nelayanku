import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  test('rupiah tanpa spasi dengan titik ribuan', () {
    expect(formatRupiah(0), 'Rp0');
    expect(formatRupiah(999), 'Rp999');
    expect(formatRupiah(148500000), 'Rp148.500.000');
    expect(formatRupiah(-5000000), '−Rp5.000.000');
  });

  test('berat perseratus kg ditulis dengan koma', () {
    expect(formatAngka(40000, desimal: 2), '400');
    expect(formatAngka(123450, desimal: 2), '1.234,5');
    expect(formatAngka(5, desimal: 2), '0,05');
  });

  test('isi kolom dibaca menjadi bilangan bulat', () {
    expect(bacaAngka('11.000.000'), 11000000);
    expect(bacaAngka('1.234,5', desimal: 2), 123450);
    expect(bacaAngka('0,05', desimal: 2), 5);
    expect(bacaAngka('400,', desimal: 2), 40000);
  });

  test('isi kosong atau bukan angka tidak dianggap nol', () {
    expect(bacaAngka(''), isNull);
    expect(bacaAngka('abc'), isNull);
    expect(bacaAngka(',', desimal: 2), isNull);
  });

  test('tanggal dan jam', () {
    final waktu = DateTime(2027, 1, 5, 5);
    expect(formatTanggal(waktu), '5 Jan 2027');
    expect(formatTanggalJam(waktu), '5 Jan 2027, 05.00');
  });

  group('titik ribuan selagi mengetik', () {
    TextEditingValue nilai(String teks, [int? kursor]) => TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: kursor ?? teks.length),
    );

    TextEditingValue ubah(
      TextEditingValue lama,
      TextEditingValue baru, {
      int desimal = 0,
    }) => PemformatAngka(desimal: desimal).formatEditUpdate(lama, baru);

    test('menambah angka', () {
      expect(ubah(nilai('100'), nilai('1000')), nilai('1.000'));
      expect(ubah(nilai('0'), nilai('05')), nilai('5'));
    });

    test('huruf dan tanda lain ditolak', () {
      expect(ubah(nilai('12'), nilai('12a')).text, '12');
      expect(ubah(nilai('12'), nilai('12-')).text, '12');
    });

    test('menghapus titik ikut menghapus angka di kirinya', () {
      expect(ubah(nilai('1.000', 2), nilai('1000', 1)).text, '0');
      expect(ubah(nilai('12.500', 3), nilai('12500', 2)), nilai('1.500', 2));
    });

    test('mengetik di tengah tidak melempar kursor ke ujung', () {
      expect(ubah(nilai('1.500', 1), nilai('12.500', 2)), nilai('12.500', 3));
    });

    test('titik dari papan ketik menjadi koma bila boleh desimal', () {
      expect(ubah(nilai('12'), nilai('12.'), desimal: 2).text, '12,');
      expect(ubah(nilai('12'), nilai('12.')).text, '12');
    });

    test('angka di belakang koma dibatasi', () {
      expect(ubah(nilai('1,25'), nilai('1,255'), desimal: 2).text, '1,25');
      expect(ubah(nilai('1,2'), nilai('1,2,'), desimal: 2).text, '1,2');
    });

    test('angka terlalu panjang ditolak', () {
      final lama = nilai('999.999.999.999');
      expect(ubah(lama, nilai('999.999.999.9999')), lama);
    });
  });
}
