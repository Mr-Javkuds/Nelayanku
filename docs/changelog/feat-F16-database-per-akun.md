- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F16, SRS-F01
- Perubahan: Pemisahan berkas database lokal per akun (`nelayanku_<id_pengguna>`), validasi ID pengguna, serta `databaseLokalProvider` yang mengikuti akun aktif lewat `select` dan menutup koneksi lama saat ganti akun atau keluar
- Uji: Lulus tes dan analisis; build APK debug lulus lewat cabang feat/F01-layar-masuk (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: test
- ID: SRS-F16, SRS-F01
- Perubahan: Tes database lokal per akun: data tiap akun terpisah, tetap ada setelah keluar, serta penolakan saat belum login dan ID tidak sah
- Uji: Lulus tes dan analisis; build APK debug lulus lewat cabang feat/F01-layar-masuk (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin
- Jenis: test
- ID: SYS-DATA-2
- Perubahan: Tes jenis ikan yang hanya dipakai tangkapan, tanpa penjualan, tidak bisa dihapus
- Uji: Lulus tes dan analisis; build APK debug lulus lewat cabang feat/F01-layar-masuk (Zamil)
