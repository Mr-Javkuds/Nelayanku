- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: NEL-02, NEL-04, NEL-05, SRS-F03, SRS-F12, D01, D05
- Perubahan: Menyelaraskan tampilan NEL-02 (Beranda Nelayan), NEL-04 (Daftar Pelayaran), dan NEL-05 (Detail Pelayaran) dengan desain Figma node `137:90` hanya memakai token dan komponen `ui_kit` tanpa mengubah `frontend/packages/ui_kit/` maupun layar Alin. Menambahkan widget lokal sementara (usulan komponen `ui_kit`): `KartuRingkasPelayaran` + `BilahProgresPelayaran` (`lib/fitur/pelayaran/kartu_ringkas_pelayaran.dart`), `TombolAksiCepat`, dan `KartuSorotanKeuangan` (`lib/fitur/nelayan/kartu_beranda_nelayan.dart`). NEL-02 menampilkan sapaan, judul "Catat cepat" dengan grid 2x2 pintasan (label tetap memakai "+ " sesuai DOC/), total stok ikan di kapal, kartu peringatan gabungan perbekalan dan perawatan terdekat dengan area ketuk terpisah, dan kartu sorotan laba/rugi sementara. NEL-04 menampilkan caption aturan D01, bagian "Riwayat", dan tombol lebar penuh "Buka pelayaran" hanya bila tidak ada pelayaran aktif. NEL-05 menyusun tombol "Perbarui estimasi" dan "Tutup pelayaran" sejajar 2 kolom saat Berlayar (bertumpuk saat huruf besar) dengan tab default tetap Checklist. NEL-01 dibiarkan tanpa subjudul sesuai DOC/. Memperbarui dan menambah tes widget termasuk kasus negatif (rugi sementara, estimasi terlewat, tanpa pelayaran aktif).
- Uji: Lulus (Zamil; widget kini di ui_kit sejak 636575d, perbaikan di 757f08f)

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Gana
- Jenis: refactor
- ID: NEL-02, NEL-04, SRS-F03, SRS-F12, D05
- Perubahan: Memindahkan komponen `TombolAksiCepat`, `KartuRingkasPelayaran`, `BilahProgresPelayaran`, dan `KartuSorotanKeuangan` ke `ui_kit` beserta ekspor di barrel utama dan tes widget-nya, lalu mengganti implementasi lokal di mobile agar mengimpor dari `ui_kit`.
- Uji: Lulus (Zamil)

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: NEL-02, NEL-04, NEL-05, D05
- Perubahan: Meneruskan status terlambat ke kartu ringkas pelayaran di NEL-04 agar bilah progres memakai warna peringatan saat melewati estimasi pulang, menumpuk tombol Catat cepat di NEL-02 menjadi satu kolom saat huruf besar, serta melengkapi unit dan widget test kasus batas untuk progres pelayaran, ringkasan beranda, daftar pelayaran, dan detail pelayaran.
- Uji: Lulus (Zamil)
