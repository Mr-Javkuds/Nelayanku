- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F12, PGL-02, D05
- Perubahan: Pasang rute Beranda Pengelola dan layar ringkas Akun saya, sambungkan status koneksi ke cek server, dan batasi tampilan data pada AsyncData agar data akun sebelumnya tidak tampil saat memuat atau galat. Data beranda masih memakai layanan tiruan, data offline belum dibuat, dan rute detail pelayaran serta estimasi belum disambungkan
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: SRS-F12, PGL-02
- Perubahan: Pemeriksaan koneksi server kini memakai `http.Client` eksplisit dengan batas waktu 4 detik, menutup client di `finally` maupun `ref.onDispose`, dan mengubah `adaKoneksiProvider` menjadi `autoDispose` beserta tes pelepasan resource, autoDispose, serta keadaan loading dan offline
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: SRS-F01, SRS-F12, PGL-02, SEC-2, SEC-3
- Perubahan: Ikat provider kapal, pantauan, pilihan kapal, dan beranda Pengelola ke sesi aktif (`idPengguna` dan peran `pengelola`), kosongkan pilihan kapal saat keluar atau ganti akun, jaga tampilan profil Pengelola agar tidak menampilkan data non-Pengelola, hapus override sesi buatan di tes, dan lengkapi tes negatif rute, logout, pergantian akun, serta penolakan HTTP cleartext di luar flavor dev/demo
- Uji: Lulus (Zamil)
