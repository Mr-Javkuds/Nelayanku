import 'dart:convert';

import 'package:domain/domain.dart' show StatusPelayaran;
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../fitur/perawatan/perawatan.dart';
import 'database_lokal.dart';
import 'tabel_antrean_sinkron.dart';

/// Perawatan yang disimpan di database lokal (SRS-F07, SRS-F16).
///
/// Tiap perubahan menulis data dan antrean sinkron dalam satu transaksi,
/// sehingga yang ditolak tidak mengubah apa pun.
class LayananPerawatanLokal implements LayananPerawatan {
  LayananPerawatanLokal(this._db);

  final DatabaseLokal _db;

  @override
  Future<IsiPerawatan> muat() async {
    final daftarPelayaran = await _db.select(_db.pelayaran).get();
    final pelayaran = {
      for (final satu in daftarPelayaran) satu.idLokal: _keCatatan(satu),
    };
    final baris = await (_db.select(
      _db.perawatan,
    )..where((t) => t.dihapusPada.isNull())).get();

    return (
      catatan: [
        for (final satu in baris)
          (
            idLokal: satu.idLokal,
            isian: (
              jenis: JenisPerawatan.values.firstWhere(
                (j) => j.nilai == satu.jenis,
              ),
              tanggal: DateTime.parse(satu.tanggal),
              deskripsi: satu.deskripsi,
              biaya: satu.biaya,
              status: StatusPerawatan.values.firstWhere(
                (s) => s.nilai == satu.status,
              ),
              jadwalBerikutnya: DateTime.tryParse(satu.jadwalBerikutnya ?? ''),
              // Pelayaran yang tidak ada di HP tetap dibawa, supaya tautannya
              // tidak hilang saat perawatan diubah.
              pelayaran: switch (satu.idLokalPelayaran) {
                null => null,
                final id =>
                  pelayaran[id] ?? (idLokal: id, kode: null, ditutup: false),
              },
            ),
          ),
      ],
      pelayaranAktif: pelayaran.values.where((p) => !p.ditutup).firstOrNull,
    );
  }

  @override
  Future<void> catat(IsianPerawatan isian) => _db.transaction(() async {
    final data = await _periksa(isian);
    final idLokal = const Uuid().v4();
    await _db
        .into(_db.perawatan)
        .insert(_keBaris(data).copyWith(idLokal: Value(idLokal)));
    await _antre(OperasiSinkron.buat, idLokal, data);
  });

  @override
  Future<void> ubah(String idLokal, IsianPerawatan isian) =>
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
      PerawatanCompanion(dihapusPada: Value(DateTime.now().toUtc())),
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
        await (_db.select(
              _db.perawatan,
            )..where((t) => t.idLokal.equals(idLokal) & t.dihapusPada.isNull()))
            .getSingleOrNull();
    if (lama == null) throw const GalatCatatan('Data tidak ditemukan.');
    await _periksaPelayaran(lama.idLokalPelayaran);
  }

  /// Memeriksa isian lalu menyusunnya dengan nama kolom `IsianPerawatan`
  /// di contracts/openapi.yaml.
  Future<Map<String, dynamic>> _periksa(IsianPerawatan isian) async {
    final deskripsi = isian.deskripsi.trim();
    final tanggal = _tulisTanggal(isian.tanggal);
    final jadwal = switch (isian.jadwalBerikutnya) {
      null => null,
      final waktu => _tulisTanggal(waktu),
    };
    if (deskripsi.isEmpty) {
      throw const GalatCatatan('Deskripsi wajib diisi.');
    }
    if (deskripsi.runes.length > batasDeskripsi) {
      throw const GalatCatatan('Deskripsi maksimal 500 huruf.');
    }
    if (isian.biaya < 0) {
      throw const GalatCatatan('Biaya tidak boleh negatif.');
    }
    final galatJadwal = periksaJadwal(
      DateTime.parse(tanggal),
      DateTime.tryParse(jadwal ?? ''),
    );
    if (galatJadwal != null) throw GalatCatatan(galatJadwal);
    await _periksaPelayaran(isian.pelayaran?.idLokal);

    return {
      'id_lokal_pelayaran': isian.pelayaran?.idLokal,
      'jenis': isian.jenis.nilai,
      'tanggal': tanggal,
      'deskripsi': deskripsi,
      'biaya': isian.biaya,
      'status': isian.status.nilai,
      'jadwal_berikutnya': jadwal,
    };
  }

  /// Tanggal lokal sebagai YYYY-MM-DD, tanpa diubah ke UTC.
  String _tulisTanggal(DateTime tanggal) =>
      tanggal.toIso8601String().substring(0, 10);

  PerawatanCompanion _keBaris(Map<String, dynamic> data) => PerawatanCompanion(
    idLokalPelayaran: Value(data['id_lokal_pelayaran'] as String?),
    jenis: Value(data['jenis'] as String),
    tanggal: Value(data['tanggal'] as String),
    deskripsi: Value(data['deskripsi'] as String),
    biaya: Value(data['biaya'] as int),
    status: Value(data['status'] as String),
    jadwalBerikutnya: Value(data['jadwal_berikutnya'] as String?),
  );

  Future<void> _tulis(String idLokal, PerawatanCompanion isi) => (_db.update(
    _db.perawatan,
  )..where((t) => t.idLokal.equals(idLokal))).write(isi);

  Future<void> _antre(
    OperasiSinkron operasi,
    String idLokal,
    Map<String, dynamic>? data,
  ) => _db.tambahAntreanSinkron(
    idOperasi: const Uuid().v4(),
    entitas: EntitasSinkron.perawatan,
    operasi: operasi,
    idLokal: idLokal,
    waktuPerubahan: DateTime.now(),
    data: data == null ? null : jsonEncode(data),
  );
}
