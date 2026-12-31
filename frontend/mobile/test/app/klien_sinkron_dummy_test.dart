import 'package:api_client/api_client.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/klien_sinkron_dummy.dart';

void main() {
  test(
    'server dummy terjangkau dan menerima semua operasi berurutan',
    () async {
      const klien = KlienSinkronDummy();

      expect(await klien.cekServer(), isTrue);
      final hasil = await klien.kirimPerubahan([
        {'id_operasi': 'op-1'},
        {'id_operasi': 'op-2'},
      ]);
      expect(hasil.map((h) => h.idOperasi), ['op-1', 'op-2']);
      expect(hasil.every((h) => h.hasil == api.StatusOperasi.diterima), isTrue);
    },
  );

  // Syarat lengkapnya diuji di klien_login_dummy_test.dart.
  test('dev debug memakai dummy, kecuali alamat server diisi', () {
    bool dummy(String alamat) => pilihKlienSinkron(
      'dev',
      true,
      alamat,
      () => api.KlienSinkron(
        alamatServer: 'https://server.example',
        platform: api.PlatformLogin.android,
      ),
    ) is KlienSinkronDummy;

    expect(dummy(''), isTrue);
    expect(dummy('https://server.example'), isFalse);
  });
}
