- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: feat
- ID: SRS-F06, D04, SRS-F16, SYS-DATA-3
- Perubahan: Tabel checklist (skema database versi 2) dan layanan database checklist; ubah status pelayaran menghitung sendiri item belum siap dan tanda pengecualian
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: fix
- ID: SRS-F03, SRS-F06, D04
- Perubahan: Mulai berlayar ditolak bila seluruh item checklist terhapus; minimal satu item harus tersedia
- Uji: Lulus (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: fix
- ID: SRS-F06, SYS-AUTH-3
- Perubahan: Checklist milik pelayaran kapal lain tidak terbaca dan tidak bisa diubah
- Uji: Lulus (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: feat
- ID: NEL-08, SRS-F06, D04, D05
- Perubahan: Layar checklist kesiapan (tandai, kecualikan beralasan, tambah, hapus, hanya-baca setelah Berlayar); pelayaran baru langsung berisi 8 item Belum siap
- Uji: Lulus (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: SRS-F06, SRS-F16, NEL-08
- Perubahan: Menghapus item checklist ikut membersihkan antrean sinkronnya, jadi item yang belum pernah diterima server tidak menyisakan antrean. Tombol tambah item kini berupa tombol teks "+ Tambah item"
- Uji: Lulus (Zamil)

---

- Tanggal: 2026-12-31
- Anggota: Yusuf
- Agent: Gana
- Jenis: chore
- ID: SRS-F03, SRS-F06
- Perubahan: Checklist digabung dengan database pelayaran terbaru, termasuk aturan waktu berangkat dan pulang yang tidak boleh lebih dari waktu sekarang
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: refactor
- ID: SRS-F06, D04
- Perubahan: Aturan "Mulai berlayar ditolak bila checklist kosong" dipindah ke periksaUbahStatus di domain; database hanya mengirim jumlah item. Pesan dan perilaku tidak berubah
- Uji: Lulus (Zamil)
