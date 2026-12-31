import 'package:flutter/foundation.dart';

import '../perawatan/layanan_perawatan_tiruan.dart';
import '../perbekalan/layanan_perbekalan_tiruan.dart';
import 'pantauan.dart';

const _idJaya = '5b1d7a52-0c1e-4c55-8a3c-2f6b9d0e1001';
const _idBerlayar = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f2001';
const _idSelesai = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f2009';
const _idDibatalkan = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f2007';

Future<void> _tunggu({required bool rilis, required Duration jeda}) async {
  if (rilis) {
    throw const GalatCatatan('Data pelayaran belum tersedia di versi ini.');
  }
  await Future<void>.delayed(jeda);
}

Never _tidakDitemukan() => throw const GalatCatatan('Data tidak ditemukan.');

/// Pengganti server selama klien API pelayaran belum tersedia.
///
/// Isinya pelayaran contoh dari dokumen desain dan Figma. Di build rilis semua
/// permintaan ditolak. Hapus kelas ini setelah API tersambung.
class LayananPantauanTiruan implements LayananPantauan {
  LayananPantauanTiruan({
    this.jeda = const Duration(milliseconds: 400),
    this.rilis = kReleaseMode,
    List<DetailPelayaran>? pelayaran,
    Map<String, List<PerubahanEstimasi>>? estimasi,
  }) : _pelayaran = [...pelayaran ?? contoh],
       _estimasi = {...estimasi ?? contohEstimasi};

  /// Meniru waktu tunggu jaringan.
  final Duration jeda;
  final bool rilis;
  final List<DetailPelayaran> _pelayaran;
  final Map<String, List<PerubahanEstimasi>> _estimasi;

  @override
  Future<HalamanPelayaran> daftar(String idKapal, {String? kursor}) async {
    await _tunggu(rilis: rilis, jeda: jeda);
    return (
      data: [
        for (final satu in _pelayaran)
          if (satu.pelayaran.idKapal == idKapal) satu.pelayaran,
      ],
      kursorBerikutnya: null,
    );
  }

  @override
  Future<DetailPelayaran> detail(String idPelayaran) async {
    await _tunggu(rilis: rilis, jeda: jeda);
    return _pelayaran.firstWhere(
      (satu) => satu.pelayaran.id == idPelayaran,
      orElse: _tidakDitemukan,
    );
  }

  @override
  Future<List<PerubahanEstimasi>> riwayatEstimasi(String idPelayaran) async {
    await _tunggu(rilis: rilis, jeda: jeda);
    return _estimasi[idPelayaran] ?? const [];
  }

  /// Meniru server setelah estimasi [lama] diubah: hitungan terlambat direset
  /// dan riwayatnya bertambah satu.
  void terapkanEstimasi(DetailPelayaran lama, PerubahanEstimasi perubahan) {
    final p = lama.pelayaran;
    final baru = (
      pelayaran: (
        id: p.id,
        idKapal: p.idKapal,
        kode: p.kode,
        status: p.status,
        rencanaBerangkat: p.rencanaBerangkat,
        waktuBerangkat: p.waktuBerangkat,
        estimasiPulang: perubahan.baru,
        waktuPulangAktual: p.waktuPulangAktual,
        alasanBatal: p.alasanBatal,
        terlambat: false,
        versi: p.versi + 1,
      ),
      sinkronTerakhir: lama.sinkronTerakhir,
      checklist: lama.checklist,
      persinggahan: lama.persinggahan,
      tangkapan: lama.tangkapan,
      stokIkan: lama.stokIkan,
      penjualan: lama.penjualan,
      biaya: lama.biaya,
      perawatan: lama.perawatan,
    );
    _pelayaran[_pelayaran.indexWhere((satu) => satu.pelayaran.id == p.id)] =
        baru;
    _estimasi[p.id] = [...?_estimasi[p.id], perubahan];
  }

  static final List<DetailPelayaran> contoh = [
    _berlayar,
    _selesai,
    _dibatalkan,
  ];

