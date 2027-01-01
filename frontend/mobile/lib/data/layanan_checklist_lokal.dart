import 'dart:convert';

import 'package:domain/domain.dart' show StatusPelayaran;
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../fitur/catatan/catatan.dart';
import 'database_lokal.dart';
import 'tabel_antrean_sinkron.dart';
import 'tabel_pelayaran.dart';

/// Bagian item yang bisa diisi Nelayan, mengikuti `IsianChecklist` di
/// contracts/openapi.yaml.
typedef IsianChecklist = ({
  String namaItem,
  String kategori,
  String status,
  String? alasan,
});

/// Checklist kesiapan di database lokal (SRS-F06, D04, SRS-F16).
///
/// Tiap perubahan menulis data dan antrean sinkron dalam satu transaksi.
/// Penolakan dilempar sebagai [GalatCatatan] dan tidak mengubah apa pun.
class LayananChecklistLokal {
  LayananChecklistLokal(this._db, this._idKapal);

  final DatabaseLokal _db;

  /// Kapal di sesi. Pelayaran kapal lain dianggap tidak ada (SYS-AUTH-3).
  final String _idKapal;

  /// Item satu pelayaran menurut urutan ditambahkan, tanpa yang terhapus.
  Stream<List<DataChecklist>> pantau(String idLokalPelayaran) =>
      (_db.select(_db.checklist)
            ..where(
              (t) =>
                  t.idLokalPelayaran.equals(idLokalPelayaran) &
                  t.idLokalPelayaran.isInQuery(
                    _db.selectOnly(_db.pelayaran)
                      ..addColumns([_db.pelayaran.idLokal])
                      ..where(_db.pelayaran.idKapal.equals(_idKapal)),
                  ) &
                  t.dihapusPada.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.rowId)]))
          .watch();

  Future<void> tambah(String idLokalPelayaran, IsianChecklist isian) =>
      _db.transaction(() async {
        await _pastikanPersiapan(idLokalPelayaran);
        final data = _periksa(idLokalPelayaran, isian);
        final idLokal = const Uuid().v4();
        await _db
            .into(_db.checklist)
            .insert(_keBaris(data).copyWith(idLokal: Value(idLokal)));
        await _antre(OperasiSinkron.buat, idLokal, data);
      });

  Future<void> ubah(String idLokal, IsianChecklist isian) =>
      _db.transaction(() async {
        final idPelayaran = await _pelayaranDari(idLokal);
        final data = _periksa(idPelayaran, isian);
        await _tulis(idLokal, _keBaris(data));
        await _antre(OperasiSinkron.ubah, idLokal, data);
      });

  Future<void> hapus(String idLokal) => _db.transaction(() async {
    await _pelayaranDari(idLokal);
    await _tulis(
      idLokal,
      ChecklistCompanion(dihapusPada: Value(DateTime.now().toUtc())),
    );
    if (await _db.bersihkanAntreanSebelumHapus(idLokal)) {
      await _antre(OperasiSinkron.hapus, idLokal, null);
    }
  });

  /// Status dibaca dari database, bukan dari layar yang bisa usang.
  Future<void> _pastikanPersiapan(String idLokalPelayaran) async {
    final pelayaran =
        await (_db.select(_db.pelayaran)..where(
              (t) =>
                  t.idLokal.equals(idLokalPelayaran) &
                  t.idKapal.equals(_idKapal),
            ))
            .getSingleOrNull();
    if (pelayaran == null) throw const GalatCatatan('Data tidak ditemukan.');
    if (pelayaran.status != StatusPelayaran.persiapan.teks) {
      throw const GalatCatatan('Checklist hanya dapat diubah saat Persiapan.');
    }
  }

  /// Id pelayaran milik item yang masih boleh diubah atau dihapus.
  Future<String> _pelayaranDari(String idLokal) async {
    final item =
        await (_db.select(
              _db.checklist,
            )..where((t) => t.idLokal.equals(idLokal) & t.dihapusPada.isNull()))
            .getSingleOrNull();
    if (item == null) throw const GalatCatatan('Data tidak ditemukan.');
    await _pastikanPersiapan(item.idLokalPelayaran);
    return item.idLokalPelayaran;
  }

  /// Memeriksa isian lalu menyusunnya dengan nama kolom di kontrak.
  Map<String, String?> _periksa(String idLokalPelayaran, IsianChecklist isian) {
    final nama = isian.namaItem.trim();
    if (nama.isEmpty) throw const GalatCatatan('Nama item wajib diisi.');

    final dikecualikan = isian.status == NilaiStatusChecklist.dikecualikan;
    // Alasan hanya disimpan untuk item yang dikecualikan.
    final alasan = dikecualikan ? isian.alasan?.trim() : null;
    if (dikecualikan && (alasan == null || alasan.isEmpty)) {
      throw GalatCatatan('Isi alasan pengecualian untuk item $nama.');
    }
    return {
      'id_lokal_pelayaran': idLokalPelayaran,
      'nama_item': nama,
      'kategori': isian.kategori,
      'status': isian.status,
      'alasan_pengecualian': alasan,
    };
  }

  ChecklistCompanion _keBaris(Map<String, String?> data) => ChecklistCompanion(
    idLokalPelayaran: Value(data['id_lokal_pelayaran']!),
    namaItem: Value(data['nama_item']!),
    kategori: Value(data['kategori']!),
    status: Value(data['status']!),
    alasanPengecualian: Value(data['alasan_pengecualian']),
  );

  Future<void> _tulis(String idLokal, ChecklistCompanion isi) => (_db.update(
    _db.checklist,
  )..where((t) => t.idLokal.equals(idLokal))).write(isi);

  Future<void> _antre(
    OperasiSinkron operasi,
    String idLokal,
    Map<String, String?>? data,
  ) => _db.tambahAntreanSinkron(
    idOperasi: const Uuid().v4(),
    entitas: EntitasSinkron.checklist,
    operasi: operasi,
    idLokal: idLokal,
    waktuPerubahan: DateTime.now(),
    data: data == null ? null : jsonEncode(data),
  );
}
