import 'package:drift/drift.dart';

import '../fitur/laba_rugi/laba_rugi.dart';
import 'database_lokal.dart';

/// Penjualan satu pelayaran dari database lokal (SRS-F11, SRD 5.2).
///
/// Hanya membaca. Hitungannya ada di `hitungKeuangan`.
class LayananLabaRugiLokal implements LayananLabaRugi {
  LayananLabaRugiLokal(this._db, this._idKapal);

  final DatabaseLokal _db;

  /// Kapal di sesi. Pelayaran kapal lain dianggap tidak ada (SYS-AUTH-3).
  final String _idKapal;

  @override
  Future<PenjualanPelayaran> muat(String idPelayaran) async {
    final pelayaran =
        await (_db.select(_db.pelayaran)..where(
              (t) => t.idLokal.equals(idPelayaran) & t.idKapal.equals(_idKapal),
            ))
            .getSingleOrNull();
    if (pelayaran == null) throw const GalatCatatan('Data tidak ditemukan.');

    final baris =
        await (_db.select(_db.penjualan)..where(
              (t) =>
                  t.idLokalPelayaran.equals(idPelayaran) &
                  t.dihapusPada.isNull(),
            ))
            .get();

    return (
      kode: pelayaran.kode,
      // "Berlayar" di database sama dengan `StatusPelayaran.berlayar`.
      status: StatusPelayaran.values.byName(pelayaran.status.toLowerCase()),
      penjualan: [
        for (final satu in baris)
          (
            jumlahX100: satu.jumlahX100,
            hargaPerKg: satu.hargaPerKg,
            total: satu.totalHarga,
          ),
      ],
    );
  }
}
