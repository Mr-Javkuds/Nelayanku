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
- Uji: Lulus (Zamil, commit 1f74cbc; temuan tinggi pada 69d5471 sudah diperbaiki di entri Addin 2027-01-02). dart format 0 berubah (mobile 190, domain 9); flutter analyze dan dart analyze bersih; tes mobile 674 lulus, domain 30 lulus; build APK debug lulus (`app-dev-debug.apk`). Validasi alasan kosong, rentang tanggal tanpa batas atas (D08), teks/tampilan form, serta tampilan `DaftarEstimasi` tanpa provider Pengelola Sesuai (Zadine 1).

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F04, D08, NEL-06
- Perubahan: Layar Perbarui estimasi pulang disambungkan ke rute `/nelayan/pelayaran/:id/estimasi`, tombol "Perbarui estimasi" di detail pelayaran (Berlayar), `DatabaseLokal.ubahEstimasiPelayaran`, dan tawaran "Perbarui estimasi pulang?" setelah persinggahan tersimpan.
- Uji: Lulus (Zamil, commit 1f74cbc; temuan tinggi pada 69d5471 sudah diperbaiki di entri Addin 2027-01-02). dart format 0 berubah (mobile 190, domain 9); flutter analyze dan dart analyze bersih; tes mobile 674 lulus, domain 30 lulus; build APK debug lulus (`app-dev-debug.apk`). Tombol "Perbarui estimasi" di detail pelayaran, tawaran "Perbarui estimasi pulang?" setelah simpan persinggahan baru, serta tombol ubah data ditolak di persinggahan Sesuai; `rute.dart` sudah memakai `dataEstimasiLokalProvider` tanpa `invalidate(riwayatEstimasiProvider)`. Catatan kecil non-bloker: pada mode ubah persinggahan (`idDiubah != null` dari NEL-16), tawaran estimasi batal karena `pop()` di `halaman_persinggahan.dart:270` meng-unmount widget (`!context.mounted`).

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F04, D08, NEL-06
- Perubahan: Ganti sumber "Riwayat estimasi" di layar NEL-06 dari `riwayatEstimasiProvider` (Pengelola) ke `dataEstimasiLokalProvider` yang memantau tabel `riwayat` jenis `ESTIMASI` lewat `DatabaseLokal.pantauPelayaran` (`estimasi.dart`, `halaman_perbarui_estimasi.dart`, `rute.dart`). Hapus `invalidate(riwayatEstimasiProvider)` di `rute.dart` dan override provider Pengelola di `halaman_perbarui_estimasi_test.dart`. Tambah tes rute tanpa override di `rute_estimasi_test.dart` (filter `STATUS`, tampil dan bertambah setelah simpan) serta kasus status `Dibatalkan` di `tabel_pelayaran_test.dart`.
- Uji: Lulus (Zamil, commit 1f74cbc). dart format 0 berubah (mobile 190, domain 9); flutter analyze dan dart analyze bersih; tes mobile 674 lulus, domain 30 lulus; build APK debug lulus (`app-dev-debug.apk`, 13,1s). Zadine 1 memeriksa `67807fb..1f74cbc` (7/7 butir Sesuai, tanpa regresi): selisih hanya 7 berkas perbaikan (`origin/develop...1f74cbc` 9 berkas murni NEL-06); layar NEL-06 sesi Nelayan memuat riwayat tanpa galat "Terjadi gangguan" (`rute.dart:499-539`, `estimasi.dart:14-46`, `halaman_perbarui_estimasi.dart:26,37,172`); riwayat bertambah otomatis setelah simpan via `StreamProvider`; hanya baris `ESTIMASI` milik kapal sesi yang tampil (`database_lokal.dart:1077-1080`, `estimasi.dart:30`); tes baru tanpa override `riwayatEstimasiProvider` maupun `layananPantauanProvider` (`rute_estimasi_test.dart:79-126`, `halaman_perbarui_estimasi_test.dart:23-33`); tidak ada jalur Nelayan yang memanggil `butuhSesiPengelola`; status `Dibatalkan` diuji eksplisit (`tabel_pelayaran_test.dart:210-218`). Catatan cakupan kecil non-bloker: urutan visual terbaru di atas dan isolasi kapal langsung via `dataEstimasiLokalProvider` belum punya asersi eksplisit di `rute_estimasi_test.dart`.

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F04, D08, NEL-06
- Perubahan: Gabungkan `origin/develop` (PR 73, `527a353`) dan perbaiki 2 temuan review PR 72: (1) kosongkan `_estimasiBaru` di awal pada `HalamanPerbaruiEstimasi` sehingga Simpan tanpa memilih tanggal ditolak seperti PGL-06; (2) dukung perbaikan operasi `estimasi` ditolak di layar Sinkron (`ruteUbah` membuka `/nelayan/pelayaran/:id/estimasi` saat belum ditutup, dan `database_lokal.dart` memakai `_tabelData` untuk `_idPelayaran`, `bisaDibuang`, serta `buangDataDitolak` tanpa membuka `batalkanHapus` untuk tabel `riwayat`, plus tampilkan `estimasi_baru` pada dialog buang di `halaman_status_sinkronisasi.dart`). Sesuaikan dan tambah tes di `halaman_perbarui_estimasi_test.dart`, `rute_estimasi_test.dart`, `rute_ubah_ditolak_test.dart`, dan `batalkan_hapus_test.dart`.
- Uji: Lulus dengan temuan Sedang (Zamil, commit e883340). dart format 0 berubah (mobile 190, domain 9); flutter analyze dan dart analyze bersih; tes domain 30 lulus, mobile 677 lulus (00:51); build APK debug lulus (`app-dev-debug.apk`, 44,8s). Zadine 1 (`fb76f6f..e883340`): 9 berkas perbaikan sesuai, kolom estimasi baru kosong di awal dan tolak simpan tanpa tanggal (`'Estimasi pulang wajib diisi.'`), estimasi ditolak saat Selesai/Dibatalkan bisa dibuang dengan data lain utuh, saat Persiapan tampil banner tanpa form, PR 73 (`527a353`) tidak berubah, tidak ada operasi lain jadi bisa dibuang. Temuan Sedang (terverifikasi): saat Nelayan memperbaiki estimasi ditolak pada pelayaran `Berlayar`, `ubahEstimasiPelayaran` (`database_lokal.dart:1144-1174`) membuat `idRiwayat` & operasi `buat` baru tanpa memanggil `perbaikiOperasiDitolak`, sehingga baris `ditolak` lama tetap menggantung di "Perlu diperbaiki" dan terus dihitung `hitungDitolakPelayaran` sampai pelayaran ditutup. Catatan rendah: `_sebutData` di `halaman_status_sinkronisasi.dart:246-248` memakai `formatTanggal(DateTime.parse(tanggal))` tanpa `.toLocal()`; `buangDataDitolak` pada pelayaran ditutup tidak me-rollback `estimasiPulang`; cakupan tes terpisah untuk terlambat 3 hari + alasan saja, `SYS-AUTH-3` pada `buangDataDitolak` estimasi, dan tes widget `'Buang data ini'` belum ada.

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F04, D08, NEL-06
- Perubahan: Perbaiki temuan Sedang dan Rendah uji ulang PR 72: (1) kaitkan `idOperasiDitolak` lewat query `?perbaiki=<idOperasi>` dari `ruteUbah` ke `_LayarEstimasi` dan `DatabaseLokal.ubahEstimasiPelayaran` sehingga simpan perbaikan pada pelayaran `Berlayar` milik kapal dan pelayaran sesi memperbarui baris `riwayat` dan memanggil `perbaikiOperasiDitolak` (baris ditolak lama hilang dan `hitungDitolakPelayaran` turun); (2) pakai `.toLocal()` untuk `estimasi_baru` saja di `_sebutData` (`halaman_status_sinkronisasi.dart`). Tambah tes di `rute_ubah_ditolak_test.dart` dan `batalkan_hapus_test.dart`.
- Uji: Lulus (Zamil, commit a1ef775). dart format 0 berubah (mobile 190, domain 9); flutter analyze dan dart analyze bersih; tes domain 30 lulus, mobile 678 lulus (00:55); build APK debug lulus (`app-dev-debug.apk`, 24,3s). Zadine 1 (`294245e..a1ef775`, 7/7 butir Sesuai, tanpa temuan Kritis/Tinggi/Sedang dan tanpa regresi): selisih tepat 6 berkas perbaikan; alur `Berlayar` ditolak lalu diperbaiki menghapus baris ditolak lama, menurunkan `hitungDitolakPelayaran`, serta mempertahankan satu baris `riwayat` dengan `id_lokal` dan `nilaiLama` sama; `idOperasiDitolak` milik kapal lain/pelayaran lain/entitas lain/bukan `ditolak`/palsu tidak disentuh; pembuangan saat pelayaran ditutup tidak berubah; tidak ada operasi sinkron lain ikut terhapus/berubah; `.toLocal()` diterapkan khusus untuk `estimasi_baru` di dialog buang (`halaman_status_sinkronisasi.dart:246-249`). Catatan kecil non-bloker: `batalkan_hapus_test.dart` belum menguji eksplisit `idOperasiDitolak` entitas/pelayaran lain/bukan `ditolak`, dan tampilan `.toLocal()` di dialog buang belum punya tes widget khusus.
