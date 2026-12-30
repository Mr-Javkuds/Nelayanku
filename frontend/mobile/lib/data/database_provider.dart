import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database_lokal.dart';

/// Provider koneksi database lokal.
/// Nilai `null` membuka berkas SQLite di penyimpanan pribadi aplikasi;
/// pada tes dapat di-override dengan koneksi memori.
final koneksiDatabaseProvider = Provider<QueryExecutor?>((ref) => null);

/// Provider database lokal aplikasi yang menutup koneksi saat dibuang.
final databaseLokalProvider = Provider<DatabaseLokal>((ref) {
  final executor = ref.watch(koneksiDatabaseProvider);
  final db = DatabaseLokal(executor);
  ref.onDispose(db.close);
  return db;
});