  static final DetailPelayaran _berlayar = (
    pelayaran: (
      id: _idBerlayar,
      idKapal: _idJaya,
      kode: 'PLY-2026-014',
      status: StatusPelayaran.berlayar,
      rencanaBerangkat: DateTime(2026, 6, 2),
      waktuBerangkat: DateTime.utc(2026, 6, 2, 22, 10),
      estimasiPulang: DateTime.utc(2026, 12, 28, 5),
      waktuPulangAktual: null,
      alasanBatal: null,
      terlambat: false,
      versi: 1,
    ),
    sinkronTerakhir: DateTime.utc(2026, 12, 21, 0, 45),
    checklist: const [
      (
        nama: 'Solar 8.000 liter',
        kategori: 'BBM',
        status: StatusChecklist.siap,
        alasanPengecualian: null,
      ),
      (
        nama: 'Es balok 400 balok',
        kategori: 'Es/Freezer',
        status: StatusChecklist.siap,
        alasanPengecualian: null,
      ),
      (
        nama: 'Beras 600 kg',
        kategori: 'Makanan',
        status: StatusChecklist.siap,
        alasanPengecualian: null,
      ),
      (
        nama: 'Jaring purse seine',
        kategori: 'Alat tangkap',
        status: StatusChecklist.siap,
        alasanPengecualian: null,
      ),
      (
        nama: 'Kotak P3K',
        kategori: 'Obat',
        status: StatusChecklist.dikecualikan,
        alasanPengecualian: 'Dibeli di Pelabuhan Benoa saat transit.',
      ),
    ],
    persinggahan: [
      (
        lokasi: 'Pelabuhan Benoa',
        tiba: DateTime(2026, 7, 12),
        berangkat: DateTime(2026, 7, 14),
        catatan: 'Beli kotak P3K, isi solar.',
      ),
      (
        lokasi: 'Pelabuhan Kendari',
        tiba: DateTime(2026, 9, 2),
        berangkat: DateTime(2026, 9, 3),
        catatan: 'Isi solar dan air bersih.',
      ),
      (
        lokasi: 'Pelabuhan Ambon',
        tiba: DateTime(2026, 12, 12),
        berangkat: null,
        catatan: 'Jual cakalang, isi es.',
      ),
    ],
    tangkapan: [
      (
        namaIkan: 'Tongkol',
        beratX100: 40000,
        tanggal: DateTime(2026, 12, 17),
        lokasiPerairan: 'Laut Banda',
      ),
      (
        namaIkan: 'Cakalang',
        beratX100: 65000,
        tanggal: DateTime(2026, 12, 15),
        lokasiPerairan: 'Laut Banda',
      ),
    ],
    stokIkan: const [
      (namaIkan: 'Tongkol', stokX100: 120000),
      (namaIkan: 'Cakalang', stokX100: 85000),
      (namaIkan: 'Tuna sirip kuning', stokX100: 32000),
    ],
    penjualan: [
      (
        namaIkan: 'Cakalang',
        jumlahX100: 50000,
        hargaPerKg: 22000,
        total: 11000000,
        tanggal: DateTime(2026, 12, 18),
        lokasi: 'Pelabuhan Ambon',
        pembeli: 'UD Samudra Ambon',
      ),
      (
        namaIkan: 'Tongkol',
        jumlahX100: 80000,
        hargaPerKg: 21000,
        total: 16800000,
        tanggal: DateTime(2026, 12, 14),
        lokasi: 'Pelabuhan Ambon',
        pembeli: 'UD Samudra Ambon',
      ),
      (
        namaIkan: 'Cakalang',
        jumlahX100: 120000,
        hargaPerKg: 21000,
        total: 25200000,
        tanggal: DateTime(2026, 10, 13),
        lokasi: 'Pelabuhan Ambon',
        pembeli: null,
      ),
    ],
    biaya: [
      (
        idLokal: 'biaya-1',
        isian: (
          kategori: KategoriBiaya.bahanBakar,
          tanggal: DateTime(2026, 7, 14),
          jumlah: 18500000,
          keterangan: 'Isi solar di Benoa',
          pelayaran: null,
        ),
        pembelian: false,
      ),
    ],
    perawatan: [
      for (final satu in LayananPerawatanTiruan.contoh.catatan)
        if (satu.isian.pelayaran != null) satu,
    ],
  );

  static final DetailPelayaran _selesai = (
    pelayaran: (
      id: _idSelesai,
      idKapal: _idJaya,
      kode: 'PLY-2026-009',
      status: StatusPelayaran.selesai,
      rencanaBerangkat: DateTime(2026, 1, 3),
      waktuBerangkat: DateTime.utc(2026, 1, 3, 21, 30),
      estimasiPulang: DateTime.utc(2026, 5, 25, 5),
      waktuPulangAktual: DateTime.utc(2026, 5, 28, 8, 20),
      alasanBatal: null,
      terlambat: false,
      versi: 1,
    ),
    sinkronTerakhir: DateTime.utc(2026, 5, 28, 8, 40),
    checklist: const [],
    persinggahan: [
      (
        lokasi: 'Pelabuhan Benoa',
        tiba: DateTime(2026, 1, 20),
        berangkat: DateTime(2026, 1, 22),
        catatan: 'Isi solar dan es.',
      ),
      (
        lokasi: 'Pelabuhan Kendari',
        tiba: DateTime(2026, 3, 8),
        berangkat: DateTime(2026, 3, 10),
        catatan: 'Jual tongkol, isi es.',
      ),
      (
        lokasi: 'Pelabuhan Ambon',
        tiba: DateTime(2026, 4, 14),
        berangkat: DateTime(2026, 4, 17),
        catatan: 'Jual cakalang.',
      ),
    ],
    tangkapan: const [],
    stokIkan: const [],
    penjualan: const [],
    biaya: const [],
    perawatan: const [],
  );

