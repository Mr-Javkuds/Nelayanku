- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F05, D02, SYS-DATA-2, SYS-DATA-3, NEL-13
- Perubahan: Tambah `catatPersinggahan`, `ubahPersinggahan`, dan perbaiki `hapusPersinggahan` di `database_lokal.dart` beserta antrean sinkron (validasi peran Nelayan, kepemilikan kapal, status Berlayar, lokasi maks. 100 karakter, urutan dan konfirmasi D02 tanggal, serta penolakan hapus `MASIH_DIPAKAI`). Tambah penjagaan di `buangDataDitolak` agar menolak membuang persinggahan yang masih dipakai penjualan aktif yang tidak ikut dibuang. Cabang digabung dengan `origin/develop` terbaru, termasuk penyesuaian kompilasi `totalItem: 1` di `halaman_tutup_pelayaran.dart` dan `isiSinkronProvider` di 3 berkas tes (`aplikasi_test.dart`, `rute_beranda_pengelola_test.dart`, `lencana_layar_nelayan_test.dart`).
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: feat
- ID: SRS-F05, D02, SYS-DATA-2, NEL-13
- Perubahan: Menambah layar daftar dan form catat/ubah/hapus persinggahan (`HalamanPersinggahan` dan `HalamanFormPersinggahan`) dengan data dan aksi dari luar (parameter/callback). Validasi lokasi wajib maks. 100 karakter, tanggal tiba wajib, tanggal berangkat tidak boleh sebelum tiba, dialog konfirmasi bila tanggal di luar rentang pelayaran, dan tampilkan pesan penolakan hapus bila masih dipakai penjualan.
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F05, D02, SYS-DATA-2, NEL-13
- Perubahan: Layar persinggahan digabung dan disambungkan ke `DatabaseLokal` (`catatPersinggahan`, `ubahPersinggahan`, `hapusPersinggahan` beserta `konfirmasiTanggal`), rute `/nelayan/pelayaran/:id/persinggahan`, menu Catatan, tab Persinggahan di detail pelayaran, pilihan persinggahan di form penjualan, dan tombol ubah data ditolak dari layar Sinkron.
- Uji: Belum
