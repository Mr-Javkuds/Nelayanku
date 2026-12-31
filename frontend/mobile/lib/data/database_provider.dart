import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/sesi_provider.dart';
import 'database_lokal.dart';

/// Provider koneksi database lokal per akun.
/// Nilai `null` membuka berkas SQLite di penyimpanan pribadi aplikasi;
/// pada tes dapat di-override per `idPengguna`.
final koneksiDatabaseProvider = Provider.family<QueryExecutor?, String>(
  (ref, idPengguna) => null,
);

/// Provider database lokal aplikasi yang menutup koneksi saat akun berganti
/// atau keluar (SRS-F16).
final databaseLokalProvider = Provider<DatabaseLokal>((ref) {
  final idPengguna = ref.watch(sesiProvider.select((sesi) => sesi?.idPengguna));
  if (idPengguna == null) {
    throw StateError('Belum ada sesi pengguna yang aktif.');
  }
  namaBerkasDatabase(idPengguna);
  ref.invalidate(koneksiDatabaseProvider(idPengguna));
  final executor = ref.watch(koneksiDatabaseProvider(idPengguna));
  final db = executor != null
      ? DatabaseLokal(executor)
      : DatabaseLokal.untukPengguna(idPengguna);
  ref.onDispose(db.close);
  return db;
});
