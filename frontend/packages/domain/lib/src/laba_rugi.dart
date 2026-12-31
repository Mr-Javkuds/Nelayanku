/// Satu penjualan ikan. Berat dalam perseratus kg, uang dalam rupiah.
typedef PenjualanDihitung = ({
  int jumlahX100,
  int hargaPerKg,

  /// Total yang tersimpan. Kosong bila belum pernah dihitung.
  int? total,
});

/// Pengeluaran satu kapal.
typedef BiayaDihitung = ({
  /// Kosong bila tidak ditautkan ke pelayaran mana pun.
  String? idPelayaran,

  /// Rupiah.
  int jumlah,
});

/// Laba/rugi satu pelayaran. Semua angka dalam rupiah.
typedef Keuangan = ({
  int pendapatan,
  int biayaOperasional,
  int biayaPerawatan,

  /// Negatif berarti rugi.
  int labaRugi,

  /// Tidak mengurangi [labaRugi] (D06).
  int biayaUmum,

  /// `true` bila pelayarannya Selesai atau Dibatalkan. `false` ditampilkan
  /// sebagai "sementara".
  bool isFinal,

  /// Ada penjualan yang total tersimpannya tidak sama dengan jumlah kali
  /// harga. [pendapatan] sudah memakai hasil hitung ulang.
  bool perluDicek,
});

/// Total penjualan, dibulatkan ke rupiah terdekat.
int hitungTotalPenjualan({required int jumlahX100, required int hargaPerKg}) =>
    (jumlahX100 * hargaPerKg + 50) ~/ 100;

/// Laba/rugi pelayaran [idPelayaran] (D06, SRD 5.2).
///
/// [penjualan] hanya dari pelayaran itu. [biaya] dan [perawatan] boleh dari
/// seluruh kapal: yang tertaut ke pelayaran lain dilewati, dan yang tidak
/// tertaut menjadi biaya umum. [ditutup] berarti pelayarannya Selesai atau
/// Dibatalkan, jadi datanya tidak dapat berubah lagi.
Keuangan hitungKeuangan({
  required String idPelayaran,
  required bool ditutup,
  required Iterable<PenjualanDihitung> penjualan,
  required Iterable<BiayaDihitung> biaya,
  required Iterable<BiayaDihitung> perawatan,
}) {
  var pendapatan = 0;
  var perluDicek = false;
  for (final (:jumlahX100, :hargaPerKg, :total) in penjualan) {
    final benar = hitungTotalPenjualan(
      jumlahX100: jumlahX100,
      hargaPerKg: hargaPerKg,
    );
    pendapatan += benar;
    if (total != null && total != benar) perluDicek = true;
  }

  final biayaOperasional = _jumlah(biaya, idPelayaran);
  final biayaPerawatan = _jumlah(perawatan, idPelayaran);
  return (
    pendapatan: pendapatan,
    biayaOperasional: biayaOperasional,
    biayaPerawatan: biayaPerawatan,
    labaRugi: pendapatan - biayaOperasional - biayaPerawatan,
    biayaUmum: _jumlah(biaya, null) + _jumlah(perawatan, null),
    isFinal: ditutup,
    perluDicek: perluDicek,
  );
}

int _jumlah(Iterable<BiayaDihitung> semua, String? idPelayaran) => semua
    .where((satu) => satu.idPelayaran == idPelayaran)
    .fold(0, (total, satu) => total + satu.jumlah);
