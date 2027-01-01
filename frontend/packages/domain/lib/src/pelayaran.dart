/// Aturan siklus pelayaran (SRS-F03: D01, D02, D04).
library;

/// [teks] sama dengan `StatusPelayaran` di contracts/openapi.yaml.
enum StatusPelayaran {
  persiapan('Persiapan'),
  berlayar('Berlayar'),
  selesai('Selesai'),
  dibatalkan('Dibatalkan');

  const StatusPelayaran(this.teks);
  final String teks;

  /// Pelayaran aktif: belum Selesai dan belum Dibatalkan.
  bool get aktif => this == persiapan || this == berlayar;
}

/// [kode] sama dengan kode penolakan `POST /sync`; [pesan] untuk pengguna.
class Penolakan {
  const Penolakan(this.kode, this.pesan);
  final String kode;
  final String pesan;
}

/// Mengembalikan `null` bila pelayaran boleh dibuka.
///
/// [rencanaBerangkat] adalah tanggal kalender, jangan di-`toUtc()`.
Penolakan? periksaBukaPelayaran({
  required bool adaPelayaranAktif,
  required DateTime rencanaBerangkat,
  required DateTime estimasiPulang,
}) {
  if (adaPelayaranAktif) {
    return const Penolakan(
      'PELAYARAN_AKTIF_ADA',
      'Masih ada pelayaran aktif. Tutup atau batalkan dulu.',
    );
  }
  // Menurut kontrak, tanggal tanpa jam dibaca sebagai waktu Asia/Jakarta
  // (UTC+7). Jadi pukul 00.00 di Jakarta sama dengan pukul 17.00 UTC hari
  // sebelumnya, apa pun zona waktu HP.
  final awalHari = DateTime.utc(
    rencanaBerangkat.year,
    rencanaBerangkat.month,
    rencanaBerangkat.day,
  ).subtract(const Duration(hours: 7));
  if (estimasiPulang.isBefore(awalHari)) {
    return const Penolakan(
      'ISIAN_TIDAK_SAH',
      'Estimasi pulang tidak boleh sebelum rencana berangkat.',
    );
  }
  return null;
}

/// Mengembalikan `null` bila status boleh diubah dari [dari] ke [ke].
///
/// [totalItem] adalah jumlah item checklist yang belum dihapus; Berlayar
/// butuh minimal 1. [itemBelumSiap] ikut menghitung item Dikecualikan tanpa
/// alasan (D04).
Penolakan? periksaUbahStatus({
  required StatusPelayaran dari,
  required StatusPelayaran ke,
  required int totalItem,
  required int itemBelumSiap,
  required DateTime sekarang,
  String? alasan,
  DateTime? waktuBerangkat,
  DateTime? waktuPulang,
}) {
  final sah = switch (dari) {
    StatusPelayaran.persiapan =>
      ke == StatusPelayaran.berlayar || ke == StatusPelayaran.dibatalkan,
    StatusPelayaran.berlayar => ke == StatusPelayaran.selesai,
    StatusPelayaran.selesai || StatusPelayaran.dibatalkan => false,
  };
  if (!sah) {
    return Penolakan(
      'TRANSISI_TIDAK_SAH',
      dari.aktif
          ? 'Perubahan status tidak diperbolehkan.'
          : 'Pelayaran sudah Selesai/Dibatalkan dan hanya dapat dibaca.',
    );
  }
  if (ke == StatusPelayaran.berlayar && totalItem == 0) {
    return const Penolakan(
      'CHECKLIST_BELUM_SIAP',
      'Checklist masih kosong. Tambahkan minimal 1 item.',
    );
  }

  if (ke == StatusPelayaran.dibatalkan) {
    if (alasan == null || alasan.trim().isEmpty) {
      return _isianSalah('Alasan pembatalan wajib diisi.');
    }
    return null;
  }

  if (waktuBerangkat == null) {
    return _isianSalah('Waktu berangkat wajib diisi.');
  }
  if (ke == StatusPelayaran.berlayar) {
    if (_lewatSekarang(waktuBerangkat, sekarang)) {
      return _isianSalah('Waktu tidak boleh lebih dari waktu sekarang.');
    }
    if (itemBelumSiap > 0) {
      return Penolakan(
        'CHECKLIST_BELUM_SIAP',
        '$itemBelumSiap item belum siap. '
            'Tandai siap atau kecualikan dengan alasan.',
      );
    }
    return null;
  }

  if (waktuPulang == null) {
    return _isianSalah('Waktu pulang aktual wajib diisi.');
  }
  if (_lewatSekarang(waktuPulang, sekarang)) {
    return _isianSalah('Waktu tidak boleh lebih dari waktu sekarang.');
  }
  // Layar hanya menampilkan menit, jadi detik tidak ikut dibandingkan.
  if (_keMenit(waktuPulang).isBefore(_keMenit(waktuBerangkat))) {
    return _isianSalah(
      'Waktu tidak boleh lebih awal dari ${_tanggalJam(waktuBerangkat)}.',
    );
  }
  return null;
}

DateTime _keMenit(DateTime waktu) =>
    waktu.copyWith(second: 0, millisecond: 0, microsecond: 0);

bool _lewatSekarang(DateTime waktu, DateTime sekarang) =>
    _keMenit(waktu).isAfter(_keMenit(sekarang));

Penolakan _isianSalah(String pesan) => Penolakan('ISIAN_TIDAK_SAH', pesan);

/// Contoh: "3 Jun 2026, 05.10" (waktu HP).
String _tanggalJam(DateTime waktu) {
  const bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  final w = waktu.toLocal();
  String duaAngka(int n) => n.toString().padLeft(2, '0');
  return '${w.day} ${bulan[w.month - 1]} ${w.year}, '
      '${duaAngka(w.hour)}.${duaAngka(w.minute)}';
}
