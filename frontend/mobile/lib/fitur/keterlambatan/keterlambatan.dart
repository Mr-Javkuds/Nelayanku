import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui_kit/ui_kit.dart' show Tahap, formatTanggal;

import '../../app/sesi_provider.dart' show butuhSesiPengelola;
import '../beranda_pengelola/beranda_pengelola.dart' show PersinggahanTerakhir;
import '../pantauan/pantauan.dart' show GalatCatatan, PerubahanEstimasi;
import 'layanan_keterlambatan_tiruan.dart';

export '../beranda_pengelola/beranda_pengelola.dart' show PersinggahanTerakhir;

enum StatusKasus {
  aktif('Aktif'),

  /// Estimasinya sudah diperbarui.
  direset('Direset'),

  /// Pelayarannya sudah ditutup.
  selesai('Selesai');

  const StatusKasus(this.label);

  final String label;
}

typedef AmbangTerkirim = ({int hari, DateTime dikirimPada});

/// Mengikuti skema `Kasus` di `contracts/openapi.yaml`. Waktu dalam UTC.
typedef Kasus = ({
  String id,
  String namaKapal,
  String idPelayaran,
  String kodePelayaran,
  StatusKasus status,
  DateTime estimasiAcuan,

  /// Dihitung server, sampai sekarang atau sampai kasusnya ditutup.
  int hariTerlambat,
  List<AmbangTerkirim> ambangTerkirim,

  /// Kosong selama kasusnya aktif.
  DateTime? ditutupPada,
  int jumlahTindakLanjut,
  DateTime? tindakLanjutTerakhir,
});

typedef HalamanKasus = ({
  List<Kasus> data,

  /// Kosong bila ini halaman terakhir.
  String? kursorBerikutnya,
});

/// Tidak dapat diubah setelah disimpan (N06).
typedef TindakLanjut = ({
  DateTime waktu,
  String caraKontak,
  String hasil,
  String? catatan,
  String pelaku,
});

/// Cara kontak yang bisa dipilih di PGL-09.
enum CaraKontak {
  radio('Radio'),
  telepon('Telepon'),
  lainnya('Lainnya');

  const CaraKontak(this.nilai);

  /// Nilai di kontrak API, sekaligus tulisan di layar.
  final String nilai;
}

/// Mengikuti skema `BuatTindakLanjut` di `contracts/openapi.yaml`. Waktu dan
/// pelakunya diisi server.
typedef IsianTindakLanjut = ({
  CaraKontak caraKontak,
  String hasil,
  String? catatan,
});

/// Penolakan tindak lanjut dengan kalimat dari server untuk tiap kolom.
class GalatTindakLanjut extends GalatCatatan {
  const GalatTindakLanjut(super.pesan, {this.galatCaraKontak, this.galatHasil});

  final String? galatCaraKontak;
  final String? galatHasil;
}

/// Bagian skema `DetailKasus` yang tampil di layar.
typedef DetailKasus = ({
  Kasus kasus,

  /// Kapan data terakhir diterima dari HP Nelayan.
  DateTime? sinkronTerakhir,
  PersinggahanTerakhir? persinggahanTerakhir,

  /// Dari yang terlama. Kedua daftar urutannya sama.
  List<PerubahanEstimasi> riwayatEstimasi,
  List<TindakLanjut> tindakLanjut,
});

/// Kasus keterlambatan di semua kapal milik Pengelola yang sedang masuk
/// (API-8). Kasus dibuat dan ditutup oleh server.
///
/// Penolakan dilempar sebagai `GalatCatatan`.
abstract interface class LayananKeterlambatan {
  /// Kasus yang masih aktif, atau riwayatnya bila [aktif] bernilai `false`.
  /// Dari yang terbaru.
  Future<HalamanKasus> daftar({required bool aktif, String? kursor});

  Future<DetailKasus> detail(String idKasus);

  /// Kasus yang sudah ditutup tetap bisa dicatat. Penolakan kolom dilempar
  /// sebagai [GalatTindakLanjut].
  Future<void> catatTindakLanjut(String idKasus, IsianTindakLanjut isian);
}

/// Masih data tiruan. Ganti di sini setelah klien API-8 tersedia.
final layananKeterlambatanProvider = Provider<LayananKeterlambatan>((ref) {
  butuhSesiPengelola(ref);
  return LayananKeterlambatanTiruan();
});

/// Semua kasus aktif (`true`) atau riwayatnya (`false`).
final daftarKasusProvider = FutureProvider.autoDispose
    .family<List<Kasus>, bool>((ref, aktif) async {
      butuhSesiPengelola(ref);
      final layanan = ref.watch(layananKeterlambatanProvider);
      final semua = <Kasus>[];
      String? kursor;
      do {
        final halaman = await layanan.daftar(aktif: aktif, kursor: kursor);
        semua.addAll(halaman.data);
        kursor = halaman.kursorBerikutnya;
      } while (kursor != null);
      return semua;
      // Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
    }, retry: (_, _) => null);

final detailKasusProvider = FutureProvider.autoDispose
    .family<DetailKasus, String>((ref, id) {
      butuhSesiPengelola(ref);
      return ref.watch(layananKeterlambatanProvider).detail(id);
    }, retry: (_, _) => null);

String tulisTerlambat(int hari) =>
    hari == 0 ? 'Terlambat kurang dari 1 hari' : 'Terlambat $hari hari';

/// Keempat ambang notifikasi (D09). Yang sudah terbit memakai tanggal dari
/// server, sedangkan jadwal berikutnya hanya ada selama kasusnya aktif.
List<Tahap> tahapNotifikasi(Kasus kasus) {
  final terkirim = {
    for (final satu in kasus.ambangTerkirim) satu.hari: satu.dikirimPada,
  };
  Tahap tahap(int hari) {
    final tanggal =
        terkirim[hari] ??
        (kasus.status == StatusKasus.aktif
            ? jadwalAmbang(kasus.estimasiAcuan, hari)
            : null);
    final tulisan = [
      if (tanggal != null) formatTanggal(tanggal.toLocal()),
      if (hari == batasAmanHari) 'batas aman',
    ];
    return (
      label: hari == 14 ? '2 minggu' : '${hari ~/ 30} bulan',
      keterangan: tulisan.isEmpty ? null : tulisan.join('\n'),
      tercapai: terkirim.containsKey(hari),
    );
  }

  return ambangKeterlambatan.map(tahap).toList();
}
