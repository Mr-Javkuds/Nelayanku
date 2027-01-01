import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/sesi_provider.dart';
import 'database_lokal.dart';
import 'tabel_antrean_sinkron.dart';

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

/// Data yang belum sampai ke server.
typedef IsiSinkron = ({
  Map<EntitasSinkron, int> belumTerkirim,
  List<ItemAntreanSinkron> perluDiperbaiki,

  /// `id_operasi` di [perluDiperbaiki] yang datanya boleh dibuang.
  Set<String> bisaDibuang,
});

/// Dibaca ulang setiap kali antrean berubah atau akun berganti.
final isiSinkronProvider = StreamProvider.autoDispose<IsiSinkron>((ref) {
  final idPengguna = ref.watch(sesiProvider.select((s) => s?.idPengguna));
  // Baru saja keluar: tidak ada yang ditampilkan sampai pindah ke Masuk.
  if (idPengguna == null) return const Stream.empty();
  final db = ref.watch(databaseLokalProvider);
  return db.pantauBelumTerkirim().asyncMap((belumTerkirim) async {
    final ditolak = await db.ambilAntreanDitolak();
    return (
      belumTerkirim: belumTerkirim,
      perluDiperbaiki: ditolak,
      bisaDibuang: {
        for (final item in ditolak)
          if (await db.bisaDibuang(item)) item.idOperasi,
      },
    );
  });
}, retry: (_, _) => null);
