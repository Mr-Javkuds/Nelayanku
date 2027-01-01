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
import '../catatan/catatan.dart';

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

/// Server menjawab 401: mencoba lagi tidak berguna sebelum login ulang.
class GalatSesiHabis extends GalatCatatan {
  const GalatSesiHabis()
    : super(
        'Sesi habis. Login lagi untuk melihat profil kapal. '
        'Data tetap tersimpan di HP.',
      );
}

/// Profil kapal milik akun yang sedang masuk (NEL-03). Salinan lokal tampil
/// sambil menunggu server, dan tetap dipakai bila server tidak terjangkau
/// atau sedang terganggu (5xx).
final profilKapalProvider = StreamProvider.autoDispose<DataKapal?>((
  ref,
) async* {
  final sesi = ref.watch(sesiProvider);
  if (sesi == null) {
    yield null;
    return;
  }
  final id = sesi.idKapal;
  if (id == null) {
    throw const GalatCatatan('Akun belum dapat digunakan. Hubungi Admin.');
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
    if (kapal == null) {
      // Server tidak lagi memberikan kapal ini ke akun (SYS-AUTH-3).
      yield null;
    } else {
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
  } on api.GalatApi catch (galat) {
    if (!ref.mounted || !identical(ref.read(sesiProvider), sesi)) return;
    final serverTerganggu = switch (galat) {
      api.GalatServer(:final status) => status >= 500,
      // Galat 5xx dari perantara bisa berisi jawaban yang bukan JSON.
      api.GalatKomunikasi(:final jenis, :final status) =>
        jenis != api.JenisGalatKomunikasi.jawabanTidakSah ||
            (status ?? 0) >= 500,
      api.GalatPermintaan() => false,
    };
    if (serverTerganggu && lokal != null) return;
    if (galat is api.GalatServer && galat.status == 401) {
      throw const GalatSesiHabis();
    }
    throw GalatCatatan(switch (galat) {
      api.GalatServer(:final pesan) => pesan,
      api.GalatKomunikasi(:final pesan) => pesan,
      api.GalatPermintaan(:final pesan) => pesan,
    });
  }
  // Pengguna mencoba lagi lewat tombol.
}, retry: (_, _) => null);
