- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F16, API-7
- Perubahan: Data turunan yang tertahan karena jawaban `INDUK_DITOLAK` lama kini bisa dikirim ulang dengan `id_operasi` baru lewat tombol "Sinkron sekarang", selama tidak ada data lain yang masih harus diperbaiki. Pewaktu 30 detik tidak melakukannya, supaya tidak berulang tanpa henti. Tes keluar di tengah pengiriman dikembalikan
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: NEL-16, SRS-F16
- Perubahan: Layar Status Sinkronisasi: waktu sinkron terakhir, jumlah data menunggu per jenis, tombol "Sinkron sekarang", daftar "Perlu diperbaiki" dengan pesan server, serta tanda untuk tidak ada sinyal, sedang mengirim, sesi habis, dan kiriman yang gagal di server. Saat server tidak terjangkau, sambungan tetap dicek tiap 30 detik walau antrean kosong. Belum ada: rute ke layar ini dan tombol ubah di daftar "Perlu diperbaiki"
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: test
- ID: SRS-F16
- Perubahan: Tes antrean memastikan turunan tidak terkirim sebelum induknya diperbaiki, dan dilepas setelah induk yang ditolak dihapus. Kasus flavor `prod` dengan debug dan flavor `dev` tanpa debug dikembalikan di tes klien sinkron contoh. Kode aplikasi tidak berubah
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: NEL-16, SRS-F16, API-7
- Perubahan: Mengubah catatan yang ditolak server kini memperbaiki operasi yang ditolak itu: `id_operasi` baru, waktu lama, dan nilai baru untuk kolom yang sudah ada di dalamnya. Operasi "ubah" tetap diantre di akhir, supaya perubahan lain yang sudah menunggu tidak kalah waktu. Simpan item perbekalan tanpa perubahan juga mengirim ulang. Pelayaran dan "hapus" yang ditolak belum bisa diperbaiki dengan cara ini. Lencana di bilah atas kini ikut menghitung turunan yang tertahan
- Uji: Belum
