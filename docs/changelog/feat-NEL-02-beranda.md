- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F12, D05, N07, NEL-02
- Perubahan: Tambah `bacaBerandaNelayan` di `lib/data/beranda_nelayan_lokal.dart` beserta `KeadaanBeranda` dan `DataBerandaNelayan` untuk membaca data Beranda Nelayan khusus kapal pada sesi (keadaan kosong/persiapan/berlayar/estimasiTerlewat, selisih hari, checklist belum siap, stok ikan, perbekalan stok rendah, perawatan terdekat, dan laba/rugi sementara termasuk pembelian perbekalan) dengan memakai ulang fungsi yang sudah ada. Menolak peran selain Nelayan dan akun tanpa kapal.
- Uji: Lulus (Zamil) - flutter analyze bersih, dart format 0 berkas berubah, mobile 606 test lulus, domain 29 test lulus (commit 7bd5cac). Catatan Zadine 1 di berkas ini: (4) `estimasiTerlewat` bisa memberi `selisihHari == 0` saat terlewat pada hari UTC yang sama, dan `hariKini`/`hariEst` dihitung UTC sedangkan tampilan memakai waktu lokal (celah sekitar jam 00.00-07.00 WIB); (6) `perbekalanStokRendah`/`perawatanTerdekat`/`biayaUmum` tidak difilter `idKapal` (isolasi antar kapal bergantung asumsi 1 DB lokal per kapal/akun). Detail lihat laporan QA NEL-02.

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: feat
- ID: SRS-F12, D05, N07, NEL-02
- Perubahan: Menambah widget `KartuBerandaNelayan` untuk menampilkan kartu stok ikan, perbekalan stok rendah, perawatan terdekat, dan laba sementara ringkas dari `DataBerandaNelayan`, lengkap dengan callback ketuk `onStok`, `onPerbekalan`, `onPerawatan`, dan `onKeuangan`.
- Uji: Lulus (Zamil) - flutter analyze bersih, dart format 0 berkas berubah, mobile 606 test lulus, domain 29 test lulus (commit 7bd5cac). Catatan Zadine 1: kartu keuangan sudah membuka NEL-15 saat ditekan (sesuai); kartu "Laba/Rugi sementara" tetap tampil dan dihitung saat status Persiapan (catatan kecil, bukan blocker). N07 (waktu buka Beranda <=3 detik) tidak bisa diuji - tidak ada emulator Android/iOS di lingkungan ini, hanya device Windows/Chrome/Edge.

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F12, D05, N07, NEL-02
- Perubahan: Tambah isi layar Beranda Nelayan (`IsiBerandaNelayan`) untuk keadaan kosong, Persiapan, Berlayar, dan estimasi terlewat beserta banner D05, pintasan cepat, pemuatan ulang setelah kembali dari halaman lain, sambungan kartu keuangan ke NEL-15, dan pemasangan di rute `/nelayan/beranda`. Menu Beranda tetap hanya Profil kapal.
- Uji: Lulus (Zamil) - flutter analyze bersih, dart format 0 berkas berubah, mobile 606 test lulus, domain 29 test lulus (commit 7bd5cac). Catatan Zadine 1: keadaan kosong/Persiapan/Berlayar sesuai; banner D05 tampil (`BannerBatasFungsi`) tapi teksnya lebih ringkas dari rumusan lengkap SRD_NelayanKU.md:496; baris "Berangkat" memakai fallback `estimasiPulang` saat `waktuBerangkat == null` (menyesatkan); pintasan "+ Tangkapan" dan "+ Penjualan" menuju rute yang sama (`/nelayan/tangkapan`) tanpa penanda tab. Menu Beranda hanya berisi "Profil kapal" sesuai arahan (memang ditunda, bukan bug). N07 tidak bisa diuji - tidak ada emulator Android/iOS tersedia.

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F12, D05, NEL-02
- Perubahan: Hitung `selisihHari` pada `bacaBerandaNelayan` dari tanggal lokal (`.toLocal()`) agar konsisten dengan tanggal yang tampil di layar, beserta tes lintas tengah malam UTC vs lokal
- Uji: Lulus (Zamil) - flutter analyze bersih, dart format 0 berkas berubah, mobile 609 test lulus, domain 29 test lulus (commit 3e8d604). Tes baru memakai nilai harapan yang dihitung dari timezone mesin saat dijalankan (tidak hardcode WIB), jadi tidak bergantung jam/zona waktu CI. Zadine 1: batas pergantian hari lokal sesuai (beranda_nelayan_lokal.dart:92-96) - selisihHari tidak lagi meleset 1 hari antara jam 00.00-07.00 WIB.

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: SRS-F12, D05, NEL-02
- Perubahan: Perbaiki banner estimasi terlewat pada hari yang sama menjadi "sudah terlewat hari ini" (bukan "terlewat 0 hari") dan sembunyikan baris "Berangkat" saat `waktuBerangkat` kosong alih-alih menampilkan `estimasiPulang`
- Uji: Lulus (Zamil) - flutter analyze bersih, dart format 0 berkas berubah, mobile 609 test lulus, domain 29 test lulus (commit 3e8d604). Zadine 1: banner "sudah terlewat hari ini" sesuai (isi_beranda_nelayan.dart:84-92, catatan kecil: kartu pelayaran masih menulis "(hari ini)" berdampingan, tidak keliru); baris Berangkat disembunyikan saat waktuBerangkat null sesuai (isi_beranda_nelayan.dart:125-135). Tidak ada celah tersisa pada kedua perbaikan ini.

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: chore
- ID: SRS-F12, D05, NEL-02
- Perubahan: Menggabungkan `origin/develop` (`19786c9`) ke `feat/NEL-02-beranda` dan menyelesaikan 14 berkas bentrok. Pada `frontend/mobile/lib/app/rute.dart`, `pageBuilder` dan `_idPelayaranDariData` dari `develop` digabung dengan isi Beranda Nelayan dan rute/aksi estimasi (`NEL-06`) dari cabang ini. Pada `frontend/mobile/lib/fitur/persinggahan/persinggahan.dart`, `onPerbaruiEstimasi` dipertahankan. Pada `database_lokal.dart`, `halaman_tutup_pelayaran.dart`, `halaman_status_sinkronisasi.dart`, `domain.dart`, 5 berkas tes bentrok, dan 3 berkas changelog cabang lain diambil versi `develop` (`ubahEstimasiPelayaran` dari `NEL-06` tetap dipertahankan karena tergabung otomatis).
- Uji: Lulus (Zamil) - dart format 0 berubah (mobile 196 berkas, domain 9 berkas), flutter analyze dan dart analyze bersih, tes mobile 687 lulus, tes domain 30 lulus, build APK debug lulus (app-dev-debug.apk) pada commit 195d00d. Pemeriksaan ulang Zadine 1 sesuai (keadaan Beranda, D05, isolasi sesi/kapal, kartu, rute.dart, dan integrasi NEL-06 utuh tanpa regresi). N07 belum terukur (tidak ada perangkat/emulator Android/iOS; hanya Windows, Chrome, Edge).

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: chore
- ID: SRS-F12, D05, NEL-02, NEL-06
- Perubahan: Menggabungkan `origin/feat/NEL-06-estimasi` (`4498d85`) ke `feat/NEL-02-beranda` agar memuat perbaikan riwayat estimasi lokal Nelayan (`dataEstimasiLokalProvider`, tanpa provider Pengelola). Bentrok di `frontend/mobile/lib/app/rute.dart` diselesaikan dengan mempertahankan impor `dataEstimasiLokalProvider` dari `NEL-06` dan pemasangan `IsiBerandaNelayan` dari `NEL-02`.
- Uji: Lulus (Zamil) - dart format 0 berubah (mobile 196 berkas, domain 9 berkas), flutter analyze dan dart analyze bersih, tes mobile 687 lulus, tes domain 30 lulus, build APK debug lulus (app-dev-debug.apk) pada commit 195d00d. Zadine 1: `_LayarEstimasi` hanya memakai `dataEstimasiLokalProvider` (tanpa provider Pengelola), `rute.dart` hasil gabungan utuh, dan tidak ada regresi. N07 belum terukur (tidak ada perangkat/emulator Android/iOS; hanya Windows, Chrome, Edge).

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: chore
- ID: SRS-F12, D05, NEL-02, NEL-06
- Perubahan: Menggabungkan `c527a87` (`origin/feat/NEL-06-estimasi`, memuat perbaikan estimasi dan PR 73) ke `feat/NEL-02-beranda` tanpa bentrok; tidak ada perubahan perilaku pada PR 72, PR 73, maupun beranda NEL-02.
- Uji: Lulus (Zamil) - dart format 0 berubah (mobile 196 berkas, domain 9 berkas), flutter analyze dan dart analyze bersih, tes domain 30 lulus, tes mobile 691 lulus, build APK debug lulus (app-dev-debug.apk) pada commit db1f841. N07 belum terukur (tidak ada perangkat Android).

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: chore
- ID: SRS-F12, D05, NEL-02, NEL-06
- Perubahan: Menandai hasil squash PR 72 (`b7fe9ec221461b22eefb52fc67899771f80d7b57`, induk `527a353`) sudah tergabung di `feat/NEL-02-beranda` dengan `-s ours` tanpa perubahan kode, sehingga `origin/develop` sudah menjadi leluhur dan selisih hanya 8 berkas NEL-02.
- Uji: Lulus (Zamil) - dart format 0 berubah (mobile 196 berkas, domain 9 berkas), flutter analyze dan dart analyze bersih, tes domain 30 lulus, tes mobile 691 lulus, build APK debug lulus (app-dev-debug.apk) pada commit db1f841. `git diff --stat origin/develop...HEAD` tepat 8 berkas NEL-02 (+1194/-3), tanpa berkas terlarang atau jejak AI. N07 belum terukur (tidak ada perangkat Android).

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F12, D05, NEL-02
- Perubahan: Tambah `pantauBerandaNelayan` berbasis `db.tableUpdates` pada 8 tabel yang dibaca Beranda (`pelayaran`, `checklist`, `jenisIkan`, `tangkapan`, `penjualan`, `perbekalan`, `biaya`, `perawatan`), lalu ubah `berandaNelayanProvider` menjadi `StreamProvider.autoDispose` agar data Beranda selalu terbaru dari perubahan lokal maupun sinkron tanpa polling dan tanpa bergantung `ref.invalidate` di `onBuka`. Tambah 2 tes widget di `isi_beranda_nelayan_test.dart` untuk kasus tangkapan baru dan kode pelayaran yang terisi saat Beranda terbuka.
- Uji: Lulus (Zamil) - dart format 0 berubah (mobile 196 berkas, domain 9 berkas), flutter analyze dan dart analyze bersih, tes domain 30 lulus, tes mobile 693 lulus, build APK debug lulus (app-dev-debug.apk) pada commit 3b3d885. Zadine 1: kedua kasus Alin (tangkapan baru dan kode pelayaran terisi) terverifikasi bergantung pada db.tableUpdates, isolasi sesi/kapal dan autoDispose sesuai, keadaan Beranda dan D05 tetap benar tanpa flicker, tanpa temuan Kritis/Tinggi (catatan Rendah: jenisIkan tidak dibaca langsung, celah sempit antara pembacaan awal dan subscribe, tanpa debounce, sisa await query saat db.close()). N07 belum terukur (tidak ada perangkat Android).
