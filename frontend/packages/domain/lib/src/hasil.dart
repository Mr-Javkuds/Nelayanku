import 'pelayaran.dart';

const batasBeratKgX100 = 10000000;
const batasHargaPerKg = 10000000;

Penolakan? periksaPenjualan({
  required int jumlahX100,
  required int hargaPerKg,
  required int stokX100,
  required String jenis,
}) {
  if (jumlahX100 <= 0 ||
      jumlahX100 > batasBeratKgX100 ||
      hargaPerKg <= 0 ||
      hargaPerKg > batasHargaPerKg) {
    return const Penolakan('ISIAN_TIDAK_SAH', 'Jumlah atau harga tidak sah.');
  }
  if (jumlahX100 > stokX100) {
    return Penolakan(
      'STOK_TIDAK_CUKUP',
      'Stok $jenis tersedia ${_kg(stokX100)} kg; jumlah dijual ${_kg(jumlahX100)} kg.',
    );
  }
  return null;
}

Penolakan? periksaUbahTangkapan({
  required int beratBaruX100,
  required int sudahTerjualX100,
  required String jenis,
}) {
  if (beratBaruX100 < 0 || beratBaruX100 < sudahTerjualX100) {
    return Penolakan(
      'TANGKAPAN_SUDAH_TERJUAL',
      'Tidak bisa diubah. ${_kg(sudahTerjualX100)} kg $jenis dari pelayaran ini sudah terjual.',
    );
  }
  return null;
}

Penolakan? periksaTanggalHasil({
  required DateTime tanggal,
  required DateTime waktuBerangkat,
  required DateTime sekarang,
  required bool dikonfirmasi,
}) =>
    !dikonfirmasi &&
        (tanggal.isBefore(waktuBerangkat) || tanggal.isAfter(sekarang))
    ? const Penolakan(
        'TANGGAL_PERLU_KONFIRMASI',
        'Tanggal di luar rentang pelayaran. Konfirmasi bila sudah benar.',
      )
    : null;

Penolakan? periksaNamaJenisIkan(String nama, Iterable<String> namaAda) {
  if (nama.trim().isEmpty || nama.length > 80) {
    return const Penolakan(
      'ISIAN_TIDAK_SAH',
      'Nama jenis ikan wajib diisi (maks. 80 karakter).',
    );
  }
  if (namaAda.any((s) => s.toLowerCase() == nama.toLowerCase())) {
    return const Penolakan('NAMA_IKAN_DIPAKAI', 'Jenis ikan sudah ada.');
  }
  return null;
}

String _kg(int x100) => (x100 / 100).toStringAsFixed(2);
