import 'dart:convert';

import 'package:domain/domain.dart' show StatusPelayaran;
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../fitur/perbekalan/perbekalan.dart';
import 'database_lokal.dart';
import 'tabel_antrean_sinkron.dart';

/// Perbekalan dan pembelian di database lokal (SRS-F10, SRS-F16).
///
/// Pembelian disimpan sebagai baris biaya berkategori Perbekalan. Tiap
/// perubahan menulis data, stok, dan antrean sinkron dalam satu transaksi,
/// sehingga yang ditolak tidak mengubah apa pun.
class LayananPerbekalanLokal implements LayananPerbekalan {
  LayananPerbekalanLokal(this._db, this._namaPelaku);

  final DatabaseLokal _db;

  /// Dicatat sebagai pelaku penyesuaian stok (N06).
  final String _namaPelaku;

  @override
  Future<IsiPerbekalan> muat() async {
    final daftarPelayaran = await _db.select(_db.pelayaran).get();
    final pelayaran = {
      for (final satu in daftarPelayaran) satu.idLokal: _keCatatan(satu),
    };
    final baris =
        await (_db.select(_db.biaya)..where(
              (t) => t.idLokalPerbekalan.isNotNull() & t.dihapusPada.isNull(),
            ))
            .get();

    return (
      item: await _muatItem(),
      pembelian: [
        for (final satu in baris)
          (idLokal: satu.idLokal, isian: _keIsian(satu, pelayaran)),
      ],
      pelayaranAktif: pelayaran.values.where((p) => !p.ditutup).firstOrNull,
    );
  }

  @override
  Future<void> tambahItem(IsianItem isian, {required int stokAwalX100}) =>
      _db.transaction(() async {
        final data = _periksaItem(isian);
        _periksaStok(stokAwalX100);
        final idLokal = const Uuid().v4();
        await _db
            .into(_db.perbekalan)
            .insert(
              _keBarisItem(data).copyWith(
                idLokal: Value(idLokal),
                stokX100: Value(stokAwalX100),
              ),
            );
        await _antre(EntitasSinkron.perbekalan, OperasiSinkron.buat, idLokal, {
          ...data,
          'stok_x100': stokAwalX100,
        });
      });

  @override
  Future<void> ubahItem(String idLokal, IsianItem isian) =>
      _db.transaction(() async {
        final lama = _petaItem((await _cariItem(idLokal)).isian);
        final data = _periksaItem(isian);
        final berubah = {
          for (final MapEntry(:key, :value) in data.entries)
            if (value != lama[key]) key: value,
        };
        // Simpan tanpa perubahan tetap mengirim ulang data yang ditolak.
        await _db.perbaikiCatatanDitolak(
          EntitasSinkron.perbekalan,
          idLokal,
          data,
        );
        if (berubah.isEmpty) return;
        await _tulisItem(idLokal, _keBarisItem(data));
        await _antre(
          EntitasSinkron.perbekalan,
          OperasiSinkron.ubah,
          idLokal,
          berubah,
        );
      });

  @override
  Future<void> hapusItem(String idLokal) => _db.transaction(() async {
    final item = await _cariItem(idLokal);
    final terhapus = await _db.hapusPerbekalan(
      idLokal: idLokal,
      dihapusPada: DateTime.now(),
    );
    if (!terhapus) {
      throw GalatPerbekalan(
        '${item.isian.nama} sudah dipakai dan tidak bisa dihapus.',
      );
    }
    await _antreHapus(EntitasSinkron.perbekalan, idLokal);
  });

  @override
  Future<void> sesuaikanStok(
    String idLokal, {
    required int stokBaruX100,
    required String alasan,
  }) => _db.transaction(() async {
    final catatan = alasan.trim();
    if (catatan.isEmpty) {
      throw const GalatPerbekalan('Alasan penyesuaian wajib diisi.');
    }
    _periksaStok(stokBaruX100);
    await _cariItem(idLokal);
    await _tulisItem(
      idLokal,
      PerbekalanCompanion(
        stokX100: Value(stokBaruX100),
        catatanPenyesuaian: Value(catatan),
        diubahOleh: Value(_namaPelaku),
        diubahPada: Value(DateTime.now().toUtc()),
      ),
    );
    await _antre(EntitasSinkron.perbekalan, OperasiSinkron.ubah, idLokal, {
      'stok_x100': stokBaruX100,
      'alasan_penyesuaian': catatan,
    });
  });

  @override
  Future<void> catatPembelian(IsianPembelian isian) => _db.transaction(
    () async {
      final baris = await _periksaPembelian(isian);
      await _ubahStok(baru: isian);
      final idLokal = const Uuid().v4();
      await _db.into(_db.biaya).insert(baris.copyWith(idLokal: Value(idLokal)));
      await _antrePembelian(OperasiSinkron.buat, idLokal, baris);
    },
  );

