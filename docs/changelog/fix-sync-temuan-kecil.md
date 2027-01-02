- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: SRS-F16, SRS-F04, SRS-F05, SYS-AUTH-3, NEL-16
- Perubahan: Mengamankan pembacaan JSON di `buangDataDitolak` dan dialog konfirmasi "Buang data ini" agar payload rusak tidak menimbulkan galat atau menghapus data lain. Mewajibkan parameter `sesi` pada `ambilAntreanDitolak` dan `kirimUlangPelayaran` (termasuk meneruskan sesi di layar Status Sinkronisasi) agar data lintas kapal, peran non-Nelayan, atau sesi tanpa kapal ditolak. Memastikan `hitungDitolakPelayaran` konsisten dengan daftar "Perlu diperbaiki" (mengecualikan `INDUK_DITOLAK`) serta mendukung penyaringan sesi. Memulihkan `estimasiPulang` pelayaran lokal ke nilai riwayat estimasi terbaru yang tersisa atau `nilaiLama` setelah operasi estimasi ditolak dibuang. Menambah tes negatif untuk JSON rusak, isolasi sesi, `INDUK_DITOLAK`, pemulihan estimasi, serta penjagaan penjualan menunggu/pindah persinggahan; perilaku pembuangan penjualan yang sudah ditolak bersama persinggahan induk tidak diubah menunggu keputusan aturan bisnis F16.
- Uji: Lulus (Zamil) — format, analyze, flutter test 700/700, build APK debug dev

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Gana
- Jenis: test
- ID: SRS-F16, SRS-F04, SRS-F05, NEL-16
- Perubahan: Memperkuat tes pemulihan `estimasiPulang` saat membuang estimasi ditolak (menyisakan beberapa riwayat estimasi berbeda dari `nilaiLama`, dua estimasi berwaktu sama untuk tie-breaker `rowId`, baris `STATUS` lebih baru, serta pembuangan estimasi yang lebih lama), menambah tes `pantauBelumTerkirim` untuk baris `diterima` + `INDUK_DITOLAK` basi dan gabungan `menunggu` + `INDUK_DITOLAK` pada `id_lokal` yang sama, serta memastikan `op-jual` tetap menunggu saat penjualan dipindah ke persinggahan lain.
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: SRS-F04, SRS-F16, NEL-16
- Perubahan: Menyambung `nilaiLama` pada riwayat `ESTIMASI` berikutnya (berdasarkan urutan `waktuPerubahan` dan `rowId` naik pada pelayaran yang sama) saat satu riwayat estimasi ditolak dibuang di `buangDataDitolak`, sehingga pembuangan berurutan dari perubahan yang lebih lama atau tengah tetap mengembalikan `estimasiPulang` ke nilai awal sebelum seluruh perubahan yang ditolak. Menambah tes rantai 2 perubahan (kedua urutan buang) dan 3 perubahan dengan `waktuPerubahan` sama serta baris `STATUS` di antaranya.
- Uji: Sebagian (Zamil) — format, analyze, flutter test 703/703, build APK debug dev lulus; tinjauan kode menemukan 1 Tinggi & 1 Sedang (SRS-F04), belum siap push

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: SRS-F04, SRS-F16, NEL-16
- Perubahan: Membatasi penyambungan `nilaiLama` di `buangDataDitolak` hanya bila `estimasiSebelum != null` dan riwayat `ESTIMASI` berikutnya masih murni lokal (`idRiwayat == null` serta seluruh baris antrean sinkronnya belum berstatus `diterima`), sehingga riwayat yang sudah diterima server dan `nilaiLama` valid tidak pernah tertimpa (SRS-F04). Memperbarui tes di `batalkan_hapus_test.dart` untuk memeriksa `nilaiLama` baris `ESTIMASI` tersisa, isolasi pelayaran kedua (`p-lain`), perlindungan baris diterima/server, serta penjagaan `nilaiLama` `null`.
- Uji: Lulus (Zamil) — format, analyze, flutter test 704/704, build APK debug dev
