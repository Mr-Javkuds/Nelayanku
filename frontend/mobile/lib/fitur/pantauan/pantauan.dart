import 'package:domain/domain.dart' show Keuangan;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/peran.dart' show Peran;
import '../../app/sesi_provider.dart'
    show butuhSesiPengelola, idPengelolaAktifProvider;
import '../biaya/biaya.dart';
import '../kapal/kapal.dart' show KapalSaya;
import '../perawatan/perawatan.dart';
import '../perbekalan/perbekalan.dart';
import 'layanan_pantauan_tiruan.dart';

export 'package:domain/domain.dart' show Keuangan;

export '../../app/peran.dart' show Peran;
export '../biaya/biaya.dart' show CatatanBiaya, KategoriBiaya;
export '../catatan/catatan.dart';
export '../kapal/kapal.dart'
    show KapalSaya, StatusAktif, daftarKapalProvider, kapalAkunIni;
export '../perawatan/perawatan.dart'
    show CatatanPerawatan, JenisPerawatan, StatusPerawatan;
export '../perbekalan/perbekalan.dart' show ItemPerbekalan;

enum StatusPelayaran {
  persiapan(TandaStatus.persiapan),
  berlayar(TandaStatus.berlayar),
  selesai(TandaStatus.selesai),
  dibatalkan(TandaStatus.dibatalkan);

  const StatusPelayaran(this.tanda);

  final TandaStatus tanda;

  bool get aktif => this == persiapan || this == berlayar;
}

/// Mengikuti skema `Pelayaran` di `contracts/openapi.yaml`. Waktu dalam UTC.
typedef Pelayaran = ({
  String id,
  String idKapal,
  String kode,
  StatusPelayaran status,

  /// Tanggal saja, tanpa jam.
  DateTime rencanaBerangkat,
  DateTime? waktuBerangkat,
  DateTime estimasiPulang,
  DateTime? waktuPulangAktual,
  String? alasanBatal,

  /// Tanda administratif dari server, bukan status pelayaran (D09).
  bool terlambat,

  /// Dikirim balik saat mengubah, supaya perubahan orang lain tidak tertimpa.
  int versi,
});

typedef HalamanPelayaran = ({
  List<Pelayaran> data,

  /// Kosong bila ini halaman terakhir.
  String? kursorBerikutnya,
});

enum StatusChecklist {
  siap('siap', NadaLabel.sukses),
  belumSiap('belum siap', NadaLabel.peringatan),
  dikecualikan('dikecualikan', NadaLabel.netral);

  const StatusChecklist(this.label, this.nada);

  final String label;
  final NadaLabel nada;
}

typedef ItemChecklist = ({
  String nama,
  String kategori,
  StatusChecklist status,
  String? alasanPengecualian,
});

typedef Persinggahan = ({
  String lokasi,
  DateTime tiba,
  DateTime? berangkat,
  String? catatan,
});

/// Berat dalam perseratus kg.
typedef Tangkapan = ({
  String namaIkan,
  int beratX100,
  DateTime tanggal,
  String? lokasiPerairan,
});

typedef StokIkan = ({String namaIkan, int stokX100});

typedef Penjualan = ({
  String namaIkan,
  int jumlahX100,
  int hargaPerKg,

  /// Rupiah, dihitung server.
  int total,
  DateTime tanggal,
  String lokasi,
  String? pembeli,
});

/// Mengikuti skema `DetailPelayaran` di `contracts/openapi.yaml`.
typedef DetailPelayaran = ({
  Pelayaran pelayaran,

  /// Kapan data terakhir diterima dari HP Nelayan (UTC).
  DateTime? sinkronTerakhir,
  List<ItemChecklist> checklist,
  List<Persinggahan> persinggahan,
  List<Tangkapan> tangkapan,
  List<StokIkan> stokIkan,
  List<Penjualan> penjualan,

  /// Hanya yang tertaut ke pelayaran ini.
  List<CatatanBiaya> biaya,

  /// Hanya yang tertaut ke pelayaran ini.
  List<CatatanPerawatan> perawatan,
});

