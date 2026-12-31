- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F16, API-7
- Perubahan: Setelah data yang ditolak server diperbaiki, data turunannya (`INDUK_DITOLAK`) otomatis menunggu dikirim lagi dengan `id_operasi` baru dan urutan yang sama. Id riwayat status ikut diganti untuk induk dan turunannya, supaya sama dengan yang dicatat server. Daftar data yang harus diperbaiki pengguna tidak lagi memuat turunan. Layar NEL-16 belum dibuat
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: test
- ID: SRS-F16
- Perubahan: Dua tes lama disesuaikan. Tes pengirim antrean kini membaca turunan yang ditolak langsung dari tabel antrean. Tes "perbaikan operasi pertama" memakai kode `ISIAN_TIDAK_SAH` untuk operasi kedua, karena `INDUK_DITOLAK` kini dikirim ulang otomatis; hasil yang diharapkan tetap sama
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F16, SEC-3
- Perubahan: Sesi dari server asli tidak lagi dipulihkan pada aplikasi yang memakai klien contoh, dan sebaliknya. Sesi yang tidak cocok dihapus dan pengguna diminta masuk lagi; data dan antrean di HP tidak dihapus
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: test
- ID: SRS-F16
- Perubahan: Tes pengirim antrean diringkas. Tes turunan yang ditolak dan tes 105 operasi dihapus karena sudah dicakup tes database lokal. Tes 401 kini membuktikan data masih ada setelah login ulang lalu terkirim, dan ada tes baru untuk jawaban 403. Kode aplikasi tidak berubah. Belum ada di pengirim antrean: pemicu saat jaringan tersambung kembali (sementara ditutup oleh percobaan tiap 30 detik) dan pemakaian `data_server`, yang menunggu `GET /sync`
- Uji: Belum
