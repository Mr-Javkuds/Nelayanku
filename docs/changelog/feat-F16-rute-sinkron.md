- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: NEL-16, NEL-11, SRS-F16
- Perubahan: Tab Sinkron di menu bawah membuka layar Status Sinkronisasi, dan lencana jumlah data menunggu di bilah atas membuka tab yang sama saat ditekan. Layar Tangkapan & Penjualan untuk Nelayan tanpa kapal menampilkan "Akun belum dapat digunakan. Hubungi Admin.". Cabang ini menggabungkan `feat/NEL-16-status-sinkronisasi` dan `feat/F08-tangkapan-penjualan`
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: test
- ID: NEL-16, SRS-F08, SRS-F16
- Perubahan: Menggabungkan `feat/NEL-16-status-sinkronisasi` terbaru (data ditolak diperbaiki saat catatan diubah). Tes memastikan tangkapan yang ditolak server lalu diubah langsung siap kirim dengan isi baru. Kode aplikasi tidak berubah
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: NEL-03, SRS-F02
- Perubahan: Ikon menu di bilah atas Beranda Nelayan membuka Profil Kapal. Cabang ini juga menggabungkan `feat/NEL-03-profil-kapal`. Belum ada: isi menu Pengingat, Akun, dan Tentang
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: NEL-03, NEL-16, SRS-F02, SRS-F16, SYS-AUTH-3
- Perubahan: Lencana di bilah atas menampilkan "Gagal sinkron" bila ada data yang ditolak server. Profil kapal yang tersimpan di HP tidak lagi tampil setelah server menolak permintaan atau tidak lagi memberikan kapal itu; pesannya mengikuti penyebabnya. Kalimat "Profil kapal dikelola oleh pengelola." memakai gaya keterangan
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: NEL-03, SRS-F02
- Perubahan: Profil kapal yang tersimpan di HP tetap tampil saat server terganggu (5xx), sama seperti saat server tidak terjangkau. Batasan: baris kapal lama tidak dihapus dari database, sehingga bisa tampil lagi saat HP kembali offline
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: test
- ID: NEL-16, SRS-F16
- Perubahan: Menggabungkan `feat/NEL-16-tombol-ubah`. Tes memastikan lencana "Gagal sinkron" hilang setelah hapus yang ditolak dibatalkan. Batasan: penyesuaian stok yang ditolak hanya bisa diperbaiki lewat daftar Perbekalan, bukan dari baris "Perlu diperbaiki". Setelah "Batalkan hapus", HP bisa menampilkan isi yang belum pernah diterima server sampai datanya disimpan lagi
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: NEL-03, SRS-F02, SYS-AUTH-3
- Perubahan: Saat sesi habis, Profil Kapal menampilkan tombol "Login lagi" yang memakai alur yang sama dengan layar Status Sinkronisasi, menggantikan "Coba lagi" yang selalu gagal. Profil tersimpan tetap disembunyikan, dan data di HP tidak dihapus
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: NEL-07, NEL-16, SRS-F03, SRS-F16
- Perubahan: Menutup pelayaran yang masih punya data ditolak menampilkan jumlahnya dan menjelaskan bahwa data itu tidak bisa diperbaiki lagi setelah ditutup; Nelayan bisa kembali atau tetap menutup. Cabang ini juga menggabungkan `feat/NEL-16-tombol-ubah` terbaru. Batasan: (a) perubahan ("ubah") yang ditolak dari pelayaran tertutup belum bisa diselesaikan dari HP, menunggu `GET /sync`; (b) "Batalkan hapus" penjualan bisa tertahan bila pelayarannya sudah ditutup dan penjualan penggantinya sudah diterima server; (c) bila stok perbekalan disesuaikan setelah pembelian dicatat, membuang pembelian tidak mengubah stok, dan bila pembelian itu diubah lagi sesudahnya, stok di HP bisa selisih dari server
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: refactor
- ID: NEL-16, SRS-F16
- Perubahan: Lencana di bilah atas dan layar Status Sinkronisasi memakai satu provider data sinkron, yang dipindahkan ke berkas provider database. Tampilannya tetap
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: NEL-07, NEL-16, SRS-F03, SRS-F16
- Perubahan: Kalimat peringatan tutup pelayaran diperjelas agar sesuai dengan data yang masih bisa diselesaikan, baris yang memiliki tombol "Buang data ini" tidak lagi bisa ditekan, dan pesan penolakan stok saat membuang pembelian mencantumkan satuannya. Ditambahkan tes pergantian akun saat dialog "Buang data ini" terbuka. Batasan: membatalkan pelayaran dari Persiapan tidak memperingatkan data yang ditolak
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: NEL-16, SRS-F16
- Perubahan: Dialog "Buang data ini" memeriksa apakah akun pengguna masih sama sebelum membuang data ditolak, sehingga pergantian akun atau keluar saat dialog terbuka membatalkan penghapusan. Tes diperbarui memakai berkas SQLite sementara terpisah per akun untuk memastikan data kedua akun tetap utuh serta memulihkan pengaturan peringatan Drift di akhir tes
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F10, SRS-F16, SYS-DATA-5
- Perubahan: Pesan penolakan stok perbekalan negatif pada alur perbekalan disamakan dengan pesan saat membuang pembelian ditolak dengan mencantumkan satuan item (`Stok [item] tinggal [x] [satuan]. Sesuaikan stok lebih dulu.`). Catatan: SYS-DATA-5 belum menentukan satuan pada kalimat pesan stok
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: chore
- ID: SRS-F03, SRS-F08, SRS-F10, SRS-F16, NEL-03, NEL-07, NEL-11, NEL-12, NEL-16
- Perubahan: Tahap 3 (`feat/F16-rute-sinkron`) digabung dengan PR 61 (`84c070d`, NEL-07) dan `origin/develop` (`6436307`). Tiga bentrok diselesaikan (`feat-F16-klien-sinkron.md`, `klien_login_dummy.dart`, `rute.dart`) dengan mempertahankan seluruh perubahan tahap 3, PR 61, dan PR 56
- Uji: Belum
