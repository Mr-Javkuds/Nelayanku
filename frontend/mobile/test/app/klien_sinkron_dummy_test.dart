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

  test('dummy hanya dipilih pada dev, debug, dan alamat kosong', () {
    bool dummy(String? flavor, bool debug, String alamat) => pilihKlienSinkron(
      flavor,
      debug,
      alamat,
      () => api.KlienSinkron(
        alamatServer: 'https://server.example',
        platform: api.PlatformLogin.android,
      ),
    ) is KlienSinkronDummy;

    expect(dummy('dev', true, ''), isTrue);
    expect(dummy('demo', true, ''), isFalse);
    expect(dummy('prod', true, ''), isFalse);
    expect(dummy(null, true, ''), isFalse);
    expect(dummy('dev', false, ''), isFalse);
    expect(dummy('dev', true, 'https://server.example'), isFalse);
  });
}
