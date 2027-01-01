- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F04, D08, N06, NEL-06
- Perubahan: Perbaiki `ubahEstimasiPelayaran` di `database_lokal.dart`: menerima `sesi`, menolak peran selain Nelayan (`AKSES_DITOLAK`), kapal lain/tidak ada (`TIDAK_DITEMUKAN`), pelayaran tidak Berlayar (`PELAYARAN_TIDAK_BERLAYAR` / `PELAYARAN_SUDAH_DITUTUP`), dan alasan kosong (`ISIAN_TIDAK_SAH` "Alasan perubahan wajib diisi."). Estimasi yang sudah lewat tetap diterima. Mencatat riwayat `ESTIMASI` dan mengantre operasi `buat` entitas `estimasi` sesuai `contracts/openapi.yaml` dalam satu transaksi.
- Uji: Lulus (Zamil, commit 69d5471). dart format 0 berubah (mobile 190, domain 9); flutter analyze dan dart analyze bersih; tes mobile 673 lulus, domain 30 lulus; build APK debug lulus (`app-dev-debug.apk`). Zadine 1: alasan wajib (`database_lokal.dart:1132-1138`), penolakan peran/kapal/status (`database_lokal.dart:1108-1131`), estimasi lewat diterima (`database_lokal.dart:1100-1172`), riwayat dan antrean sinkron sesuai `contracts/openapi.yaml` (`database_lokal.dart:1140-1171`) — Sesuai. Catatan cakupan rendah: status `Dibatalkan` belum diuji eksplisit di `tabel_pelayaran_test.dart`.

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: feat
- ID: SRS-F04, D08, NEL-06
- Perubahan: Menambah layar Perbarui estimasi pulang untuk Nelayan (`HalamanPerbaruiEstimasi`) dengan aksi simpan lewat callback `onSimpan`. Menampilkan estimasi saat ini dan lama terlambat bila terlewat, kalender mulai dari rencana berangkat tanpa batas atas durasi (D08) termasuk menerima estimasi yang sudah lewat, validasi alasan perubahan wajib diisi, serta riwayat memakai `RiwayatEstimasi` apa adanya.
- Uji: Belum lulus (Zamil, commit 69d5471). dart format 0 berubah; analyze bersih; tes mobile 673 lulus, domain 30 lulus; build APK debug lulus. Validasi alasan kosong, rentang tanggal tanpa batas atas (D08), serta teks/tampilan form Sesuai. Temuan tinggi Zadine 1 (terverifikasi): `HalamanPerbaruiEstimasi` (`halaman_perbarui_estimasi.dart:169`) memakai `RiwayatEstimasi` (`riwayat_estimasi.dart:16`) -> `riwayatEstimasiProvider` -> `layananPantauanProvider` (`pantauan.dart:172-175,236-240`) yang memanggil `butuhSesiPengelola` (`sesi_provider.dart:40-46`) dan memakai `LayananPantauanTiruan()`. Untuk sesi Nelayan, bagian "Riwayat estimasi" selalu melempar `StateError` dan menampilkan galat `'Terjadi gangguan. Coba lagi nanti.'`. Tertutup di tes karena `halaman_perbarui_estimasi_test.dart:26` meng-override provider tersebut.

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F04, D08, NEL-06
- Perubahan: Layar Perbarui estimasi pulang disambungkan ke rute `/nelayan/pelayaran/:id/estimasi`, tombol "Perbarui estimasi" di detail pelayaran (Berlayar), `DatabaseLokal.ubahEstimasiPelayaran`, dan tawaran "Perbarui estimasi pulang?" setelah persinggahan tersimpan.
- Uji: Belum lulus (Zamil, commit 69d5471). dart format 0 berubah; analyze bersih; tes mobile 673 lulus, domain 30 lulus; build APK debug lulus. Tombol "Perbarui estimasi" di detail pelayaran (`halaman_detail_pelayaran.dart:149-151`, `rute.dart:308`), tawaran "Perbarui estimasi pulang?" setelah simpan persinggahan baru (`persinggahan.dart:166-181`), serta tombol ubah data ditolak di persinggahan (`rute.dart:131-133,226-266,329`, `persinggahan.dart:98,107,204-224`) Sesuai dan tanpa regresi merge PR 63 atau `origin/develop`. Temuan tinggi terkait di `rute.dart:552`: masih me-invalidate `riwayatEstimasiProvider(idLokal)` milik Pengelola alih-alih membaca tabel `riwayat` di `DatabaseLokal`. Catatan kecil: pada mode ubah persinggahan (`idDiubah != null` dari NEL-16), tawaran estimasi batal karena `pop()` di `halaman_persinggahan.dart:270` meng-unmount widget (`!context.mounted`). Cakupan rendah: `rute_estimasi_test.dart` belum menguji bagian riwayat tanpa override dan baris `riwayat` DB pascasimpan.

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F04, D08, NEL-06
- Perubahan: Ganti sumber "Riwayat estimasi" di layar NEL-06 dari `riwayatEstimasiProvider` (Pengelola) ke `dataEstimasiLokalProvider` yang memantau tabel `riwayat` jenis `ESTIMASI` lewat `DatabaseLokal.pantauPelayaran` (`estimasi.dart`, `halaman_perbarui_estimasi.dart`, `rute.dart`). Hapus `invalidate(riwayatEstimasiProvider)` di `rute.dart` dan override provider Pengelola di `halaman_perbarui_estimasi_test.dart`. Tambah tes rute tanpa override di `rute_estimasi_test.dart` (filter `STATUS`, tampil dan bertambah setelah simpan) serta kasus status `Dibatalkan` di `tabel_pelayaran_test.dart`.
- Uji: Belum
