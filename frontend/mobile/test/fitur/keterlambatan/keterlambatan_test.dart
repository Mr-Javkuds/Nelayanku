import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/fitur/catatan/catatan.dart';
import 'package:nelayanku/fitur/keterlambatan/keterlambatan.dart';
import 'package:nelayanku/fitur/keterlambatan/layanan_keterlambatan_tiruan.dart';

import 'bantuan_keterlambatan.dart';

class _Berhalaman extends LayananKeterlambatanPalsu {
  final kursor = <String?>[];

  @override
  Future<HalamanKasus> daftar({required bool aktif, String? kursor}) async {
    this.kursor.add(kursor);
    final isi = await super.daftar(aktif: aktif);
    return (data: isi.data, kursorBerikutnya: kursor == null ? 'dua' : null);
  }
}

void main() {
  test('tahap memakai tanggal kirim, lalu jadwal dari estimasi', () {
    final kasus = LayananKeterlambatanTiruan.contoh.first.kasus;
    expect(tahapNotifikasi(kasus), [
      (label: '2 minggu', keterangan: '29 Nov 2026', tercapai: true),
      (label: '1 bulan', keterangan: '15 Des 2026', tercapai: true),
      (label: '2 bulan', keterangan: '14 Jan 2027', tercapai: false),
      (
        label: '3 bulan',
        keterangan: '13 Feb 2027\nbatas aman',
        tercapai: false,
      ),
    ]);
  });

  test('kasus yang ditutup tidak punya jadwal berikutnya', () {
    final kasus = LayananKeterlambatanTiruan.contoh[1].kasus;
    expect(kasus.status, StatusKasus.direset);
    expect(tahapNotifikasi(kasus).map((t) => t.keterangan), [
      null,
      null,
      null,
      'batas aman',
    ]);
  });

  test('daftar dimuat sampai halaman terakhir', () async {
    final layanan = _Berhalaman();
    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(SesiKontrol.new),
        layananKeterlambatanProvider.overrideWithValue(layanan),
      ],
    );
    addTearDown(wadah.dispose);

    expect(await wadah.read(daftarKasusProvider(true).future), hasLength(2));
    expect(layanan.kursor, [null, 'dua']);
  });

  test('data tiruan ditolak di build rilis', () async {
    final layanan = LayananKeterlambatanTiruan(
      jeda: Duration.zero,
      rilis: true,
    );
    await expectLater(
      layanan.daftar(aktif: true),
      throwsA(isA<GalatCatatan>()),
    );
    await expectLater(layanan.detail(idAktif), throwsA(isA<GalatCatatan>()));
  });
}
