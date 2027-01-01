- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F12, PGL-02, D05
- Perubahan: Pasang rute Beranda Pengelola dan layar ringkas Akun saya, sambungkan status koneksi ke cek server, dan batasi tampilan data pada AsyncData agar data akun sebelumnya tidak tampil saat memuat atau galat. Data beranda masih memakai layanan tiruan, data offline belum dibuat, dan rute detail pelayaran serta estimasi belum disambungkan
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: SRS-F12, PGL-02
- Perubahan: Pemeriksaan koneksi server kini memakai `http.Client` eksplisit dengan batas waktu 4 detik, menutup client di `finally` maupun `ref.onDispose`, dan mengubah `adaKoneksiProvider` menjadi `autoDispose` beserta tes pelepasan resource, autoDispose, serta keadaan loading dan offline
- Uji: Belum