  @override
  Future<void> ubahPembelian(String idLokal, IsianPembelian isian) =>
      _db.transaction(() async {
        final lama = await _cariPembelian(idLokal);
        final baris = await _periksaPembelian(isian);
        await _ubahStok(lama: lama, baru: isian);
        await _tulisPembelian(idLokal, baris);
        await _antrePembelian(OperasiSinkron.ubah, idLokal, baris);
      });

  @override
  Future<void> hapusPembelian(String idLokal) => _db.transaction(() async {
    await _ubahStok(lama: await _cariPembelian(idLokal));
    await _tulisPembelian(
      idLokal,
      BiayaCompanion(dihapusPada: Value(DateTime.now().toUtc())),
    );
    await _antreHapus(EntitasSinkron.pembelian, idLokal);
  });

  Future<List<ItemPerbekalan>> _muatItem() async {
    final baris = await (_db.select(
      _db.perbekalan,
    )..where((t) => t.dihapusPada.isNull())).get();
    return [
      for (final satu in baris)
        (
          idLokal: satu.idLokal,
          isian: (
            nama: satu.namaItem,
            kategori: satu.kategori,
            satuan: satu.satuan,
            minimumX100: satu.stokMinimumX100,
          ),
          stokX100: satu.stokX100,
          diubahOleh: satu.diubahOleh,
          diubahPada: satu.diubahPada,
        ),
    ];
  }

  Future<ItemPerbekalan> _cariItem(String idLokal) async =>
      (await _muatItem()).firstWhere(
        (item) => item.idLokal == idLokal,
        orElse: () => throw const GalatPerbekalan('Data tidak ditemukan.'),
      );

  /// Pembelian yang masih boleh diubah atau dihapus.
  Future<IsianPembelian> _cariPembelian(String idLokal) async {
    final baris =
        await (_db.select(_db.biaya)..where(
              (t) =>
                  t.idLokal.equals(idLokal) &
                  t.idLokalPerbekalan.isNotNull() &
                  t.dihapusPada.isNull(),
            ))
            .getSingleOrNull();
    if (baris == null) throw const GalatPerbekalan('Data tidak ditemukan.');
    await _periksaPelayaran(baris.idLokalPelayaran);
    return _keIsian(baris, const {});
  }

  IsianPembelian _keIsian(
    DataBiaya baris,
    Map<String, PelayaranPembelian> pelayaran,
  ) => (
    idItem: baris.idLokalPerbekalan!,
    pemasok: baris.pemasok,
    kuantitasX100: baris.kuantitasX100!,
    hargaSatuan: baris.hargaSatuan!,
    tanggal: DateTime.parse(baris.tanggal),
    // Pelayaran yang tidak ada di HP tetap dibawa, supaya tautannya tidak
    // hilang saat pembelian diubah.
    pelayaran: switch (baris.idLokalPelayaran) {
      null => null,
      final id => pelayaran[id] ?? (idLokal: id, kode: null, ditutup: false),
    },
  );

  PelayaranPembelian _keCatatan(DataPelayaran pelayaran) => (
    idLokal: pelayaran.idLokal,
    kode: pelayaran.kode,
    ditutup:
        pelayaran.status == StatusPelayaran.selesai.teks ||
        pelayaran.status == StatusPelayaran.dibatalkan.teks,
  );

  /// Status dibaca dari database, bukan dari isian layar yang bisa usang.
  Future<void> _periksaPelayaran(String? idLokalPelayaran) async {
    if (idLokalPelayaran == null) return;
    final pelayaran = await (_db.select(
      _db.pelayaran,
    )..where((t) => t.idLokal.equals(idLokalPelayaran))).getSingleOrNull();
    if (pelayaran != null && _keCatatan(pelayaran).ditutup) {
      throw const GalatPerbekalan(pesanPelayaranDitutup);
    }
  }

  void _periksaStok(int stokX100) {
    if (stokX100 < 0) throw const GalatPerbekalan('Stok tidak boleh negatif.');
  }

  Map<String, dynamic> _periksaItem(IsianItem isian) {
    final data = _petaItem((
      nama: isian.nama.trim(),
      kategori: isian.kategori.trim(),
      satuan: isian.satuan.trim(),
      minimumX100: isian.minimumX100,
    ));
    if (data['nama_item'] == '') {
      throw const GalatPerbekalan('Nama item wajib diisi.');
    }
    if (data['kategori'] == '') {
      throw const GalatPerbekalan('Kategori wajib dipilih.');
    }
    if (data['satuan'] == '') {
      throw const GalatPerbekalan('Satuan wajib diisi.');
    }
    _periksaStok(isian.minimumX100);
    return data;
  }