/// Riwayat berjenis `ESTIMASI` (SRS-F04).
typedef PerubahanEstimasi = ({
  /// Kosong untuk estimasi awal.
  DateTime? lama,
  DateTime baru,
  String? alasan,
  DateTime waktu,
  String pelaku,
  Peran peranPelaku,
});

/// Pelayaran di kapal milik Pengelola yang sedang masuk (API-10, API-15).
///
/// Hanya baca. Penolakan dilempar sebagai [GalatCatatan].
abstract interface class LayananPantauan {
  /// Dari rencana berangkat terbaru.
  Future<HalamanPelayaran> daftar(String idKapal, {String? kursor});

  Future<DetailPelayaran> detail(String idPelayaran);

  /// Dari yang terlama.
  Future<List<PerubahanEstimasi>> riwayatEstimasi(String idPelayaran);
}

/// MENUNGGU INTEGRASI: data yang kontraknya masih usulan di PR #27 dan belum
/// ada di `develop` (API-6, API-16).
///
/// Dipisah dari [LayananPantauan] supaya bisa disesuaikan tanpa mengubah bagian
/// yang kontraknya sudah pasti.
abstract interface class LayananPantauanUsulan {
  Future<Keuangan> keuangan(String idPelayaran);

  /// Stok kapal saat ini, tidak terikat ke satu pelayaran.
  Future<List<ItemPerbekalan>> perbekalan(String idKapal);

  /// Semua perawatan kapal, tertaut pelayaran maupun tidak.
  Future<List<CatatanPerawatan>> perawatan(String idKapal);
}

/// Masih data tiruan. Ganti di sini setelah klien API pelayaran tersedia.
final layananPantauanProvider = Provider<LayananPantauan>((ref) {
  butuhSesiPengelola(ref);
  return LayananPantauanTiruan();
});

/// Masih data tiruan. Ganti di sini setelah kontrak di PR #27 masuk `develop`
/// dan klien API-nya tersedia.
final layananPantauanUsulanProvider = Provider<LayananPantauanUsulan>((ref) {
  butuhSesiPengelola(ref);
  return LayananPantauanUsulanTiruan();
});

/// Waktu sekarang, dapat diganti di tes.
final sekarangProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Id kapal yang dipilih Pengelola. Kosong berarti belum memilih, dan selalu
/// dibersihkan saat sesi Pengelola keluar atau berganti akun.
final idKapalPilihanProvider = NotifierProvider<IdKapalPilihan, String?>(
  IdKapalPilihan.new,
);

class IdKapalPilihan extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(idPengelolaAktifProvider);
    return null;
  }

  void pilih(String id) {
    if (ref.read(idPengelolaAktifProvider) == null) return;
    state = id;
  }
}

/// Kapal dengan [id], atau kapal pertama bila belum memilih atau kapalnya sudah
/// tidak ada.
KapalSaya? kapalTerpilih(List<KapalSaya> semua, String? id) {
  for (final kapal in semua) {
    if (kapal.id == id) return kapal;
  }
  return semua.firstOrNull;
}

/// Semua pelayaran satu kapal. Halamannya dimuat sampai habis karena satu
/// pelayaran berlangsung berbulan-bulan, jadi jumlahnya sedikit.
final daftarPelayaranProvider = FutureProvider.autoDispose
    .family<List<Pelayaran>, String>((ref, idKapal) async {
      final layanan = ref.watch(layananPantauanProvider);
      final semua = <Pelayaran>[];
      String? kursor;
      do {
        final halaman = await layanan.daftar(idKapal, kursor: kursor);
        semua.addAll(halaman.data);
        kursor = halaman.kursorBerikutnya;
      } while (kursor != null);
      return semua;
    }, retry: _tanpaUlang);

final detailPelayaranProvider = FutureProvider.autoDispose
    .family<DetailPelayaran, String>(
      (ref, id) => ref.watch(layananPantauanProvider).detail(id),
      retry: _tanpaUlang,
    );

