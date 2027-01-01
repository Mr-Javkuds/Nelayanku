import 'pelayaran.dart';

const batasBeratKgX100 = 10000000;
const batasHargaPerKg = 10000000;

Penolakan? periksaBerat(int beratX100) =>
    beratX100 > 0 && beratX100 <= batasBeratKgX100
    ? null
    : const Penolakan(
        'ISIAN_TIDAK_SAH',
        'Berat harus lebih dari 0 dan maksimal 100.000 kg.',
      );

Penolakan? periksaPenjualan({
  required int jumlahX100,
  required int hargaPerKg,
  required int stokX100,
  required String jenis,
}) {
  if (periksaBerat(jumlahX100) != null ||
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
  required int totalTangkapanBaruX100,
  required int sudahTerjualX100,
  required String jenis,
}) {
  if (totalTangkapanBaruX100 < sudahTerjualX100) {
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
        (_tanggal(tanggal).isBefore(_tanggal(waktuBerangkat)) ||
            _tanggal(tanggal).isAfter(_tanggal(sekarang)))
    ? const Penolakan(
        'TANGGAL_PERLU_KONFIRMASI',
        'Tanggal di luar rentang pelayaran. Konfirmasi bila sudah benar.',
      )
    : null;

Penolakan? periksaNamaJenisIkan(String nama, Iterable<String> namaAda) {
  final bersih = nama.trim();
  if (bersih.isEmpty || bersih.length > 80) {
    return const Penolakan(
      'ISIAN_TIDAK_SAH',
      'Nama jenis ikan wajib diisi (maks. 80 karakter).',
    );
  }
  if (namaAda.any((s) => s.trim().toLowerCase() == bersih.toLowerCase())) {
    return const Penolakan('NAMA_IKAN_DIPAKAI', 'Jenis ikan sudah ada.');
  }
  return null;
}

/// Hari menurut waktu setempat, karena waktu berangkat disimpan dalam UTC.
DateTime _tanggal(DateTime w) {
  final lokal = w.toLocal();
  return DateTime(lokal.year, lokal.month, lokal.day);
}

String _kg(int x100) {
  final kg = x100 / 100;
  final raw = kg.toStringAsFixed(2);
  final parts = raw.split('.');
  final whole = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  final fraction = parts.last == '00'
      ? ''
      : ',${parts.last.replaceFirst(RegExp(r'0+$'), '')}';
  return '$whole$fraction';
}
