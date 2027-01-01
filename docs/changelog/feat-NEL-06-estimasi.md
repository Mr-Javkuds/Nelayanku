- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F04, D08, N06, NEL-06
- Perubahan: Perbaiki `ubahEstimasiPelayaran` di `database_lokal.dart`: menerima `sesi`, menolak peran selain Nelayan (`AKSES_DITOLAK`), kapal lain/tidak ada (`TIDAK_DITEMUKAN`), pelayaran tidak Berlayar (`PELAYARAN_TIDAK_BERLAYAR` / `PELAYARAN_SUDAH_DITUTUP`), dan alasan kosong (`ISIAN_TIDAK_SAH` "Alasan perubahan wajib diisi."). Estimasi yang sudah lewat tetap diterima. Mencatat riwayat `ESTIMASI` dan mengantre operasi `buat` entitas `estimasi` sesuai `contracts/openapi.yaml` dalam satu transaksi.
- Uji: Lulus (Zamil). flutter analyze bersih; mobile 596 lulus; domain 29 lulus (commit 230187b). Zadine 1 mencocokkan kode: alasan wajib (database_lokal.dart:1119-1125), penolakan peran/kapal/status (database_lokal.dart:1095-1118), estimasi lewat tetap diterima (database_lokal.dart:1087-1158), riwayat dan antrean sinkron sesuai openapi.yaml (database_lokal.dart:1132-1157) — semua Sesuai, tanpa bloker.

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: feat
- ID: SRS-F04, D08, NEL-06
- Perubahan: Menambah layar Perbarui estimasi pulang untuk Nelayan (`HalamanPerbaruiEstimasi`) dengan aksi simpan lewat callback `onSimpan`. Menampilkan estimasi saat ini dan lama terlambat bila terlewat, kalender mulai dari rencana berangkat tanpa batas atas durasi (D08) termasuk menerima estimasi yang sudah lewat, validasi alasan perubahan wajib diisi, serta riwayat memakai `RiwayatEstimasi` apa adanya.
- Uji: Lulus (Zamil). flutter analyze bersih; mobile 596 lulus; domain 29 lulus (commit 230187b). Zadine 1 mencocokkan: form mencegat alasan kosong sebelum `onSimpan` (halaman_perbarui_estimasi.dart:76,81-83,89); `palingAkhir: DateTime(2100,12,31)` dan `palingAwal: rencanaBerangkat` sehingga estimasi lewat tetap bisa dipilih — Sesuai. Catatan kecil: pemilih tanggal UI tidak mengizinkan tanggal sebelum `rencanaBerangkat`, padahal DB menerimanya (bukan bloker, D08 hanya mensyaratkan tanpa batas atas).

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F04, D08, NEL-06
- Perubahan: Layar Perbarui estimasi pulang disambungkan ke rute `/nelayan/pelayaran/:id/estimasi`, tombol "Perbarui estimasi" di detail pelayaran (Berlayar), `DatabaseLokal.ubahEstimasiPelayaran`, dan tawaran "Perbarui estimasi pulang?" setelah persinggahan tersimpan.
- Uji: Lulus (Zamil). flutter analyze bersih; mobile 596 lulus; domain 29 lulus (commit 230187b). Zadine 1 mencocokkan: tombol "Perbarui estimasi" tampil saat Berlayar (halaman_detail_pelayaran.dart:149-150); dialog tawaran tampil setelah simpan persinggahan sukses (persinggahan.dart:166-181); merge dari feat/NEL-13-persinggahan tidak menghilangkan tombol ubah data ditolak (rute.dart:220-226,288-292; persinggahan.dart:97-98,107,191-212) — semua Sesuai. Catatan kecil: pada mode ubah persinggahan (idDiubah dari NEL-16), tawaran estimasi batal karena `pop()` meng-unmount widget sebelum callback-nya jalan (!context.mounted); bukan bloker, hanya berlaku di jalur ubah, bukan catat baru.
