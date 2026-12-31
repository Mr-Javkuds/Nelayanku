import 'dart:convert';

import 'package:domain/domain.dart' show StatusPelayaran;
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../fitur/biaya/biaya.dart';
import 'database_lokal.dart';
import 'tabel_antrean_sinkron.dart';

/// Biaya operasional di database lokal (SRS-F11, SRS-F16).
///
/// Baris pembelian perbekalan (punya `idLokalPerbekalan`) bukan urusan kelas
/// ini, karena stoknya harus ikut disesuaikan (SYS-DATA-5).
class LayananBiayaLokal implements LayananBiaya {
  LayananBiayaLokal(this._db);

  final DatabaseLokal _db;

  @override
  Future<IsiBiaya> muat() async {
    final daftarPelayaran = await _db.select(_db.pelayaran).get();
    final pelayaran = {
      for (final satu in daftarPelayaran) satu.idLokal: _keCatatan(satu),
    };
    final baris =
        await (_db.select(_db.biaya)..where(
              (t) => t.dihapusPada.isNull() & t.idLokalPerbekalan.isNull(),
            ))
            .get();

    return (
      catatan: [
        for (final satu in baris)
          (
            idLokal: satu.idLokal,
            isian: (
              kategori: KategoriBiaya.values.firstWhere(
                (k) => k.nilai == satu.kategori,
              ),
              tanggal: DateTime.parse(satu.tanggal),
              jumlah: satu.jumlah,
              keterangan: satu.keterangan,
              // Pelayaran yang tidak ada di HP tetap dibawa, supaya tautannya
              // tidak hilang saat biaya diubah.
              pelayaran: switch (satu.idLokalPelayaran) {
                null => null,
                final id =>
                  pelayaran[id] ?? (idLokal: id, kode: null, ditutup: false),
              },
            ),
            pembelian: false,
          ),
      ],
      pelayaranAktif: pelayaran.values.where((p) => !p.ditutup).firstOrNull,
    );
  }

  @override
  Future<void> catat(IsianBiaya isian) => _db.transaction(() async {
    final data = await _periksa(isian);
    final idLokal = const Uuid().v4();
    await _db
        .into(_db.biaya)
        .insert(_keBaris(data).copyWith(idLokal: Value(idLokal)));
    await _antre(OperasiSinkron.buat, idLokal, data);
  });

  @override
  Future<void> ubah(String idLokal, IsianBiaya isian) =>
      _db.transaction(() async {
        await _periksaBolehUbah(idLokal);
        final data = await _periksa(isian);
        await _tulis(idLokal, _keBaris(data));
        await _antre(OperasiSinkron.ubah, idLokal, data);
      });

  @override
  Future<void> hapus(String idLokal) => _db.transaction(() async {
    await _periksaBolehUbah(idLokal);
    await _tulis(
      idLokal,
      BiayaCompanion(dihapusPada: Value(DateTime.now().toUtc())),
    );
    if (await _db.bersihkanAntreanSebelumHapus(idLokal)) {
      await _antre(OperasiSinkron.hapus, idLokal, null);
    }
  });

  PelayaranCatatan _keCatatan(DataPelayaran pelayaran) => (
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
      throw const GalatCatatan(pesanPelayaranDitutup);
    }
  }

  Future<void> _periksaBolehUbah(String idLokal) async {
    final lama =
        await (_db.select(_db.biaya)..where(
              (t) =>
                  t.idLokal.equals(idLokal) &
                  t.dihapusPada.isNull() &
                  t.idLokalPerbekalan.isNull(),
            ))
            .getSingleOrNull();
    if (lama == null) throw const GalatCatatan('Data tidak ditemukan.');
    await _periksaPelayaran(lama.idLokalPelayaran);
  }

  /// Memeriksa isian lalu menyusunnya dengan nama kolom `IsianBiaya` di
  /// contracts/openapi.yaml.
  Future<Map<String, dynamic>> _periksa(IsianBiaya isian) async {
    if (isian.jumlah < 1) {
      throw const GalatCatatan('Jumlah harus lebih dari 0.');
    }
    await _periksaPelayaran(isian.pelayaran?.idLokal);
    final keterangan = isian.keterangan?.trim();

    return {
      'id_lokal_pelayaran': isian.pelayaran?.idLokal,
      'kategori': isian.kategori.nilai,
      // Tanggal lokal sebagai YYYY-MM-DD, tanpa diubah ke UTC.
      'tanggal': isian.tanggal.toIso8601String().substring(0, 10),
      'jumlah': isian.jumlah,
      'keterangan': keterangan == null || keterangan.isEmpty
          ? null
          : keterangan,
    };
  }

  BiayaCompanion _keBaris(Map<String, dynamic> data) => BiayaCompanion(
    idLokalPelayaran: Value(data['id_lokal_pelayaran'] as String?),
    kategori: Value(data['kategori'] as String),
    tanggal: Value(data['tanggal'] as String),
    jumlah: Value(data['jumlah'] as int),
    keterangan: Value(data['keterangan'] as String?),
  );

  Future<void> _tulis(String idLokal, BiayaCompanion isi) => (_db.update(
    _db.biaya,
  )..where((t) => t.idLokal.equals(idLokal))).write(isi);

  Future<void> _antre(
    OperasiSinkron operasi,
    String idLokal,
    Map<String, dynamic>? data,
  ) => _db.tambahAntreanSinkron(
    idOperasi: const Uuid().v4(),
    entitas: EntitasSinkron.biaya,
    operasi: operasi,
    idLokal: idLokal,
    waktuPerubahan: DateTime.now(),
    data: data == null ? null : jsonEncode(data),
  );
}