final riwayatEstimasiProvider = FutureProvider.autoDispose
    .family<List<PerubahanEstimasi>, String>(
      (ref, id) => ref.watch(layananPantauanProvider).riwayatEstimasi(id),
      retry: _tanpaUlang,
    );

final keuanganPelayaranProvider = FutureProvider.autoDispose
    .family<Keuangan, String>(
      (ref, id) => ref.watch(layananPantauanUsulanProvider).keuangan(id),
      retry: _tanpaUlang,
    );

final perbekalanKapalProvider = FutureProvider.autoDispose
    .family<List<ItemPerbekalan>, String>(
      (ref, idKapal) =>
          ref.watch(layananPantauanUsulanProvider).perbekalan(idKapal),
      retry: _tanpaUlang,
    );

final perawatanKapalProvider = FutureProvider.autoDispose
    .family<List<CatatanPerawatan>, String>(
      (ref, idKapal) =>
          ref.watch(layananPantauanUsulanProvider).perawatan(idKapal),
      retry: _tanpaUlang,
    );

/// Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
Duration? _tanpaUlang(int percobaan, Object galat) => null;

/// Selisih hari kalender dari [sekarang] ke [tujuan]. Negatif berarti sudah
/// lewat.
int sisaHari(DateTime tujuan, DateTime sekarang) =>
    // Lewat UTC supaya pergantian jam musiman tidak menggeser hitungan.
    DateTime.utc(tujuan.year, tujuan.month, tujuan.day)
        .difference(DateTime.utc(sekarang.year, sekarang.month, sekarang.day))
        .inDays;

/// Contoh: `H-7`, `hari ini`, atau `lewat 36 hari`.
String tulisSisaHari(int sisa) => switch (sisa) {
  0 => 'hari ini',
  > 0 => 'H-$sisa',
  _ => 'lewat ${-sisa} hari',
};

/// Bagian perjalanan yang sudah ditempuh menurut waktunya, dari 0 sampai 1.
double kemajuanPelayaran({
  required DateTime berangkat,
  required DateTime estimasi,
  required DateTime sekarang,
}) {
  final seluruhnya = estimasi.difference(berangkat).inMinutes;
  if (seluruhnya <= 0) return 1;
  final ditempuh = sekarang.difference(berangkat).inMinutes;
  return (ditempuh / seluruhnya).clamp(0, 1).toDouble();
}

String tulisBerat(int beratX100) => '${formatAngka(beratX100, desimal: 2)} kg';

/// Kalimat dari catatan terbaru, atau `null` bila belum ada catatan.
String? kabarTerakhir(DetailPelayaran detail) {
  if (detail.pelayaran.status == StatusPelayaran.selesai) {
    return 'Kapal sudah pulang. Pelayaran ditutup.';
  }
  final kabar = <(DateTime, String)>[
    // Yang lebih dulu ditulis di sini menang bila tanggalnya sama.
    for (final satu in detail.penjualan)
      (
        satu.tanggal,
        'Penjualan ${satu.namaIkan} ${tulisBerat(satu.jumlahX100)} di '
            '${satu.lokasi}.',
      ),
    for (final satu in detail.tangkapan)
      (
        satu.tanggal,
        [
          'Tangkapan ${satu.namaIkan} ${tulisBerat(satu.beratX100)}',
          if (satu.lokasiPerairan != null) ' di ${satu.lokasiPerairan}',
          '.',
        ].join(),
      ),
    for (final satu in detail.persinggahan)
      (satu.berangkat ?? satu.tiba, 'Singgah di ${satu.lokasi}.'),
  ];
  (DateTime, String)? terbaru;
  for (final satu in kabar) {
    if (terbaru == null || satu.$1.isAfter(terbaru.$1)) terbaru = satu;
  }
  return terbaru?.$2;
}

/// Dari yang terbaru.
List<T> terbaruDulu<T>(List<T> semua, DateTime Function(T) tanggal) =>
    [...semua]..sort((a, b) => tanggal(b).compareTo(tanggal(a)));
