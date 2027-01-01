- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F03, SRS-F16, D01, D02, D04, N06
- Perubahan: Buka pelayaran dan ubah status di database lokal memeriksa aturan domain, lalu menyimpan pelayaran, riwayat, dan antrean sinkron dalam satu transaksi. Waktu berangkat dan pulang disimpan tanpa detik. Daftar pelayaran dan satu pelayaran beserta riwayatnya bisa dipantau
- Uji: Lulus (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin
- Jenis: refactor
- ID: SRS-F03, SRS-F16
- Perubahan: ID pelayaran baru dan ID operasi antrean dibuat otomatis (UUID) oleh fungsi database, tidak lagi dikirim layar
- Uji: Lulus (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin
- Jenis: fix
- ID: SRS-F03, SYS-AUTH-3
- Perubahan: Pelayaran milik kapal lain tidak bisa diubah statusnya atau dibaca, diperlakukan sama seperti tidak ditemukan
- Uji: Lulus (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin
- Jenis: chore
- ID: SRS-F03, SRS-F07, SRS-F10, SRS-F11
- Perubahan: Cabang digabung dengan `develop`. Database perawatan, biaya, dan perbekalan memakai status pelayaran dari `packages/domain`, tanpa perubahan perilaku
- Uji: Lulus (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F03, D02
- Perubahan: Waktu berangkat dan waktu pulang aktual yang lebih dari waktu sekarang ditolak, dibandingkan sampai menit
- Uji: Lulus (Zamil)
