import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/fitur/pantauan/layanan_pantauan_tiruan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';

import 'bantuan_pantauan.dart';

/// Mengirim satu pelayaran per halaman.
class _LayananBerhalaman extends LayananPantauanPalsu {
  @override
  Future<HalamanPelayaran> daftar(String idKapal, {String? kursor}) async {
    final semua = await super.daftar(idKapal);
    final urutan = int.parse(kursor ?? '0');
    return (
      data: [semua.data[urutan]],
      kursorBerikutnya: urutan + 1 < semua.data.length ? '${urutan + 1}' : null,
    );
  }
}

void main() {
  test('sisa hari dihitung dari tanggalnya, bukan jamnya', () {
    int sisa(DateTime tujuan) =>
        sisaHari(tujuan, DateTime(2026, 12, 21, 23, 59));

    expect(sisa(DateTime(2026, 12, 22)), 1);
    expect(sisa(DateTime(2026, 12, 21)), 0);
    expect(sisa(DateTime(2026, 11, 15, 23)), -36);
    expect(tulisSisaHari(7), 'H-7');
    expect(tulisSisaHari(0), 'hari ini');
    expect(tulisSisaHari(-36), 'lewat 36 hari');
  });

  test('kemajuan selalu di antara 0 dan 1', () {
    double hitung(DateTime sekarang, {int estimasi = 11}) => kemajuanPelayaran(
      berangkat: DateTime(2026, 6),
      estimasi: DateTime(2026, 6, estimasi),
      sekarang: sekarang,
    );

    expect(hitung(DateTime(2026, 5)), 0);
    expect(hitung(DateTime(2026, 6, 6)), 0.5);
    expect(hitung(DateTime(2026, 7)), 1);
    expect(hitung(DateTime(2026, 6, 6), estimasi: 1), 1);
  });

  group('kabar terakhir', () {
    final singgah = (
      lokasi: 'Pelabuhan Ambon',
      tiba: DateTime(2026, 12, 12),
      berangkat: null,
      catatan: null,
    );

    test('memakai catatan dengan tanggal terbaru', () {
      expect(
        kabarTerakhir(LayananPantauanTiruan.contoh.first),
        'Penjualan Cakalang 500 kg di Pelabuhan Ambon.',
      );
      expect(
        kabarTerakhir(
          buatDetail(
            persinggahan: [singgah],
            tangkapan: [
              (
                namaIkan: 'Tongkol',
                beratX100: 40050,
                tanggal: DateTime(2026, 12, 17),
                lokasiPerairan: null,
              ),
            ],
          ),
        ),
        'Tangkapan Tongkol 400,5 kg.',
      );
      expect(
        kabarTerakhir(buatDetail(persinggahan: [singgah])),
        'Singgah di Pelabuhan Ambon.',
      );
    });

    test('kosong bila belum ada catatan', () {
      expect(kabarTerakhir(buatDetail()), isNull);
    });
  });

  test('kapal pilihan yang sudah tidak ada diganti kapal pertama', () {
    KapalSaya buat(String id) => (
      id: id,
      profil: (
        namaKapal: id,
        nomorRegistrasi: null,
        pangkalan: 'Juwana',
        catatan: null,
      ),
      namaNakhoda: null,
      status: null,
      terlambat: false,
    );
    final semua = [buat('a'), buat('b')];

    expect(kapalTerpilih(semua, 'b')?.id, 'b');
    expect(kapalTerpilih(semua, 'hilang')?.id, 'a');
    expect(kapalTerpilih(semua, null)?.id, 'a');
    expect(kapalTerpilih(const [], 'a'), isNull);
  });

  test('daftar memuat semua halaman', () async {
    final wadah = ProviderContainer(
      overrides: [
        layananPantauanProvider.overrideWithValue(_LayananBerhalaman()),
      ],
    );
    addTearDown(wadah.dispose);
    final idKapal = LayananPantauanTiruan.contoh.first.pelayaran.idKapal;
    final langganan = wadah.listen(daftarPelayaranProvider(idKapal), (_, _) {});
    addTearDown(langganan.close);

    final semua = await wadah.read(daftarPelayaranProvider(idKapal).future);
    expect(
      [for (final satu in semua) satu.kode],
      ['PLY-2026-014', 'PLY-2026-009', 'PLY-2026-007'],
    );
  });

  test('semua permintaan ditolak di build rilis', () async {
    final layanan = LayananPantauanTiruan(jeda: Duration.zero, rilis: true);
    final usulan = LayananPantauanUsulanTiruan(
      jeda: Duration.zero,
      rilis: true,
    );
    final galat = throwsA(isA<GalatCatatan>());

    await expectLater(layanan.daftar('a'), galat);
    await expectLater(layanan.detail(idBerlayar), galat);
    await expectLater(layanan.riwayatEstimasi(idBerlayar), galat);
    await expectLater(usulan.keuangan(idBerlayar), galat);
    await expectLater(usulan.perbekalan('a'), galat);
    await expectLater(usulan.perawatan('a'), galat);
  });
}
