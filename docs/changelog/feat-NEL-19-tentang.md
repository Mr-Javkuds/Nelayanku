- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: NEL-19, PGL-12, D05
- Perubahan: Layar Tentang dan tombol Keluar untuk Nelayan dan Pengelola (tanpa rute); menampilkan empat butir batas fungsi D05 dan versi aplikasi, serta meminta konfirmasi bagi Nelayan bila masih ada antrean sinkron belum terkirim
- Uji: Belum

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: NEL-19, PGL-12, D05
- Perubahan: Pasang rute `/nelayan/tentang` dan `/pengelola/tentang` ke `HalamanTentang` dengan `peran`, `jumlahAntrean` dari `isiSinkronProvider`, dan `onKembali`, serta sambungkan tautan Tentang di menu Beranda Nelayan dan menu Beranda Pengelola
- Uji: Tes otomatis lulus (Zamil: format, analyze, domain 30, mobile 700, APK debug dev); 3 temuan Sedang dan 2 Rendah (lihat laporan QA)

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: NEL-19, PGL-12, D05
- Perubahan: Perlakukan antrean Nelayan yang masih loading/galat sebagai belum diketahui agar dialog peringatan keluar tetap tampil (rumus antrean dipusatkan di `HalamanTentang`), dan cegah ketuk ganda tombol Keluar dengan penanda `_sedangKeluar`
- Uji: Lulus (Zamil: format, analyze, domain 30, mobile 703, APK debug dev)
