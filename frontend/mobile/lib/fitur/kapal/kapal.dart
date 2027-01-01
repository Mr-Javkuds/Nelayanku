import 'dart:collection';

import 'package:api_client/api_client.dart' as api;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../app/alamat_server.dart';
import '../../app/sesi_provider.dart';
import '../catatan/catatan.dart' show GalatCatatan;
import 'layanan_kapal_api.dart';
import 'layanan_kapal_tiruan.dart';

/// Pangkalan bila tidak diisi (SRS-F02).
const pangkalanBawaan = 'Juwana, Kabupaten Pati';

/// Bagian kapal yang bisa diisi Pengelola.
typedef ProfilKapal = ({
  String namaKapal,
  String? nomorRegistrasi,
  String pangkalan,
  String? catatan,
});

/// Status pelayaran aktif sebuah kapal.
enum StatusAktif { persiapan, berlayar }

/// Mengikuti skema `Kapal` di `contracts/openapi.yaml`.
typedef KapalSaya = ({
  String id,
  ProfilKapal profil,

  /// Kosong bila belum ada nakhoda. Penautannya diatur Admin.
  String? namaNakhoda,

  /// Kosong bila tidak ada pelayaran aktif.
  StatusAktif? status,
  bool terlambat,
});

/// Kapal milik Pengelola yang sedang masuk (API-12, API-13).
///
/// Penolakan server dilempar sebagai [GalatKapal].
abstract interface class LayananKapal {
  Future<List<KapalSaya>> daftar();

  Future<KapalSaya> buat(ProfilKapal profil);

  /// [perubahan] berisi nama kolom di kontrak API. Nilai `null` mengosongkan.
  Future<KapalSaya> ubah(String id, Map<String, String?> perubahan);
}

/// Klien API kapal yang dapat diganti di tes.
final klienKapalProvider = Provider<api.KlienKapal>((ref) {
  final koneksi = http.Client();
  ref.onDispose(koneksi.close);
  return api.KlienKapal(
    alamatServer: bacaAlamatServer().toString(),
    platform: api.PlatformLogin.android,
    httpClient: koneksi,
  );
});

/// Kapal dari server dengan token akun yang sedang masuk.
final layananKapalServerProvider = Provider<LayananKapal>((ref) {
  butuhSesiPengelola(ref);
  final token = ref.watch(sesiProvider.select((sesi) => sesi?.token))!;
  return LayananKapalApi(ref.watch(klienKapalProvider), token);
});

/// Dibuat ulang setiap akun berganti.
final layananKapalProvider = Provider<LayananKapal>((ref) {
  butuhSesiPengelola(ref);
  return pilihLayananKapal(
    appFlavor,
    kDebugMode,
    const String.fromEnvironment('ALAMAT_SERVER'),
    () => ref.watch(layananKapalServerProvider),
  );
});

/// Data tiruan hanya untuk dev debug tanpa alamat server, yaitu saat login
/// juga memakai akun dummy (`pilihKlienLogin`).
LayananKapal pilihLayananKapal(
  String? flavor,
  bool debug,
  String alamatServer,
  LayananKapal Function() layananServer,
) => flavor == 'dev' && debug && alamatServer.isEmpty
    ? LayananKapalTiruan()
    : layananServer();

/// Daftar kapal beserta akun pemiliknya.
class DaftarKapal extends UnmodifiableListView<KapalSaya> {
  DaftarKapal(super.kapal, {required this.idPengelola});

  final String idPengelola;
}

final daftarKapalProvider = FutureProvider.autoDispose<DaftarKapal>(
  (ref) async {
    final id = butuhSesiPengelola(ref);
    final kapal = await ref.watch(layananKapalProvider).daftar();
    return DaftarKapal(kapal, idPengelola: id);
  },
  // Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
  retry: (_, _) => null,
);

/// Daftar terakhir di [hasil], atau `null` bila belum ada untuk akun yang
/// sedang masuk.
///
/// Riverpod menyimpan data sebelumnya selama memuat ulang dan saat gagal. Data
/// itu berguna bila akunnya sama, tetapi tidak boleh tampil di akun lain.
List<KapalSaya>? kapalAkunIni(WidgetRef ref, AsyncValue<DaftarKapal> hasil) {
  final id = ref.watch(idPengelolaAktifProvider);
  final daftar = hasil.value;
  return daftar?.idPengelola == id ? daftar : null;
}

/// Nama kolom di kontrak API.
abstract final class KolomKapal {
  static const nama = 'nama_kapal';
  static const nomorRegistrasi = 'nomor_registrasi';
  static const pangkalan = 'pangkalan';
  static const catatan = 'catatan';
}

/// Kolom yang berbeda antara [lama] dan [baru], karena `PATCH /kapal/{id}`
/// hanya menerima kolom yang berubah.
Map<String, String?> perubahanProfil(ProfilKapal lama, ProfilKapal baru) => {
  if (baru.namaKapal != lama.namaKapal) KolomKapal.nama: baru.namaKapal,
  if (baru.nomorRegistrasi != lama.nomorRegistrasi)
    KolomKapal.nomorRegistrasi: baru.nomorRegistrasi,
  if (baru.pangkalan != lama.pangkalan) KolomKapal.pangkalan: baru.pangkalan,
  if (baru.catatan != lama.catatan) KolomKapal.catatan: baru.catatan,
};

/// Penolakan dari server. Bentuknya mengikuti skema `Galat` di kontrak API.
///
/// Turunan [GalatCatatan] supaya pesannya juga tampil apa adanya di Beranda dan
/// Pelayaran, yang ikut memuat daftar kapal.
class GalatKapal extends GalatCatatan {
  const GalatKapal(super.pesan, {this.kolom = const {}});

  /// Pesan per kolom, misalnya `nama_kapal`.
  final Map<String, String> kolom;
}

/// Kegagalan selain penolakan server, misalnya jaringan putus, diberi pesan
/// gangguan supaya pengguna selalu tahu permintaannya tidak berhasil.
GalatKapal bacaGalat(Object? galat) => galat is GalatKapal
    ? galat
    : const GalatKapal('Terjadi gangguan. Coba lagi nanti.');
