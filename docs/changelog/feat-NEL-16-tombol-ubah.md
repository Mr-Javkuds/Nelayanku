- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: NEL-16, SRS-F16, API-7
- Perubahan: Baris di daftar "Perlu diperbaiki" bisa ditekan untuk membuka layar datanya. Setelah disimpan, barisnya hilang dan datanya dikirim ulang. Tangkapan, penjualan, dan jenis ikan membuka layar Tangkapan & Penjualan; item checklist membuka checklist pelayarannya. Batasan: biaya dan pembelian terkunci bila pelayarannya sudah ditutup, checklist hanya bisa diubah saat Persiapan, dan tangkapan serta penjualan hanya saat Berlayar, jadi data ditolak dari pelayaran yang sudah selesai belum bisa diperbaiki dari HP. Nama jenis ikan yang ditolak juga belum bisa diubah karena layar ubahnya belum ada
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: NEL-16, SRS-F16, API-7, SYS-DATA-5
- Perubahan: Penghapusan yang ditolak server punya tombol "Batalkan hapus": datanya muncul lagi di HP, dan stok perbekalan dari pembelian yang batal dihapus ikut kembali, kecuali stoknya sudah disesuaikan setelah penghapusan. Pelayaran yang ditolak punya tombol "Kirim ulang" yang mengirim isi dan waktu yang sama dengan `id_operasi` baru
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F16, API-7
- Perubahan: Tombol "Sinkron sekarang" tetap mengirim ulang data yang tertahan karena induknya ditolak, walau daftar "Perlu diperbaiki" belum kosong. Pengiriman otomatis tidak mengulangnya, dan yang ditolak lagi kembali tertahan
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: NEL-16, SRS-F16, API-7
- Perubahan: Data yang ditolak berkali-kali lalu diperbaiki tidak lagi mengirim isi lama yang salah dari perubahan sebelumnya. Data yang tertahan karena induknya ditolak juga memakai isi terbaru bila diubah
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: NEL-16, SRS-F16, D03, SYS-DATA-2, API-7
- Perubahan: "Batalkan hapus" ditolak dengan pesan bila stok ikan menjadi minus, atau bila item dari pembeliannya masih terhapus. Penghapusan yang ditolak server karena datanya tidak ada di sana (`TIDAK_DITEMUKAN`) dianggap selesai dan tidak masuk daftar "Perlu diperbaiki"
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: refactor
- ID: NEL-16, SRS-F16
- Perubahan: Perbaikan catatan yang ditolak memakai satu pembaruan untuk semua operasinya, dan pemilihan layar ubah diringkas. Perilakunya tetap
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: NEL-16, SRS-F16, D03, SYS-DATA-5
- Perubahan: Data baru yang ditolak server dari pelayaran yang sudah ditutup punya tombol "Buang data ini". Setelah dikonfirmasi, data, turunannya, dan operasinya dihapus dari HP; ditolak dengan pesan bila stok menjadi minus. Perubahan ("ubah") yang ditolak dari pelayaran yang sudah ditutup belum bisa dibuang, karena HP tidak menyimpan isi lamanya. Tersedia juga fungsi `hitungDitolakPelayaran` untuk peringatan saat menutup pelayaran
- Uji: Belum
