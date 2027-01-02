- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F01, NEL-18, PGL-11
- Perubahan: Tambah layar Akun saya (`HalamanAkunSaya`) untuk Nelayan dan Pengelola dari sesi tersimpan (tampil offline), ubah nama lengkap khusus Pengelola, dan ganti kata sandi yang butuh sinyal lalu keluar; `HalamanAkunPengelola` diganti memakai `HalamanAkunSaya`; tambah tes widget serta tes `ubahAkunSaya` dan `gantiSandi` di `KlienLoginDummy`. Rute Nelayan belum dipasang.
- Uji: Belum

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F01, NEL-18, PGL-11
- Perubahan: Gabung `origin/develop` (`cd7a00f`), pasang rute `/nelayan/akun` dan tautan `Akun saya` di menu Beranda Nelayan, ganti `HalamanAkunPengelola` langsung ke `HalamanAkunSaya` di `/pengelola/akun` dan hapus kelas pembungkusnya, serta tambah tes rute dan pembatasan peran `rute_akun_saya_test.dart`.
- Uji: Belum
