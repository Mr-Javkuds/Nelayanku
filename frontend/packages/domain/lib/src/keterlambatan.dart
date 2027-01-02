/// Hari terlambat saat notifikasi terbit: 2 minggu, 1 bulan, 2 bulan, dan
/// batas aman 3 bulan (D09).
const ambangKeterlambatan = [14, 30, 60, batasAmanHari];

const batasAmanHari = 90;

/// Waktu ambang [hari] tercapai bila estimasinya tidak diperbarui.
DateTime jadwalAmbang(DateTime estimasiAcuan, int hari) =>
    estimasiAcuan.add(Duration(days: hari));
