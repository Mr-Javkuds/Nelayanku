import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/fitur/beranda_pengelola/beranda_pengelola.dart';
import 'package:nelayanku/fitur/beranda_pengelola/layanan_beranda_tiruan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';

import '../kapal/bantuan_kapal.dart' show LayananKapalPalsu, idJaya;
import '../pantauan/bantuan_pantauan.dart';

void main() {
  test('sapaan mengikuti jam', () {
    String sapa(int jam, [String? nama]) =>
        tulisSapaan(DateTime(2026, 12, 21, jam), nama);

    expect(sapa(3), 'Malam');
    expect(sapa(4), 'Pagi');
    expect(sapa(11), 'Siang');
    expect(sapa(15), 'Sore');
    expect(sapa(18, 'Budi Hartono'), 'Malam, Budi Hartono');
  });

  test('data dari hari lain ditulis tanggalnya', () {
    final pelayaran = buatDetail().pelayaran;
    String tulis(DateTime? terakhir) => tulisRingkasan(
      (
        sinkronTerakhir: terakhir,
        jumlahKapalTerlambat: 0,
        pelayaran: pelayaran,
        kasus: null,
        catatanTerbaru: null,
        persinggahanTerakhir: null,
        keuangan: null,
      ),
      sekarang: sekarang,
      terhubung: true,
    );

    expect(tulis(DateTime(2026, 12, 21, 7, 45)), 'data terakhir 07.45');
    expect(tulis(DateTime(2026, 12, 20, 7, 45)), 'data terakhir 20 Des 2026');
    expect(tulis(null), 'belum ada data');
  });

  test('data tiruan ditolak di build rilis', () async {
    final layanan = LayananBerandaTiruan(
      kapal: LayananKapalPalsu(),
      pantauan: LayananPantauanPalsu(),
      usulan: LayananUsulanPalsu(),
      sekarang: () => sekarang,
      rilis: true,
    );
    await expectLater(layanan.muat(idJaya), throwsA(isA<GalatCatatan>()));
  });
}
