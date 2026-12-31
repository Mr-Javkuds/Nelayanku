import 'package:api_client/api_client.dart' as api;
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';

import '../../app/klien_kapal_dummy.dart';
import '../../app/sesi_provider.dart';
import '../../data/database_lokal.dart';
import '../../data/database_provider.dart';

final klienKapalProvider = Provider<Object>((ref) {
  final alamat = const String.fromEnvironment('ALAMAT_SERVER');
  final klien = pilihKlienKapal(
    appFlavor,
    kDebugMode,
    alamat,
    () => api.KlienKapal(
      alamatServer: Uri.parse('$alamat/api/v1').toString(),
      platform: api.PlatformLogin.android,
    ),
  );
  return klien;
});

final profilKapalProvider = FutureProvider.autoDispose<DataKapal?>((ref) async {
  final sesi = ref.watch(sesiProvider);
  final id = sesi?.idKapal;
  if (sesi == null || id == null) return null;
  final db = ref.watch(databaseLokalProvider);
  try {
    final klien = ref.watch(klienKapalProvider);
    final daftar =
        await (klien as dynamic).daftar(token: sesi.token) as List<api.Kapal>;
    if (!ref.mounted || !identical(ref.read(sesiProvider), sesi)) return null;
    for (final kapal in daftar.where((k) => k.idKapal == id)) {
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
              sinkronTerakhir: Value(DateTime.now().toUtc()),
            ),
          );
    }
  } on Exception {
    // Data lokal tetap bisa dibaca saat server tidak terjangkau.
  }
  if (!ref.mounted || !identical(ref.read(sesiProvider), sesi)) return null;
  return (await (db.select(
    db.kapal,
  )..where((k) => k.idKapal.equals(id))).get()).firstOrNull;
});

/// Menguji syarat dummy yang sama dengan klien login.
bool kapalDummyAktif(String? flavor, bool debug, String alamat) =>
    pilihKlienKapal(
      flavor,
      debug,
      alamat,
      () => api.KlienKapal(
        alamatServer: 'https://server.example',
        platform: api.PlatformLogin.android,
      ),
    ) is KlienKapalDummy;
