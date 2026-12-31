import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart';
import 'package:nelayanku/fitur/kapal/layanan_kapal_tiruan.dart';

void main() {
  test('semua permintaan ditolak di build rilis', () async {
    final layanan = LayananKapalTiruan(jeda: Duration.zero, rilis: true);
    const profil = (
      namaKapal: 'KM Bahari',
      nomorRegistrasi: null,
      pangkalan: pangkalanBawaan,
      catatan: null,
    );

    await expectLater(layanan.daftar(), throwsA(isA<GalatKapal>()));
    await expectLater(layanan.buat(profil), throwsA(isA<GalatKapal>()));
    await expectLater(layanan.ubah('x', {}), throwsA(isA<GalatKapal>()));
  });
}
