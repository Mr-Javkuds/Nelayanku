- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: SRS-F01, SEC-7
- Perubahan: Baca sesi lokal tidak lagi mereset penyimpanan saat gagal baca sementara (resetOnError dimatikan agar sesi Nelayan offline aman), dan aplikasi tetap terbuka di halaman masuk bila penghapusan sesi Pengelola kedaluwarsa gagal
- Uji: Lulus tes dan analisis (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F01, SEC-7, SYS-AUTH-5, SYS-AUTH-6
- Perubahan: Pemasangan `flutter_secure_storage`, provider sesi untuk masuk, pemulihan sesi sebelum aplikasi tampil, dan keluar
- Uji: Lulus tes, analisis, dan build APK debug (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: test
- ID: SRS-F01, SEC-7
- Perubahan: Tes penyimpanan sesi login: simpan, baca, hapus, dan penanganan data sesi yang rusak
- Uji: Lulus tes, analisis, dan build APK debug (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: F01
- Perubahan: Penyimpanan sesi pengguna di penyimpanan terenkripsi perangkat; sesi yang rusak atau tidak lengkap dihapus dan dianggap belum masuk (SEC-7)
- Uji: Lulus tes, analisis, dan build APK debug (Zamil)
