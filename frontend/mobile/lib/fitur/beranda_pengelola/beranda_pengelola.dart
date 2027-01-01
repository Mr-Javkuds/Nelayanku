import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui_kit/ui_kit.dart' show formatTanggal, formatTanggalJam;

import '../../app/sesi_provider.dart' show butuhSesiPengelola;
import '../kapal/kapal.dart' show layananKapalProvider;
import '../pantauan/pantauan.dart';
import 'layanan_beranda_tiruan.dart';

/// Kasus keterlambatan yang masih aktif di kapal ini.
typedef KasusRingkas = ({
  String id,
  DateTime estimasiAcuan,

  /// Dihitung server.
  int hariTerlambat,
});

typedef PersinggahanTerakhir = ({String lokasi, DateTime tiba});

/// Bagian skema `Dashboard` (usulan di PR #27) yang tampil di layar. Waktu
/// dalam UTC.
typedef IsiBeranda = ({
  /// Kapan data terakhir diterima dari HP Nelayan.
  DateTime? sinkronTerakhir,

  /// Dari semua kapal milik Pengelola, termasuk kapal ini.
  int jumlahKapalTerlambat,

  /// Kosong bila tidak ada pelayaran aktif.
  Pelayaran? pelayaran,
  KasusRingkas? kasus,

  /// Kalimat siap tampil dari server.
  String? catatanTerbaru,
  PersinggahanTerakhir? persinggahanTerakhir,
  Keuangan? keuangan,
});

/// MENUNGGU INTEGRASI: isi beranda Pengelola (API-17). Kontraknya masih usulan
/// di PR #27 dan belum ada di `develop`.
///
/// Penolakan dilempar sebagai [GalatCatatan].
abstract interface class LayananBeranda {
  Future<IsiBeranda> muat(String idKapal);
}

/// Masih data tiruan. Ganti di sini setelah klien API-17 tersedia.
final layananBerandaProvider = Provider<LayananBeranda>((ref) {
  butuhSesiPengelola(ref);
  return LayananBerandaTiruan(
    kapal: ref.watch(layananKapalProvider),
    pantauan: ref.watch(layananPantauanProvider),
    usulan: ref.watch(layananPantauanUsulanProvider),
    sekarang: ref.watch(sekarangProvider),
  );
});

/// Isi beranda menurut id kapal.
final berandaPengelolaProvider = FutureProvider.autoDispose
    .family<IsiBeranda, String>(
      (ref, idKapal) {
        butuhSesiPengelola(ref);
        return ref.watch(layananBerandaProvider).muat(idKapal);
      },
      // Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
      retry: (_, _) => null,
    );

/// Kapal lain yang terlambat, di luar kapal yang sedang dibuka.
int kapalLainTerlambat(IsiBeranda isi) =>
    isi.jumlahKapalTerlambat - (isi.kasus == null ? 0 : 1);

/// Contoh: `Pagi, Budi Hartono`.
String tulisSapaan(DateTime sekarang, String? nama) {
  final waktu = switch (sekarang.hour) {
    >= 4 && < 11 => 'Pagi',
    >= 11 && < 15 => 'Siang',
    >= 15 && < 18 => 'Sore',
    _ => 'Malam',
  };
  return [waktu, ?nama].join(', ');
}

/// Ringkasan keadaan di belakang sapaan, misalnya `data terakhir 07.45`.
String tulisRingkasan(
  IsiBeranda isi, {
  required DateTime sekarang,
  required bool terhubung,
}) {
  final terakhir = switch (isi.sinkronTerakhir?.toLocal()) {
    null => 'belum ada data',
    // Jam saja hanya jelas bila datanya dari hari ini.
    final waktu when sisaHari(waktu, sekarang) == 0 =>
      'data terakhir ${formatTanggalJam(waktu).split(', ').last}',
    final waktu => 'data terakhir ${formatTanggal(waktu)}',
  };
  if (!terhubung) return 'offline · $terakhir';
  if (isi.kasus != null) {
    return '${isi.jumlahKapalTerlambat} pelayaran terlambat';
  }
  return isi.pelayaran == null ? 'belum ada pelayaran' : terakhir;
}
