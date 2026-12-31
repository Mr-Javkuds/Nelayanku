- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F16, API-7, API-19
- Perubahan: Catatan Nelayan di HP terkirim otomatis ke server saat ada data baru, saat aplikasi dibuka atau kembali ke depan, dan tiap 30 detik selama antrean belum kosong. Sesi habis (401) menjeda pengiriman sampai login ulang tanpa menghapus data. Data yang ditolak tidak dikirim ulang otomatis. Pada flavor dev build debug tanpa `ALAMAT_SERVER`, semua data dianggap diterima tanpa jaringan. Belum ada: pengiriman ulang data turunan (dijawab `INDUK_DITOLAK`) setelah induknya diperbaiki; itu tugas terpisah di database lokal bersama daftar "Perlu diperbaiki" NEL-16. Pengiriman saat aplikasi tertutup juga belum ada
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: test
- ID: SRS-F16
- Perubahan: Wadah bantuan tes pelayaran memakai server yang tidak terjangkau, supaya data tetap menunggu dan tidak langsung diterima klien contoh. Isi tes pelayaran tidak berubah
- Uji: Belum
