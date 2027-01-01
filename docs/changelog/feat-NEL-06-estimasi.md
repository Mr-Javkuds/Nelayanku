- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F04, D08, N06, NEL-06
- Perubahan: Perbaiki `ubahEstimasiPelayaran` di `database_lokal.dart`: menerima `sesi`, menolak peran selain Nelayan (`AKSES_DITOLAK`), kapal lain/tidak ada (`TIDAK_DITEMUKAN`), pelayaran tidak Berlayar (`PELAYARAN_TIDAK_BERLAYAR` / `PELAYARAN_SUDAH_DITUTUP`), dan alasan kosong (`ISIAN_TIDAK_SAH` "Alasan perubahan wajib diisi."). Estimasi yang sudah lewat tetap diterima. Mencatat riwayat `ESTIMASI` dan mengantre operasi `buat` entitas `estimasi` sesuai `contracts/openapi.yaml` dalam satu transaksi.
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: feat
- ID: SRS-F04, D08, NEL-06
- Perubahan: Menambah layar Perbarui estimasi pulang untuk Nelayan (`HalamanPerbaruiEstimasi`) dengan aksi simpan lewat callback `onSimpan`. Menampilkan estimasi saat ini dan lama terlambat bila terlewat, kalender mulai dari rencana berangkat tanpa batas atas durasi (D08) termasuk menerima estimasi yang sudah lewat, validasi alasan perubahan wajib diisi, serta riwayat memakai `RiwayatEstimasi` apa adanya.
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F04, D08, NEL-06
- Perubahan: Layar Perbarui estimasi pulang disambungkan ke rute `/nelayan/pelayaran/:id/estimasi`, tombol "Perbarui estimasi" di detail pelayaran (Berlayar), `DatabaseLokal.ubahEstimasiPelayaran`, dan tawaran "Perbarui estimasi pulang?" setelah persinggahan tersimpan.
- Uji: Belum
