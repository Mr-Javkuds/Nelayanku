- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F05, D02, SYS-DATA-2, SYS-DATA-3, NEL-13
- Perubahan: Tambah `catatPersinggahan`, `ubahPersinggahan`, dan perbaiki `hapusPersinggahan` di `database_lokal.dart` beserta antrean sinkron (validasi peran Nelayan, kepemilikan kapal, status Berlayar, lokasi maks. 100 karakter, urutan dan konfirmasi D02 tanggal, serta penolakan hapus `MASIH_DIPAKAI`). Tambah penjagaan di `buangDataDitolak` agar menolak membuang persinggahan yang masih dipakai penjualan aktif yang tidak ikut dibuang. Cabang digabung dengan `origin/develop` terbaru, termasuk penyesuaian kompilasi `totalItem: 1` di `halaman_tutup_pelayaran.dart` dan `isiSinkronProvider` di 3 berkas tes (`aplikasi_test.dart`, `rute_beranda_pengelola_test.dart`, `lencana_layar_nelayan_test.dart`).
- Uji: Lulus (Zamil) dengan catatan. `flutter analyze` bersih, `flutter test` lulus semua (mobile 583 tes, domain 29 tes), termasuk `persinggahan_test.dart` dan `batalkan_hapus_test.dart`. `catatPersinggahan`/`ubahPersinggahan`/`hapusPersinggahan` menolak peran selain Nelayan, kapal lain, pelayaran di luar status Berlayar, lokasi kosong/>100 karakter, dan hapus yang masih dipakai penjualan aktif (`MASIH_DIPAKAI`), sesuai SRS-F05/D02/SYS-DATA-2. Temuan Zadine 1 (tinggi, perlu tindak lanjut): `batalkanHapus` penjualan tidak memeriksa apakah persinggahan acuannya sudah dihapus sehingga bisa menghidupkan referensi ke persinggahan terhapus (`database_lokal.dart:508-561`); `buangDataDitolak` mencocokkan id lewat `String.contains` pada data mentah, berisiko salah cocok dan ikut menghapus permanen penjualan yang belum ditolak server (`database_lokal.dart:655-689`).

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: feat
- ID: SRS-F05, D02, SYS-DATA-2, NEL-13
- Perubahan: Menambah layar daftar dan form catat/ubah/hapus persinggahan (`HalamanPersinggahan` dan `HalamanFormPersinggahan`) dengan data dan aksi dari luar (parameter/callback). Validasi lokasi wajib maks. 100 karakter, tanggal tiba wajib, tanggal berangkat tidak boleh sebelum tiba, dialog konfirmasi bila tanggal di luar rentang pelayaran, dan tampilkan pesan penolakan hapus bila masih dipakai penjualan.
- Uji: Lulus (Zamil) dengan catatan. Tercakup dalam `flutter test` mobile 583 tes (`halaman_persinggahan_test.dart` lulus). Validasi lokasi wajib/maks. 100 karakter, tanggal tiba wajib, tanggal berangkat tidak sebelum tiba, dan dialog konfirmasi tanggal di luar rentang sesuai D02. Catatan Zadine 1 (rendah): teks galat lokasi di layar ini ("Lokasi pelabuhan wajib diisi.") beda kata dengan pesan `database_lokal.dart` ("Lokasi wajib diisi (maks. 100 karakter)."); belum ada keterangan/banner saat daftar ditampilkan hanya-baca karena pelayaran bukan status Berlayar.

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F05, D02, SYS-DATA-2, NEL-13
- Perubahan: Layar persinggahan digabung dan disambungkan ke `DatabaseLokal` (`catatPersinggahan`, `ubahPersinggahan`, `hapusPersinggahan` beserta `konfirmasiTanggal`), rute `/nelayan/pelayaran/:id/persinggahan`, menu Catatan, tab Persinggahan di detail pelayaran, pilihan persinggahan di form penjualan, dan tombol ubah data ditolak dari layar Sinkron.
- Uji: Lulus (Zamil) dengan catatan. Rute, menu Catatan, tab Persinggahan di detail pelayaran, dan pilihan persinggahan di form penjualan tersambung, diuji lewat `persinggahan_sambungan_test.dart` dan `rute_ubah_ditolak_test.dart` (bagian dari 583 tes mobile yang lulus). Temuan Zadine 1 (tinggi, perlu tindak lanjut): tombol ubah data ditolak untuk persinggahan di layar Sinkron (NEL-16) hanya membuka daftar persinggahan, tidak membawa id butir yang ditolak, dan tidak memanggil `perbaikiOperasiDitolak` setelah disimpan ulang, sehingga butir lama tetap tertinggal di "Perlu diperbaiki" walau sudah diperbaiki (`rute.dart:209-212`, `database_lokal.dart:1262-1275`).

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F05, D02, SYS-DATA-2, SYS-AUTH-3, NEL-13
- Perubahan: Menggabungkan perbaikan antrean ditolak per kapal (`fix/antrean-ditolak-kapal`: `batalkanHapus`, `buangDataDitolak`, dan `ambilAntreanDitolak` memeriksa kapal sesi). `batalkanHapus` penjualan kini menolak bila persinggahan acuannya sudah dihapus. `buangDataDitolak` untuk persinggahan kini mencocokkan field JSON `id_lokal_persinggahan` pada entitas penjualan, bukan `String.contains`. Teks galat lokasi diselaraskan dengan UI (`"Lokasi pelabuhan wajib diisi."` dan `"Lokasi pelabuhan maksimal 100 karakter."`).
- Uji: Lulus (Zamil). `flutter analyze` bersih, `flutter test` lulus semua (mobile 587 tes, domain 29 tes). Menutup dua temuan tinggi dari tinjauan sebelumnya: Zadine 1 mengonfirmasi lewat baca kode bahwa `batalkanHapus` penjualan kini melempar `GalatCatatan` bila persinggahan acuannya sudah dihapus (`database_lokal.dart:522,567-578`), dan `buangDataDitolak` untuk persinggahan kini menyaring ketat lewat `id_lokal_persinggahan` hasil parse JSON, bukan `String.contains` mentah (`database_lokal.dart:693-720`). Teks galat lokasi di `database_lokal.dart:1269-1276` sudah sama dengan UI. Catatan rendah dari Zadine 1 untuk ditindaklanjuti lain waktu: penjualan berstatus menunggu (belum ditolak server) masih ikut terhapus permanen bila persinggahan induknya dibuang (`database_lokal.dart:693-720`).

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: chore
- ID: SRS-F05, D02, SYS-DATA-2, SYS-AUTH-3, NEL-13, NEL-16
- Perubahan: Menggabungkan `origin/develop` (`729e16d`) dengan prosedur squash untuk tahap 3 (`5640c38`) dan PR 69 jenis ikan (`729e16d`). Seluruh berkas non-persinggahan dikembalikan ke versi `origin/develop` (termasuk pencocokan persis `idLokal` `merujukInduk` dari `8ee2a8e`, `_halamanTab` di `rute.dart`, dan `halaman_status_sinkronisasi.dart` beserta tesnya). Penjagaan persinggahan di `batalkanHapus` penjualan dan `buangDataDitolak` tetap dipertahankan. `docs/changelog/fix-antrean-ditolak-kapal.md` dihapus karena sudah tergantikan `8ee2a8e` di `develop`.
- Uji: Lulus otomatis dengan catatan (Zamil), menunggu perbaikan temuan Zadine 1. `dart format --output=none --set-exit-if-changed .` lulus (mobile 181, domain 9, api_client 12 berkas, 0 berubah), `flutter analyze` bersih di ketiga paket, `flutter test` lulus semua (mobile 635, domain 30, api_client 47), `flutter build apk --debug` lulus (`app-dev-debug.apk`). Temuan Zadine 1 yang terkonfirmasi Zamil: (Tinggi) `buangDataDitolak` persinggahan memakai `merujukInduk` pada payload `buat` yang belum diterima sehingga penjualan `pj-1` yang awalnya merujuk `s-1` (masih menunggu) lalu diubah ke tanpa persinggahan atau `s-2` tetap ikut terhapus permanen beserta antreannya saat `s-1` dibuang (`database_lokal.dart:703-749`); (Sedang) `ruteUbah` persinggahan langsung memanggil `jsonDecode(item.data!)` tanpa penjagaan `null`/JSON rusak/`id_lokal_pelayaran` kosong (`rute.dart:239-245`). Belum push.

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F05, D02, SYS-DATA-2, NEL-13, NEL-16
- Perubahan: Memperbaiki `buangDataDitolak` untuk persinggahan agar menentukan penjualan turunan dari kolom `id_lokal_persinggahan` pada tabel `penjualan` aktif sekarang (bukan payload antrean lama), dan hanya ikut membuang penjualan yang operasi `buat`-nya sudah ditolak server sehingga penjualan yang sudah dilepas atau masih menunggu tidak ikut terhapus. Menjaga `ruteUbah` persinggahan lewat `_idPelayaranDariData` agar mengembalikan `null` saat `data` null, JSON rusak, atau `id_lokal_pelayaran` kosong. Menambah tes untuk kedua temuan dan memperbarui fixture `batalkan_hapus_test.dart`.
- Uji: Lulus (Zamil). `dart format --output=none --set-exit-if-changed lib test` di mobile (181 berkas, 0 berubah; perintah pada `.` gagal menelusuri folder `build/flutter_secure_storage` di Windows) serta `.` di domain (9 berkas) dan api_client (12 berkas) lulus; `flutter analyze` bersih di ketiga paket; `flutter test` lulus semua (mobile 637, domain 30, api_client 47); `flutter build apk --debug` lulus (`app-dev-debug.apk`). Zadine 1 mengonfirmasi kedua temuan sebelumnya (Tinggi `buangDataDitolak` persinggahan di `database_lokal.dart:716-752` dan Sedang `ruteUbah` persinggahan di `rute.dart:239-259`) tertutup tanpa celah baru. Catatan rendah: tes belum mencakup penjualan aktif yang masih menunggu (harus ditolak `GalatCatatan`), pindah ke `s-2`, serta input JSON bukan `Map`/bukan `String`/spasi saja di `rute_ubah_ditolak_test.dart`. Belum push (menunggu izin Mandor/hasil Budi).
