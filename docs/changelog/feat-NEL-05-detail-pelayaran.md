- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F03, D01, D04
- Perubahan: Layar detail pelayaran untuk Nelayan (NEL-05): ringkasan, tombol sesuai status, mulai berlayar dengan pemeriksaan checklist, dan tab checklist hanya baca. Tab lain masih "Belum tersedia". Belum terpasang di rute
- Uji: Lulus (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F03, D01
- Perubahan: Dialog batalkan pelayaran (NEL-07) dengan alasan wajib, dibuka dari tombol Batalkan di layar detail. Tutup pelayaran belum dibuat
- Uji: Lulus (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F03, D04, NEL-05, NEL-07, NEL-08
- Perubahan: Tab Checklist di detail pelayaran punya tombol "Buka checklist". Dialog mulai berlayar dan batalkan tidak bisa ditutup selama menyimpan. Layar detail memakai penyedia data yang sama dengan layar checklist
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F03, NEL-04, NEL-05, NEL-08, NEL-CAT
- Perubahan: Nelayan bisa membuka daftar, formulir buka pelayaran, detail, dan checklist dari tab Pelayaran. Baris Checklist di menu Catatan membuka checklist pelayaran aktif dan menampilkan jumlah item belum siap. Lencana sinkron tampil di daftar dan detail pelayaran. Akun tanpa kapal mendapat pesan, dan tanggal mulai berlayar dibatasi sampai hari ini. Perbarui estimasi dan tutup pelayaran belum tersedia
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F03, SYS-AUTH-1, SYS-AUTH-6, NEL-04
- Perubahan: Formulir buka pelayaran menampilkan pesan yang sama dengan daftar bila akun belum punya kapal. Ditambah tes untuk pengguna yang belum masuk, keluar saat detail terbuka, dan Nelayan tanpa kapal
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: chore
- ID: SRS-F03, SRS-F06, D04
- Perubahan: Detail pelayaran digabung dengan aturan baru: mulai berlayar ditolak bila checklist masih kosong. Tes layar detail kini mengisi satu item Siap sebelum berlayar
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: chore
- ID: SRS-F03, SRS-F06, NEL-04, NEL-05, NEL-08
- Perubahan: Cabang detail pelayaran digabung dengan origin/develop terbaru (termasuk aturan minimal satu item checklist di domain dan data laba/rugi) dengan rute daftar, detail, dan checklist tetap tersambung
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: SRS-F06, D04, NEL-08
- Perubahan: Item checklist yang diganti ke Dikecualikan tanpa alasan langsung disimpan sebagai Belum siap sampai alasannya diisi, sehingga kapal tidak bisa mulai berlayar sebelum pengecualian beralasan
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: SRS-F06, API-3, NEL-05, NEL-08
- Perubahan: Penolakan mulai berlayar saat checklist kosong memakai kode CHECKLIST_BELUM_SIAP agar sama dengan server; dialog mulai berlayar ditutup dan layar detail menampilkan pesan checklist kosong beserta tawaran buka checklist
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: chore
- ID: SRS-F03, SRS-F12, NEL-04, NEL-05, NEL-08
- Perubahan: Bentrok dengan origin/develop (PR 56, rute beranda Pengelola) dibereskan: blok impor di menu_catatan_test.dart disatukan dengan tangan, rute.dart tergabung otomatis tanpa bentrok. Rute /pengelola/beranda, /pengelola/akun, dan rute pelayaran (daftar, buka, detail, checklist) tetap jalan
- Uji: Lulus (Zamil). `flutter analyze` bersih; `flutter test` lulus semua (mobile 381 tes, domain 20 tes); `flutter test test/app/rute_beranda_pengelola_test.dart test/app/rute_pelayaran_test.dart` lulus (rute beranda Pengelola dan rute pelayaran sama-sama jalan); `flutter build apk --debug` berhasil.