  static final DetailPelayaran _dibatalkan = (
    pelayaran: (
      id: _idDibatalkan,
      idKapal: _idJaya,
      kode: 'PLY-2026-007',
      status: StatusPelayaran.dibatalkan,
      rencanaBerangkat: DateTime(2026, 1, 3),
      waktuBerangkat: null,
      estimasiPulang: DateTime.utc(2026, 5, 25, 5),
      waktuPulangAktual: null,
      alasanBatal: null,
      terlambat: false,
      versi: 1,
    ),
    sinkronTerakhir: DateTime.utc(2026, 1, 2, 3),
    checklist: const [],
    persinggahan: const [],
    tangkapan: const [],
    stokIkan: const [],
    penjualan: const [],
    biaya: const [],
    perawatan: const [],
  );

  static final Map<String, List<PerubahanEstimasi>> contohEstimasi = {
    _idBerlayar: [
      (
        lama: null,
        baru: DateTime.utc(2026, 9, 30, 5),
        alasan: null,
        waktu: DateTime.utc(2026, 6, 2, 3),
        pelaku: 'Sutrisno',
        peranPelaku: Peran.nelayan,
      ),
      (
        lama: DateTime.utc(2026, 9, 30, 5),
        baru: DateTime.utc(2026, 11, 15, 5),
        alasan: 'Tangkapan belum cukup, lanjut ke perairan Maluku.',
        waktu: DateTime.utc(2026, 10, 2, 3),
        pelaku: 'Sutrisno',
        peranPelaku: Peran.nelayan,
      ),
      (
        lama: DateTime.utc(2026, 11, 15, 5),
        baru: DateTime.utc(2026, 12, 28, 5),
        alasan: 'Sudah dihubungi lewat radio, kapal menuju Tual.',
        waktu: DateTime.utc(2026, 12, 16, 3),
        pelaku: 'Budi Hartono',
        peranPelaku: Peran.pengelola,
      ),
    ],
  };
}

/// MENUNGGU INTEGRASI: pengganti server untuk usulan kontrak di PR #27.
class LayananPantauanUsulanTiruan implements LayananPantauanUsulan {
  LayananPantauanUsulanTiruan({
    this.jeda = const Duration(milliseconds: 400),
    this.rilis = kReleaseMode,
  });

  final Duration jeda;
  final bool rilis;

  static const Map<String, Keuangan> _keuangan = {
    _idBerlayar: (
      pendapatan: 150000000,
      biayaOperasional: 55000000,
      biayaPerawatan: 5000000,
      labaRugi: 90000000,
      biayaUmum: 3200000,
      isFinal: false,
      perluDicek: false,
    ),
    _idSelesai: (
      pendapatan: 132000000,
      biayaOperasional: 48000000,
      biayaPerawatan: 4000000,
      labaRugi: 80000000,
      biayaUmum: 3200000,
      isFinal: true,
      perluDicek: false,
    ),
    _idDibatalkan: (
      pendapatan: 0,
      biayaOperasional: 0,
      biayaPerawatan: 0,
      labaRugi: 0,
      biayaUmum: 3200000,
      isFinal: true,
      perluDicek: false,
    ),
  };

  @override
  Future<Keuangan> keuangan(String idPelayaran) async {
    await _tunggu(rilis: rilis, jeda: jeda);
    return _keuangan[idPelayaran] ?? _tidakDitemukan();
  }

  @override
  Future<List<ItemPerbekalan>> perbekalan(String idKapal) async {
    await _tunggu(rilis: rilis, jeda: jeda);
    return idKapal == _idJaya ? LayananPerbekalanTiruan.contoh.item : const [];
  }

  @override
  Future<List<CatatanPerawatan>> perawatan(String idKapal) async {
    await _tunggu(rilis: rilis, jeda: jeda);
    return idKapal == _idJaya
        ? LayananPerawatanTiruan.contoh.catatan
        : const [];
  }
}
