import 'package:flutter/foundation.dart';

import '../pantauan/layanan_pantauan_tiruan.dart';
import '../pantauan/pantauan.dart' show GalatCatatan;
import 'keterlambatan.dart';

/// Pengganti server selama klien API-8 belum tersedia.
///
/// Kasus aktifnya skenario B di dokumen desain, yang terpisah dari pelayaran
/// contoh di layar lain. Di build rilis semua permintaan ditolak. Hapus berkas
/// ini setelah API tersambung.
class LayananKeterlambatanTiruan implements LayananKeterlambatan {
  LayananKeterlambatanTiruan({
    this.jeda = const Duration(milliseconds: 400),
    this.rilis = kReleaseMode,
    List<DetailKasus>? kasus,
  }) : _kasus = [...kasus ?? contoh];

  /// Meniru waktu tunggu jaringan.
  final Duration jeda;
  final bool rilis;
  final List<DetailKasus> _kasus;

  Future<void> _tunggu() async {
    if (rilis) {
      throw const GalatCatatan(
        'Data keterlambatan belum tersedia di versi ini.',
      );
    }
    await Future<void>.delayed(jeda);
  }

  @override
  Future<HalamanKasus> daftar({required bool aktif, String? kursor}) async {
    await _tunggu();
    return (
      data: [
        for (final satu in _kasus)
          if ((satu.kasus.status == StatusKasus.aktif) == aktif) satu.kasus,
      ],
      kursorBerikutnya: null,
    );
  }

  @override
  Future<DetailKasus> detail(String idKasus) async {
    await _tunggu();
    return _kasus.firstWhere(
      (satu) => satu.kasus.id == idKasus,
      orElse: () => throw const GalatCatatan('Data tidak ditemukan.'),
    );
  }

  @override
  Future<void> catatTindakLanjut(
    String idKasus,
    IsianTindakLanjut isian,
  ) async {
    await _tunggu();
    final posisi = _kasus.indexWhere((satu) => satu.kasus.id == idKasus);
    if (posisi < 0) throw const GalatCatatan('Data tidak ditemukan.');

    final lama = _kasus[posisi];
    final kasus = lama.kasus;
    final waktu = DateTime.now().toUtc();
    _kasus[posisi] = (
      kasus: (
        id: kasus.id,
        namaKapal: kasus.namaKapal,
        idPelayaran: kasus.idPelayaran,
        kodePelayaran: kasus.kodePelayaran,
        status: kasus.status,
        estimasiAcuan: kasus.estimasiAcuan,
        hariTerlambat: kasus.hariTerlambat,
        ambangTerkirim: kasus.ambangTerkirim,
        ditutupPada: kasus.ditutupPada,
        jumlahTindakLanjut: kasus.jumlahTindakLanjut + 1,
        tindakLanjutTerakhir: waktu,
      ),
      sinkronTerakhir: lama.sinkronTerakhir,
      persinggahanTerakhir: lama.persinggahanTerakhir,
      riwayatEstimasi: lama.riwayatEstimasi,
      tindakLanjut: [
        ...lama.tindakLanjut,
        (
          waktu: waktu,
          caraKontak: isian.caraKontak.nilai,
          hasil: isian.hasil,
          catatan: isian.catatan,
          pelaku: 'Budi Hartono',
        ),
      ],
    );
  }

  static final _berlayar = LayananPantauanTiruan.contoh[0];
  static final _selesai = LayananPantauanTiruan.contoh[1];
  static final _estimasi =
      LayananPantauanTiruan.contohEstimasi[_berlayar.pelayaran.id]!;

  static final List<DetailKasus> contoh = [
    (
      kasus: (
        id: '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c5001',
        namaKapal: 'KM Sinar Laut Jaya',
        idPelayaran: _berlayar.pelayaran.id,
        kodePelayaran: _berlayar.pelayaran.kode,
        status: StatusKasus.aktif,
        estimasiAcuan: DateTime.utc(2026, 11, 15, 5),
        hariTerlambat: 36,
        ambangTerkirim: [
          (hari: 14, dikirimPada: DateTime.utc(2026, 11, 29, 5, 30)),
          (hari: 30, dikirimPada: DateTime.utc(2026, 12, 15, 5, 30)),
        ],
        ditutupPada: null,
        jumlahTindakLanjut: 1,
        tindakLanjutTerakhir: DateTime.utc(2026, 12, 16, 2),
      ),
      sinkronTerakhir: DateTime.utc(2026, 11, 12, 11, 20),
      persinggahanTerakhir: (
        lokasi: 'Pelabuhan Ambon',
        tiba: DateTime(2026, 11, 12),
      ),
      riwayatEstimasi: _estimasi.take(2).toList(),
      tindakLanjut: [
        (
          waktu: DateTime.utc(2026, 12, 16, 2),
          caraKontak: 'Radio',
          hasil: 'Tidak terhubung',
          catatan: null,
          pelaku: 'Budi Hartono',
        ),
      ],
    ),
    (
      kasus: (
        id: '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c5002',
        namaKapal: 'KM Sinar Laut Jaya',
        idPelayaran: _berlayar.pelayaran.id,
        kodePelayaran: _berlayar.pelayaran.kode,
        status: StatusKasus.direset,
        estimasiAcuan: _estimasi.first.baru,
        hariTerlambat: 1,
        ambangTerkirim: const [],
        ditutupPada: _estimasi[1].waktu,
        jumlahTindakLanjut: 0,
        tindakLanjutTerakhir: null,
      ),
      sinkronTerakhir: DateTime.utc(2026, 11, 12, 11, 20),
      persinggahanTerakhir: (
        lokasi: 'Pelabuhan Ambon',
        tiba: DateTime(2026, 11, 12),
      ),
      riwayatEstimasi: _estimasi.take(2).toList(),
      tindakLanjut: const [],
    ),
    (
      kasus: (
        id: '7b0c6c1e-3f55-4f0e-9a35-0d5a2f1c5003',
        namaKapal: 'KM Sinar Laut Jaya',
        idPelayaran: _selesai.pelayaran.id,
        kodePelayaran: _selesai.pelayaran.kode,
        status: StatusKasus.selesai,
        estimasiAcuan: _selesai.pelayaran.estimasiPulang,
        hariTerlambat: 3,
        ambangTerkirim: const [],
        ditutupPada: _selesai.pelayaran.waktuPulangAktual,
        jumlahTindakLanjut: 0,
        tindakLanjutTerakhir: null,
      ),
      sinkronTerakhir: _selesai.sinkronTerakhir,
      persinggahanTerakhir: null,
      riwayatEstimasi: const [],
      tindakLanjut: const [],
    ),
  ];
}
