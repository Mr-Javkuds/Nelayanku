- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: NEL-16, NEL-11, SRS-F16
- Perubahan: Tab Sinkron di menu bawah membuka layar Status Sinkronisasi, dan lencana jumlah data menunggu di bilah atas membuka tab yang sama saat ditekan. Layar Tangkapan & Penjualan untuk Nelayan tanpa kapal menampilkan "Akun belum dapat digunakan. Hubungi Admin.". Cabang ini menggabungkan `feat/NEL-16-status-sinkronisasi` dan `feat/F08-tangkapan-penjualan`
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: test
- ID: NEL-16, SRS-F08, SRS-F16
- Perubahan: Menggabungkan `feat/NEL-16-status-sinkronisasi` terbaru (data ditolak diperbaiki saat catatan diubah). Tes memastikan tangkapan yang ditolak server lalu diubah langsung siap kirim dengan isi baru. Kode aplikasi tidak berubah
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: NEL-03, SRS-F02
- Perubahan: Ikon menu di bilah atas Beranda Nelayan membuka Profil Kapal. Cabang ini juga menggabungkan `feat/NEL-03-profil-kapal`. Belum ada: isi menu Pengingat, Akun, dan Tentang
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: NEL-03, NEL-16, SRS-F02, SRS-F16, SYS-AUTH-3
- Perubahan: Lencana di bilah atas menampilkan "Gagal sinkron" bila ada data yang ditolak server. Profil kapal yang tersimpan di HP tidak lagi tampil setelah server menolak permintaan atau tidak lagi memberikan kapal itu; pesannya mengikuti penyebabnya. Kalimat "Profil kapal dikelola oleh pengelola." memakai gaya keterangan
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: NEL-03, SRS-F02
- Perubahan: Profil kapal yang tersimpan di HP tetap tampil saat server terganggu (5xx), sama seperti saat server tidak terjangkau. Batasan: baris kapal lama tidak dihapus dari database, sehingga bisa tampil lagi saat HP kembali offline
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: test
- ID: NEL-16, SRS-F16
- Perubahan: Menggabungkan `feat/NEL-16-tombol-ubah`. Tes memastikan lencana "Gagal sinkron" hilang setelah hapus yang ditolak dibatalkan. Batasan: penyesuaian stok yang ditolak hanya bisa diperbaiki lewat daftar Perbekalan, bukan dari baris "Perlu diperbaiki". Setelah "Batalkan hapus", HP bisa menampilkan isi yang belum pernah diterima server sampai datanya disimpan lagi
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: NEL-03, SRS-F02, SYS-AUTH-3
- Perubahan: Saat sesi habis, Profil Kapal menampilkan tombol "Login lagi" yang memakai alur yang sama dengan layar Status Sinkronisasi, menggantikan "Coba lagi" yang selalu gagal. Profil tersimpan tetap disembunyikan, dan data di HP tidak dihapus
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: NEL-07, NEL-16, SRS-F03, SRS-F16
- Perubahan: Menutup pelayaran yang masih punya data ditolak menampilkan jumlahnya dan menjelaskan bahwa data itu tidak bisa diperbaiki lagi setelah ditutup; Nelayan bisa kembali atau tetap menutup. Cabang ini juga menggabungkan `feat/NEL-16-tombol-ubah` terbaru. Batasan: (a) perubahan ("ubah") yang ditolak dari pelayaran tertutup belum bisa diselesaikan dari HP, menunggu `GET /sync`; (b) "Batalkan hapus" penjualan bisa tertahan bila pelayarannya sudah ditutup dan penjualan penggantinya sudah diterima server; (c) bila stok perbekalan disesuaikan setelah pembelian dicatat, membuang pembelian tidak mengubah stok, dan bila pembelian itu diubah lagi sesudahnya, stok di HP bisa selisih dari server
- Uji: Sesuai (catatan kecil, Zadine 1): banner "Dibatalkan" di layar tutup pelayaran masih memakai pesan pelayaran berhenti, bukan pesan khusus pembatalan (halaman_tutup_pelayaran.dart:97-101). Hitung data ditolak (hitungDitolakPelayaran) juga belum menghitung turunan INDUK_DITOLAK dan tidak memperingatkan data offline "menunggu" (database_lokal.dart:556-564,641-648)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: refactor
- ID: NEL-16, SRS-F16
- Perubahan: Lencana di bilah atas dan layar Status Sinkronisasi memakai satu provider data sinkron, yang dipindahkan ke berkas provider database. Tampilannya tetap
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: NEL-07, NEL-16, SRS-F03, SRS-F16
- Perubahan: Kalimat peringatan tutup pelayaran diperjelas agar sesuai dengan data yang masih bisa diselesaikan, baris yang memiliki tombol "Buang data ini" tidak lagi bisa ditekan, dan pesan penolakan stok saat membuang pembelian mencantumkan satuannya. Ditambahkan tes pergantian akun saat dialog "Buang data ini" terbuka. Batasan: membatalkan pelayaran dari Persiapan tidak memperingatkan data yang ditolak
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: NEL-16, SRS-F16
- Perubahan: Dialog "Buang data ini" memeriksa apakah akun pengguna masih sama sebelum membuang data ditolak, sehingga pergantian akun atau keluar saat dialog terbuka membatalkan penghapusan. Tes diperbarui memakai berkas SQLite sementara terpisah per akun untuk memastikan data kedua akun tetap utuh serta memulihkan pengaturan peringatan Drift di akhir tes
- Uji: Belum (Zadine 1, Tinggi, SYS-AUTH-3): pemeriksaan di `_buang` hanya mencocokkan idPenggunaAwal==idPengguna; `ambilAntreanDitolak`, `batalkanHapus`, dan `buangDataDitolak` di database_lokal.dart:471,583,589-597,641 belum menyaring berdasar idKapal/Sesi, jadi data kapal lain bisa ikut terbaca/terhapus. `buangDataDitolak` juga mencocokkan idLokal lewat `t.data.contains(...)` (database_lokal.dart:589-597) yang rawan false-positive. Perbaikan sudah ada di cabang `fix/antrean-ditolak-kapal` (NEL-13), belum digabung ke cabang ini

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F10, SRS-F16, SYS-DATA-5
- Perubahan: Pesan penolakan stok perbekalan negatif pada alur perbekalan disamakan dengan pesan saat membuang pembelian ditolak dengan mencantumkan satuan item (`Stok [item] tinggal [x] [satuan]. Sesuaikan stok lebih dulu.`). Catatan: SYS-DATA-5 belum menentukan satuan pada kalimat pesan stok
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: chore
- ID: SRS-F03, SRS-F08, SRS-F10, SRS-F16, NEL-03, NEL-07, NEL-11, NEL-12, NEL-16
- Perubahan: Tahap 3 (`feat/F16-rute-sinkron`) digabung dengan PR 61 (`84c070d`, NEL-07) dan `origin/develop` (`6436307`). Tiga bentrok diselesaikan (`feat-F16-klien-sinkron.md`, `klien_login_dummy.dart`, `rute.dart`) dengan mempertahankan seluruh perubahan tahap 3, PR 61, dan PR 56
- Uji: Lulus (Zamil) — dart format, flutter analyze, flutter test (mobile/domain/api_client), dan build APK dev semua lulus pada hash akhir; lihat temuan Zadine 1 pada entri NEL-16 lain di berkas ini untuk celah SRS yang masih Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: SYS-AUTH-3, NEL-16, SRS-F16
- Perubahan: Membawa perbaikan `925f901` (`fix/antrean-ditolak-kapal`) agar `ambilAntreanDitolak`, `batalkanHapus`, dan `buangDataDitolak` menyaring data menurut kapal sesi, serta mengganti pencocokan `contains` di `buangDataDitolak` menjadi kecocokan nilai JSON persis pada kunci `id_lokal*`. Penjaga pergantian akun di dialog "Buang data ini" tetap dipertahankan, dan ditambah tes dua kapal serta tes anti salah cocok substring `idLokal`. PR 63 (NEL-13) tidak ikut berubah
- Uji: Lulus (Zamil) — dart format, flutter analyze, flutter test (561 lulus) pada commit 8ee2a8e. Zadine 1 meninjau selisih 587023e..8ee2a8e: ketiga fungsi sudah menyaring per kapal/sesi dan pencocokan idLokal sudah nilai persis (Sesuai). Catatan kecil Zadine 1: `ambilAntreanDitolak` masih punya `{Sesi? sesi}` opsional (pemanggil tanpa sesi tetap dapat semua baris); `kirimUlangPelayaran` belum menerima sesi; `jsonDecode` di buangDataDitolak belum dibungkus try/catch; guard persinggahan-dipakai-penjualan belum ada sampai NEL-13 digabung

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: NEL-16, SRS-F16
- Perubahan: Pindah tab menu bawah Nelayan dan Pengelola memakai `NoTransitionPage` tanpa animasi geser agar bilah navigasi tetap diam, beserta tes perpindahan tab
- Uji: Sesuai (catatan kecil, Zadine 1): tab aktif berpindah benar dan tombol kembali wajar di semua tab (rute.dart:81-94,99-107,117-126,131-145,157-166,169-176,204-212,254-261; aplikasi_test.dart:209-237); catatan: tes NoTransitionPage baru hanya mencakup tab Nelayan, belum Pengelola, dan tombol kembali perangkat langsung keluar aplikasi dari tab mana pun (perilaku lama, bukan dari perubahan ini). Belum (Zadine 1): perubahan ini hanya mengganti builder GoRoute ke NoTransitionPage, bukan StatefulShellRoute.indexedStack, jadi data di database/provider aman tapi state UI lokal yang belum tersimpan hilang saat pindah tab lalu kembali - input form di FormTangkapan/FormPenjualan, tab aktif di HalamanHasil, dan posisi scroll (rute.dart:78-176,204-212). dart format, flutter analyze, flutter test (mobile 562, domain 29, api_client 47 lulus), dan build APK debug dev semua lulus (Zamil) pada commit 867140c

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: F16, NEL-04, NEL-08, PGL-02
- Perubahan: Menggabungkan `origin/develop` (`4687dce`, PR 59 dan PR 62) ke `feat/F16-rute-sinkron` (`1ba6549`) tanpa bentrok, dan menyelaraskan `lencana_pelayaran_test.dart` memakai override `isiSinkronProvider` (`6029a76`)
- Uji: Lulus (Zamil) — dart format bersih, flutter analyze bersih, flutter test lulus (mobile 568, domain 29, api_client 47), build APK debug dev lulus pada commit 6029a76. Zadine 1 (inspeksi kode): Sesuai — lencana antrean tampil di `halaman_buka_pelayaran.dart` dan `halaman_checklist.dart` sesuai jumlah antrean (catatan non-blocking: `halaman_tutup_pelayaran.dart:80` belum memasang `LencanaAntrean` dan kasus negatif multi-entitas/Gagal sinkron/tap belum ada di `lencana_pelayaran_test.dart`)
