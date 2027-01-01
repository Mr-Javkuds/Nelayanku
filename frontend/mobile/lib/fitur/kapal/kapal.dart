import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/sesi_provider.dart' show butuhSesiPengelola;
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

/// Masih data tiruan. Ganti di sini setelah klien API kapal tersedia.
final layananKapalProvider = Provider<LayananKapal>((ref) {
  butuhSesiPengelola(ref);
  return LayananKapalTiruan();
});

final daftarKapalProvider = FutureProvider.autoDispose<List<KapalSaya>>(
  (ref) {
    butuhSesiPengelola(ref);
    return ref.watch(layananKapalProvider).daftar();
  },
  // Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
  retry: (_, _) => null,
);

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
class GalatKapal implements Exception {
  const GalatKapal(this.pesan, {this.kolom = const {}});

  /// Kalimat untuk pengguna, ditampilkan apa adanya.
  final String pesan;

  /// Pesan per kolom, misalnya `nama_kapal`.
  final Map<String, String> kolom;
}

/// Kegagalan selain penolakan server, misalnya jaringan putus, diberi pesan
/// gangguan supaya pengguna selalu tahu permintaannya tidak berhasil.
GalatKapal bacaGalat(Object? galat) => galat is GalatKapal
    ? galat
    : const GalatKapal('Terjadi gangguan. Coba lagi nanti.');
