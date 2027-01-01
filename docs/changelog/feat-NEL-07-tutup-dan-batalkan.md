- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F03, D02, NEL-07
- Perubahan: Layar tutup pelayaran digabung di atas detail pelayaran (PR 57) beserta sambungan tombol dan rute `/nelayan/pelayaran/:id/tutup`. Pemanggilan `periksaUbahStatus` dilengkapi `totalItem` agar sesuai aturan checklist kosong terbaru. Tes layar tutup memakai bantuan tes bersama dari NEL-05 dan rute tutup ikut diuji untuk pengguna yang belum masuk
- Uji: Lulus (Zamil). `flutter analyze` bersih, `flutter test` lulus semua (mobile 378 tes, domain 20 tes), `flutter build apk --debug` berhasil. Dicocokkan dengan SRS-F03 dan D02: tombol "Tutup pelayaran" di detail membuka `/nelayan/pelayaran/:id/tutup` dan kembali ke detail hanya-baca (rute_pelayaran_test.dart baris 84-104); dialog Batalkan di status Persiapan tetap berfungsi (halaman_detail_pelayaran_test.dart); waktu pulang di masa depan ditolak (halaman_tutup_pelayaran_test.dart "waktu di masa depan ditolak"); pelayaran Selesai hanya dapat dibaca di layar detail maupun layar tutup.

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: chore
- ID: SRS-F03, D02, NEL-07
- Perubahan: Cabang tutup dan batalkan pelayaran digabung dengan `develop` setelah PR 57 di-squash (`a20e56e`), tanpa bentrok; `periksaUbahStatus` tetap mengisi `totalItem` dan `onTutup` serta rute `tutup` tetap tersambung
- Uji: Lulus (Zamil). Commit diuji `d789abd`. `flutter analyze` bersih (No issues found!). `flutter test` lulus semua: mobile 433 tes, domain 20 tes, `flutter pub get` tanpa galat. Alur tutup dan batalkan dicocokkan dengan SRS-F03/D02/NEL-07 lewat tes yang ada dan tinjauan kode bersama Zadine 1: tombol Tutup/Batalkan di detail tersambung ke `/nelayan/pelayaran/:id/tutup` dan dialog batal; waktu pulang kosong/lebih awal/di masa depan ditolak dengan pesan sesuai; alasan batal kosong ditolak; status Selesai/Dibatalkan menjadi hanya-baca; transisi tidak sah ditolak tanpa mengubah data. Temuan Zadine 1 (beda kode-dokumen, bukan gagal tes): pesan "waktu tidak boleh lebih dari waktu sekarang" belum tercatat di SRD/openapi/Daftar_Perubahan_G3; tombol Batalkan memakai gaya teks biasa, bukan gaya bahaya seperti di Designer_Doc; banner layar Tutup untuk pelayaran berstatus Dibatalkan belum sama dengan layar Detail; stok sisa negatif belum ada peringatan/tes. Tidak bisa diuji dari sisi ini: validasi ulang di server dan kasus keterlambatan F17 (API-3), karena tugas ini hanya meninjau layar mobile lokal.
