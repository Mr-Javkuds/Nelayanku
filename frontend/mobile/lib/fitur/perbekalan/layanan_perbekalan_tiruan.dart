import 'package:flutter/foundation.dart';

import 'perbekalan.dart';

/// Pengganti penyimpanan lokal selama fungsinya belum tersedia.
///
/// Isinya perbekalan contoh dari dokumen desain dan kembali seperti semula
/// setiap kali aplikasi dibuka. Di build rilis semua permintaan ditolak. Hapus
/// berkas ini setelah penyimpanan lokal tersambung.
class LayananPerbekalanTiruan implements LayananPerbekalan {
  LayananPerbekalanTiruan({
    this.jeda = const Duration(milliseconds: 400),
    this.rilis = kReleaseMode,
    IsiPerbekalan? isi,
  }) : _isi = isi ?? contoh;

  static const pelayaranContoh = (
    idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f2001',
    kode: 'PLY-2026-014',
    ditutup: false,
  );
  static const _idEsBalok = '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f1002';

  static final IsiPerbekalan contoh = (
    item: [
      (
        idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f1001',
        isian: (
          nama: 'Solar',
          kategori: 'BBM',
          satuan: 'liter',
          minimumX100: 150000,
        ),
        stokX100: 120000,
        diubahOleh: 'Sutrisno',
        diubahPada: DateTime.utc(2026, 12, 20, 3),
      ),
      (
        idLokal: _idEsBalok,
        isian: (
          nama: 'Es balok',
          kategori: 'Es/Freezer',
          satuan: 'balok',
          minimumX100: 6000,
        ),
        stokX100: 4000,
        diubahOleh: null,
        diubahPada: null,
      ),
      (
        idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f1003',
        isian: (
          nama: 'Beras',
          kategori: 'Makanan',
          satuan: 'kg',
          minimumX100: 10000,
        ),
        stokX100: 18000,
        diubahOleh: null,
        diubahPada: null,
      ),
    ],
    pembelian: [
      (
        idLokal: '7c2e8b63-1d2f-4d66-9b4d-3a7c0e1f3001',
        isian: (
          idItem: _idEsBalok,
          pemasok: 'CV Es Kristal Ambon',
          kuantitasX100: 3000,
          hargaSatuan: 25000,
          tanggal: DateTime(2026, 12, 20),
          pelayaran: pelayaranContoh,
        ),
      ),
    ],
    pelayaranAktif: pelayaranContoh,
  );

  /// Meniru waktu tunggu penyimpanan.
  final Duration jeda;
  final bool rilis;
  IsiPerbekalan _isi;
  int _nomor = 0;

  Future<void> _tunggu() async {
    if (rilis) {
      throw const GalatPerbekalan(
        'Data perbekalan belum tersedia di versi ini.',
      );
    }
    await Future<void>.delayed(jeda);
  }

  void _simpan({List<ItemPerbekalan>? item, List<Pembelian>? pembelian}) {
    _isi = (
      item: item ?? _isi.item,
      pembelian: pembelian ?? _isi.pembelian,
      pelayaranAktif: _isi.pelayaranAktif,
    );
  }

  ItemPerbekalan _cariItem(String idLokal) => _isi.item.firstWhere(
    (item) => item.idLokal == idLokal,
    orElse: () => throw const GalatPerbekalan('Data tidak ditemukan.'),
  );

  /// Pembelian yang masih boleh diubah atau dihapus.
  Pembelian _cariPembelian(String idLokal) {
    final pembelian = _isi.pembelian.firstWhere(
      (pembelian) => pembelian.idLokal == idLokal,
      orElse: () => throw const GalatPerbekalan('Data tidak ditemukan.'),
    );
    if (pembelian.isian.pelayaran?.ditutup ?? false) {
      throw const GalatPerbekalan(
        'Pelayaran sudah ditutup, datanya tidak dapat diubah.',
      );
    }
    return pembelian;
  }

  void _periksaStok(int stokX100) {
    if (stokX100 < 0) throw const GalatPerbekalan('Stok tidak boleh negatif.');
  }

  void _gantiItem(ItemPerbekalan baru) => _simpan(
    item: [
      for (final item in _isi.item)
        if (item.idLokal == baru.idLokal) baru else item,
    ],
  );

  @override
  Future<IsiPerbekalan> muat() async {
    await _tunggu();
    return _isi;
  }

  @override
  Future<void> tambahItem(IsianItem isian, {required int stokAwalX100}) async {
    await _tunggu();
    _periksaStok(stokAwalX100);
    _simpan(
      item: [
        ..._isi.item,
        (
          idLokal: 'perbekalan-tiruan-${++_nomor}',
          isian: isian,
          stokX100: stokAwalX100,
          diubahOleh: null,
          diubahPada: null,
        ),
      ],
    );
  }

  @override
  Future<void> ubahItem(String idLokal, IsianItem isian) async {
    await _tunggu();
    final lama = _cariItem(idLokal);
    _gantiItem((
      idLokal: idLokal,
      isian: isian,
      stokX100: lama.stokX100,
      diubahOleh: lama.diubahOleh,
      diubahPada: lama.diubahPada,
    ));
  }

  @override
  Future<void> hapusItem(String idLokal) async {
    await _tunggu();
    final item = _cariItem(idLokal);
    if (_isi.pembelian.any((satu) => satu.isian.idItem == idLokal)) {
      throw GalatPerbekalan(
        '${item.isian.nama} sudah dipakai dan tidak bisa dihapus.',
      );
    }
    _simpan(
      item: [
        for (final item in _isi.item)
          if (item.idLokal != idLokal) item,
      ],
    );
  }

  @override
  Future<void> sesuaikanStok(
    String idLokal, {
    required int stokBaruX100,
    required String alasan,
  }) async {
    await _tunggu();
    if (alasan.trim().isEmpty) {
      throw const GalatPerbekalan('Alasan penyesuaian wajib diisi.');
    }
    _periksaStok(stokBaruX100);
    _gantiItem((
      idLokal: idLokal,
      isian: _cariItem(idLokal).isian,
      stokX100: stokBaruX100,
      diubahOleh: 'Sutrisno',
      diubahPada: DateTime.now().toUtc(),
    ));
  }

  @override
  Future<void> catatPembelian(IsianPembelian isian) async {
    await _tunggu();
    _cariItem(isian.idItem);
    _simpan(
      item: terapkanPembelian(_isi.item, baru: isian),
      pembelian: [
        ..._isi.pembelian,
        (idLokal: 'pembelian-tiruan-${++_nomor}', isian: isian),
      ],
    );
  }

  @override
  Future<void> ubahPembelian(String idLokal, IsianPembelian isian) async {
    await _tunggu();
    final lama = _cariPembelian(idLokal);
    _cariItem(isian.idItem);
    _simpan(
      item: terapkanPembelian(_isi.item, lama: lama.isian, baru: isian),
      pembelian: [
        for (final satu in _isi.pembelian)
          if (satu.idLokal == idLokal)
            (idLokal: idLokal, isian: isian)
          else
            satu,
      ],
    );
  }

  @override
  Future<void> hapusPembelian(String idLokal) async {
    await _tunggu();
    final lama = _cariPembelian(idLokal);
    _simpan(
      item: terapkanPembelian(_isi.item, lama: lama.isian),
      pembelian: [
        for (final satu in _isi.pembelian)
          if (satu.idLokal != idLokal) satu,
      ],
    );
  }
}
