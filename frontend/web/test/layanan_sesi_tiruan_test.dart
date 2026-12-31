import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku_web/data/galat.dart';
import 'package:nelayanku_web/data/layanan_sesi_tiruan.dart';

void main() {
  late DateTime sekarang;
  late LayananSesiTiruan layanan;

  setUp(() {
    sekarang = DateTime.utc(2026, 12, 30, 8);
    layanan = LayananSesiTiruan(jeda: Duration.zero, jam: () => sekarang);
  });

  Future<String?> kodeGalat(String nama, String sandi) async {
    try {
      await layanan.masuk(namaPengguna: nama, kataSandi: sandi);
      return null;
    } on GalatLayanan catch (galat) {
      return galat.kode;
    }
  }

  test('hanya Admin yang diterima', () async {
    expect(await kodeGalat('admin.sistem', 'sandi contoh'), isNull);
    expect(
      await kodeGalat('sutrisno.nakhoda', 'sandi contoh'),
      'PLATFORM_TIDAK_SESUAI',
    );
    expect(await kodeGalat('tidak.ada', 'sandi contoh'), 'KREDENSIAL_SALAH');
  });

  test('muat ulang selalu meminta login', () async {
    expect(await kodeGalat('admin.sistem', 'sandi contoh'), isNull);

    expect(await layanan.pulihkan(), isNull);
  });

  test('login selalu ditolak di build rilis', () async {
    layanan = LayananSesiTiruan(jeda: Duration.zero, rilis: true);

    expect(
      await kodeGalat('admin.sistem', 'sandi contoh'),
      'LOGIN_BELUM_TERSEDIA',
    );
  });

  test('gagal kelima mengunci akun selama 15 menit', () async {
    for (var i = 1; i <= 4; i++) {
      expect(await kodeGalat('admin.sistem', 'salah'), 'KREDENSIAL_SALAH');
    }
    expect(await kodeGalat('admin.sistem', 'salah'), 'AKUN_TERKUNCI');

    sekarang = sekarang.add(const Duration(minutes: 14, seconds: 59));
    expect(await kodeGalat('admin.sistem', 'sandi contoh'), 'AKUN_TERKUNCI');

    sekarang = sekarang.add(const Duration(seconds: 1));
    expect(await kodeGalat('admin.sistem', 'sandi contoh'), isNull);
  });
}
