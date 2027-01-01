import 'package:api_client/api_client.dart' as api;
import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/alamat_server.dart';
import '../../app/klien_kapal_dummy.dart';
import '../../app/sesi_provider.dart';
import '../../data/database_lokal.dart';
import '../../data/database_provider.dart';

final klienKapalProvider = Provider<api.KlienKapal>((ref) {
  final alamat = const String.fromEnvironment('ALAMAT_SERVER');
  return pilihKlienKapal(
    appFlavor,
    kDebugMode,
    alamat,
    () => api.KlienKapal(
      alamatServer: bacaAlamatServer().toString(),
      platform: api.PlatformLogin.android,
    ),
  );
});

final profilKapalProvider = StreamProvider.autoDispose<DataKapal?>((
  ref,
) async* {
  final sesi = ref.watch(sesiProvider);
  final id = sesi?.idKapal;
  if (sesi == null || id == null) {
    yield null;
    return;
  }
  final db = ref.watch(databaseLokalProvider);
  Future<DataKapal?> bacaLokal() => (db.select(
    db.kapal,
  )..where((k) => k.idKapal.equals(id))).getSingleOrNull();
  var lokal = await bacaLokal();
  if (!ref.mounted || !identical(ref.read(sesiProvider), sesi)) return;
  if (lokal != null) yield lokal;
  try {
    final daftar = await ref
        .watch(klienKapalProvider)
        .daftar(token: sesi.token);
    if (!ref.mounted || !identical(ref.read(sesiProvider), sesi)) return;
    final kapal = daftar.where((k) => k.idKapal == id).firstOrNull;
    if (kapal != null) {
      await db
          .into(db.kapal)
          .insertOnConflictUpdate(
            KapalCompanion.insert(
              idKapal: kapal.idKapal,
              namaKapal: kapal.namaKapal,
              nomorRegistrasi: Value(kapal.nomorRegistrasi),
              pangkalan: kapal.pangkalan,
              catatan: Value(kapal.catatan),
              namaPengelola: kapal.namaPengelola,
              sinkronTerakhir: Value(kapal.sinkronTerakhir),
            ),
          );
      if (!ref.mounted || !identical(ref.read(sesiProvider), sesi)) return;
      lokal = await bacaLokal();
      if (lokal != null) yield lokal;
    }
  } on Exception {
    // Data lokal tetap bisa dibaca saat server tidak terjangkau.
  }
  if (lokal == null) yield null;
});