  /// Nama kolom mengikuti `BuatPerbekalan` di contracts/openapi.yaml.
  Map<String, dynamic> _petaItem(IsianItem isian) => {
    'nama_item': isian.nama,
    'kategori': isian.kategori,
    'satuan': isian.satuan,
    'stok_minimum_x100': isian.minimumX100,
  };

  PerbekalanCompanion _keBarisItem(Map<String, dynamic> data) =>
      PerbekalanCompanion(
        namaItem: Value(data['nama_item'] as String),
        kategori: Value(data['kategori'] as String),
        satuan: Value(data['satuan'] as String),
        stokMinimumX100: Value(data['stok_minimum_x100'] as int),
      );

  /// Memeriksa isian lalu menyusunnya sebagai baris biaya.
  Future<BiayaCompanion> _periksaPembelian(IsianPembelian isian) async {
    await _cariItem(isian.idItem);
    if (isian.kuantitasX100 < 1) {
      throw const GalatPerbekalan('Jumlah harus lebih dari 0.');
    }
    if (isian.hargaSatuan < 1) {
      throw const GalatPerbekalan('Harga satuan harus lebih dari 0.');
    }
    final total = totalPembelian(
      kuantitasX100: isian.kuantitasX100,
      hargaSatuan: isian.hargaSatuan,
    );
    if (total == null) {
      throw const GalatPerbekalan('Jumlah atau harga terlalu besar.');
    }
    if (total < 1) throw const GalatPerbekalan('Total pembelian minimal Rp1.');
    await _periksaPelayaran(isian.pelayaran?.idLokal);

    final pemasok = isian.pemasok?.trim() ?? '';
    return BiayaCompanion(
      idLokalPelayaran: Value(isian.pelayaran?.idLokal),
      kategori: const Value('Perbekalan'),
      // Tanggal lokal sebagai YYYY-MM-DD, tanpa diubah ke UTC.
      tanggal: Value(isian.tanggal.toIso8601String().substring(0, 10)),
      jumlah: Value(total),
      idLokalPerbekalan: Value(isian.idItem),
      kuantitasX100: Value(isian.kuantitasX100),
      hargaSatuan: Value(isian.hargaSatuan),
      pemasok: Value(pemasok.isEmpty ? null : pemasok),
    );
  }

  /// Menyesuaikan stok di HP (SYS-DATA-5). Tidak mengantre "perbekalan ubah",
  /// karena server menghitung stoknya sendiri dari operasi pembelian.
  Future<void> _ubahStok({IsianPembelian? lama, IsianPembelian? baru}) async {
    final semua = await _muatItem();
    // Seluruh stok dihitung dulu, jadi penolakan terjadi sebelum menulis.
    for (final item in terapkanPembelian(semua, lama: lama, baru: baru)) {
      if (semua.contains(item)) continue;
      await _tulisItem(
        item.idLokal,
        PerbekalanCompanion(stokX100: Value(item.stokX100)),
      );
    }
  }

  Future<void> _tulisItem(String idLokal, PerbekalanCompanion isi) =>
      (_db.update(
        _db.perbekalan,
      )..where((t) => t.idLokal.equals(idLokal))).write(isi);

  Future<void> _tulisPembelian(String idLokal, BiayaCompanion isi) =>
      (_db.update(
        _db.biaya,
      )..where((t) => t.idLokal.equals(idLokal))).write(isi);

  /// Nama kolom mengikuti `IsianPembelian` di contracts/openapi.yaml.
  Future<void> _antrePembelian(
    OperasiSinkron operasi,
    String idLokal,
    BiayaCompanion baris,
  ) => _antre(EntitasSinkron.pembelian, operasi, idLokal, {
    'id_lokal_perbekalan': baris.idLokalPerbekalan.value,
    'id_lokal_pelayaran': baris.idLokalPelayaran.value,
    'tanggal': baris.tanggal.value,
    'kuantitas_x100': baris.kuantitasX100.value,
    'harga_satuan': baris.hargaSatuan.value,
    'pemasok': baris.pemasok.value,
  });

  Future<void> _antreHapus(EntitasSinkron entitas, String idLokal) async {
    if (await _db.bersihkanAntreanSebelumHapus(idLokal)) {
      await _antre(entitas, OperasiSinkron.hapus, idLokal, null);
    }
  }

  Future<void> _antre(
    EntitasSinkron entitas,
    OperasiSinkron operasi,
    String idLokal,
    Map<String, dynamic>? data,
  ) => _db.tambahAntreanSinkron(
    idOperasi: const Uuid().v4(),
    entitas: entitas,
    operasi: operasi,
    idLokal: idLokal,
    waktuPerubahan: DateTime.now(),
    data: data == null ? null : jsonEncode(data),
  );
}
