/// Pelayaran yang bisa ditautkan ke pembelian, perawatan, dan biaya.
typedef PelayaranCatatan = ({
  String idLokal,

  /// Kosong bila pelayarannya dibuka tanpa sinyal dan belum tersinkron.
  String? kode,

  /// Selesai atau Dibatalkan, jadi catatannya hanya bisa dibaca.
  bool ditutup,
});

String tulisPelayaran(PelayaranCatatan pelayaran) =>
    pelayaran.kode ?? 'Pelayaran baru · belum sinkron';

const pesanPelayaranDitutup =
    'Pelayaran sudah ditutup, datanya tidak dapat diubah.';

/// Penolakan dengan kalimat yang ditampilkan apa adanya ke pengguna.
class GalatCatatan implements Exception {
  const GalatCatatan(this.pesan);

  final String pesan;
}

/// Kegagalan selain penolakan diberi pesan gangguan supaya pengguna selalu
/// tahu datanya tidak tersimpan.
String bacaGalat(Object? galat) =>
    galat is GalatCatatan ? galat.pesan : 'Terjadi gangguan. Coba lagi nanti.';
