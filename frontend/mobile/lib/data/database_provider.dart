import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/sesi_provider.dart';
import 'database_lokal.dart';

/// Provider pembuka koneksi database lokal per akun; dapat di-override di tes.
final pembukaDatabaseProvider =
    Provider<QueryExecutor Function(String idPengguna)>(
      (ref) => bukaKoneksiDatabase,
    );

/// Provider database lokal aplikasi yang menutup koneksi saat akun berganti
/// atau keluar (SRS-F16).
final databaseLokalProvider = Provider<DatabaseLokal>((ref) {
  final idPengguna = ref.watch(sesiProvider.select((s) => s?.idPengguna));
  if (idPengguna == null) {
    throw StateError('Belum ada sesi pengguna yang aktif.');
  }
  final db = DatabaseLokal(ref.watch(pembukaDatabaseProvider)(idPengguna));
  ref.onDispose(db.close);
  return db;
});

/// Jumlah data yang belum terkirim milik akun yang sedang masuk (SRS-F16).
/// Sumbernya sama dengan layar NEL-16, jadi turunan tertahan ikut dihitung.
final jumlahMenungguProvider = StreamProvider.autoDispose<int>(
  (ref) => ref
      .watch(databaseLokalProvider)
      .pantauBelumTerkirim()
      .map((jenis) => jenis.values.fold(0, (total, n) => total + n)),
);
