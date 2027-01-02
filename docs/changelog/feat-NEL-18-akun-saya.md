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
- Uji: Ada temuan (Zamil, Zadine 1) — format, analyze, tes (domain 30, api_client 52, mobile 710), dan build APK debug lulus; temuan T1-T3 (Sedang), T4 (Rendah-Sedang), T5 (Rendah) perlu ditindaklanjuti sebelum push/PR.

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F01, NEL-18, PGL-11
- Perubahan: Perbaiki temuan T1-T3 di `HalamanAkunSaya`: tambah `perbaruiNama` di `SesiNotifier` untuk memperbarui `sesiProvider` dan `PenyimpananSesi` setelah ubah nama; tambah validasi lokal sebelum kirim (`nama lengkap`, `sandi lama`, `sandi baru` kosong/kurang dari 8 karakter, konfirmasi sama); panggil `keluar()` di luar `try gantiSandi()` tanpa syarat `mounted` agar galat hapus sesi tidak tampil sebagai gagal ganti sandi. Tambah 3 tes widget untuk T1-T3.
- Uji: Ada temuan (Zamil, Zadine 1) — format, analyze, tes (domain 30, api_client 52, mobile 713), dan build APK debug lulus; T2 selesai di UI (belum di KlienLoginDummy), T1 dan T3 masih menyisakan celah lintas akun/gagal simpan saat !mounted.

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F01, NEL-18, PGL-11
- Perubahan: Tambah pemeriksaan opsional `idPengguna` dan `token` di `SesiNotifier.perbaruiNama` sebelum `_penyimpanan.simpan(baru)` agar penulisan dibatalkan bila sesi sudah kosong atau berganti, sambil tetap mempertahankan cek ulang sesudah `await`. Tambah 1 tes di `sesi_provider_test.dart`.
- Uji: Lulus (Zamil, Zadine 1) — celah (c) selesai tanpa regresi baru; format, analyze, tes (domain 30, api_client 52, mobile 714), dan build APK debug lulus.

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: chore
- ID: SRS-F01, NEL-18, PGL-11
- Perubahan: Gabung `origin/develop` (`a82f8e7`, PR #75) ke `feat/NEL-18-akun-saya` dan selesaikan bentrok di `frontend/mobile/lib/app/rute.dart` dan `frontend/mobile/lib/fitur/nelayan/halaman_nelayan.dart` agar menu dan rute `Akun saya` maupun `Tentang` sama-sama terpasang.
- Uji: Lulus (Zamil, Zadine 1) — penyelesaian bentrok PR #75 bersih tanpa temuan baru; format, analyze, tes (domain 30, api_client 52, mobile 724), dan build APK debug lulus.

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F01, NEL-18, PGL-11
- Perubahan: Tindak lanjut poin 2-4 review Alin dan penyesuaian teks `Hubungi Admin`: tambah aksi `Coba lagi` di banner offline untuk `ref.invalidate(statusKoneksiProvider)`; tambah parameter opsional `idPengguna` dan `token` di `SesiNotifier.keluar` lalu teruskan `idAwal`/`tokenAwal` di `perbaruiNama` dan `keluar` pada `HalamanAkunSaya` agar lintas akun saat `!mounted` dibatalkan; tambah teks `Lupa kata sandi? Hubungi Admin.`; sesuaikan tanda tangan override `keluar` di 2 tes lain (`halaman_status_sinkronisasi_test.dart`, `halaman_tentang_test.dart`); tambah tes konfirmasi berbeda, batas 7/8 karakter, `Coba lagi`, dan lintas akun `!mounted`.
- Uji: Lulus (Zamil, Zadine 1) — poin 2-4 dan teks lupa sandi sesuai (3 catatan minor non-blocking dicatat di laporan); format, analyze, tes (domain 30, api_client 52, mobile 728), dan build APK debug lulus.
