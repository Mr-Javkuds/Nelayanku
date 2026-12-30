import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku_web/data/akun.dart';
import 'package:nelayanku_web/data/galat.dart';
import 'package:nelayanku_web/data/layanan_akun_tiruan.dart';

void main() {
  test('panjang sandi baru dihitung per byte', () {
    const terlaluPanjang = 'Kata sandi terlalu panjang.';

    expect(periksaSandiBaru('a' * 7), 'Kata sandi minimal 8 karakter.');
    expect(periksaSandiBaru('a' * 8), isNull);
    expect(periksaSandiBaru('a' * 72), isNull);
    expect(periksaSandiBaru('a' * 73), terlaluPanjang);

    // Huruf beraksen memakan 2 byte.
    expect(periksaSandiBaru('é' * 36), isNull);
    expect(periksaSandiBaru('é' * 37), terlaluPanjang);
  });

  test('batas panjang nama pengguna dan nama lengkap', () {
    const galatPengguna = 'Nama pengguna harus 4–50 karakter.';

    expect(periksaNamaPengguna(''), 'Nama pengguna wajib diisi.');
    expect(periksaNamaPengguna('a' * 3), galatPengguna);
    expect(periksaNamaPengguna('a' * 4), isNull);
    expect(periksaNamaPengguna('a' * 50), isNull);
    expect(periksaNamaPengguna('a' * 51), galatPengguna);

    expect(periksaNamaLengkap(''), 'Nama lengkap wajib diisi.');
    expect(periksaNamaLengkap('a' * 100), isNull);
    expect(
      periksaNamaLengkap('a' * 101),
      'Nama lengkap maksimal 100 karakter.',
    );
  });

  test('semua permintaan akun ditolak di build rilis', () async {
    const id = '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2002';
    const idKapal = '5b1d7a52-0c1e-4c55-8a3c-2f6b9d0e1003';
    final layanan = LayananAkunTiruan(jeda: Duration.zero, rilis: true);
    final ditolak = throwsA(
      isA<GalatLayanan>().having((g) => g.kode, 'kode', 'AKUN_BELUM_TERSEDIA'),
    );

    await expectLater(layanan.daftar(), ditolak);
    await expectLater(layanan.ringkasan(), ditolak);
    await expectLater(layanan.lihat(id), ditolak);
    await expectLater(layanan.pilihanKapal(), ditolak);
    await expectLater(
      layanan.buat((
        namaPengguna: 'agus.pengelola',
        namaLengkap: 'Agus Setiawan',
        sandiAwal: 'sandi contoh',
        peran: Peran.pengelola,
        idKapal: null,
      )),
      ditolak,
    );
    await expectLater(layanan.ubahAktif(id, aktif: false), ditolak);
    await expectLater(layanan.ubahKapal(id, idKapal: idKapal), ditolak);
    await expectLater(
      layanan.resetSandi(id, sandiBaru: 'sandi contoh'),
      ditolak,
    );
  });
}
