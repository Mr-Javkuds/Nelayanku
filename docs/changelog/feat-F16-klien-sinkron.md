- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F16
- Perubahan: Klien sinkron di `api_client`: cek server terjangkau (`GET /health`) dan kirim perubahan dari HP Nelayan (`POST /sync`) dengan hasil diterima atau ditolak per operasi. Pengirim antrean belum dibuat
- Uji: Lulus (Zamil): analyze, 47 tes api_client, 278 tes mobile

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F16
- Perubahan: Jawaban sinkron ditolak bila jumlah atau urutan `id_operasi` berbeda dari yang dikirim. Cek server berhasil hanya bila jawaban 200 berisi `status: ok`, sehingga halaman login WiFi tidak dianggap server
- Uji: Lulus (Zamil): analyze, 47 tes api_client, 278 tes mobile
