/// Menghitung rasio progres perjalanan dari [waktuBerangkat] menuju
/// [estimasiPulang]. Mengembalikan `null` bila rentangnya tidak valid.
double? hitungProgresPelayaran({
  required DateTime? waktuBerangkat,
  required DateTime estimasiPulang,
  DateTime? sekarang,
}) {
  if (waktuBerangkat == null) return null;
  final mulai = waktuBerangkat.toUtc();
  final target = estimasiPulang.toUtc();
  final total = target.difference(mulai).inSeconds;
  if (total <= 0) return null;
  final lewat = (sekarang ?? DateTime.now())
      .toUtc()
      .difference(mulai)
      .inSeconds;
  return (lewat / total).clamp(0.0, 1.0);
}
