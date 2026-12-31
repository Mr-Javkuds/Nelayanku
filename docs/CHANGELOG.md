# Changelog NelayanKU

Catatan perubahan yang dikerjakan tiap agent. Entri baru ditulis di folder [`changelog/`](changelog/), satu berkas per cabang. Tabel di berkas ini adalah arsip dan tidak ditambah lagi.

## Cara mengisi

- Buat satu berkas di `docs/changelog/` pada cabang yang sama dengan perubahannya. Namanya nama cabang dengan `/` diganti `-`, misalnya `feat/F09-validasi-stok` menjadi `feat-F09-validasi-stok.md`.
- Satu entri untuk satu perubahan yang selesai. Bila satu cabang punya beberapa entri, pisahkan dengan baris `---`.
- Jangan mengubah berkas milik cabang lain.
- Isi `Uji` dengan `Belum` sampai perubahan itu diuji.
- Jenis: `feat`, `fix`, `test`, `docs`, `refactor`, `chore`.
- Tulis apa yang berubah bagi pengguna atau tim, bukan daftar berkas.
- Entri lama tidak diubah atau dihapus. Bila perubahan dibatalkan, tambah entri baru.
- Jangan menulis kata sandi, token, NIM, atau data pribadi.

Contoh isi berkas:

```markdown
- Tanggal: 2027-01-05
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: F09, D03
- Perubahan: Penjualan ditolak bila melebihi stok
- Uji: Lulus (Zamil)
```

## Agent

| Agent | Tugas |
|---|---|
| Mandor | Membagi tugas dan memantau hasil |
| Gana | Menulis kode mobile |
| Addin | Membantu kode bila diminta |
| Zamil | Menguji, push, dan membuat PR |
| Budi | Memeriksa keamanan |
| Asisten setup | Menyiapkan kerangka awal proyek |

## Arsip perubahan

| Tanggal | Agent | Jenis | Perubahan | ID | Cabang | Uji |
|---|---|---|---|---|---|---|
| 2026-12-31 | Gana | feat | Klien API kapal (`GET /kapal`, `POST /kapal`, `PATCH /kapal/{id}`) di paket `api_client` dan pemisahan pengirim HTTP internal dengan dukungan `PATCH` | SRS-F02, API-12, API-13 | feat/F02-klien-kapal | Lulus tes, build web, dan build APK debug (Zamil) |
| 2026-12-31 | Addin 2 | test | Tes klien kapal (daftar, tambah, ubah) termasuk penolakan server, jawaban tidak sah, dan header Android serta Web | SRS-F02, API-12, API-13 | feat/F02-klien-kapal | Lulus tes, build web, dan build APK debug (Zamil) |
| 2026-12-31 | Addin | feat | Model `Kapal` di paket `api_client` membaca data kapal dari server, termasuk status pelayaran aktif, keterlambatan, dan waktu sinkron terakhir; data yang tidak sesuai kontrak ditolak | F02 | feat/F02-klien-kapal | Lulus tes, build web, dan build APK debug (Zamil) |
| 2026-12-30 | Agent Alin | feat | Login, logout, dan nama Admin di web memakai server lewat `KlienLogin` di build rilis atau dengan `--dart-define=PAKAI_SERVER=true`, selain itu tetap data tiruan; sesi dipulihkan saat halaman dimuat ulang; tombol Simpan di Buat akun mati untuk Nelayan bila daftar kapal belum tersedia | SRS-F01, API-1, API-11, SEC-7 | feat/F01-web-sambung-login | Lulus (Alin) |
| 2026-12-30 | Gana | feat | Tabel lokal persinggahan, jenis ikan, tangkapan, dan penjualan, integrasi tujuh tabel operasional dan tiga fungsi hapus lunak di DatabaseLokal, serta tes tabel hasil laut | F05, F08, F09, SYS-DATA-2, SYS-DATA-3 | feat/F08-tabel-operasional | Lulus (Zamil) |
| 2026-12-30 | Addin 2 | test | Tes tabel lokal perbekalan, biaya, dan perawatan: simpan-baca, penolakan nilai di luar batas, dan aturan hapus perbekalan | F07, F10, F11, SYS-DATA-2, SYS-DATA-3 | feat/F08-tabel-operasional | Lulus (Zamil) |
| 2026-12-30 | Addin | feat | Tabel lokal perbekalan, biaya, dan perawatan di aplikasi mobile dengan penanda terhapus serta batas nilai kategori biaya, jenis, dan status perawatan | F07, F10, F11 | feat/F08-tabel-operasional | Lulus (Zamil) |
| 2026-12-30 | Gana | feat | Tabel lokal kapal, pelayaran, dan riwayat di aplikasi mobile beserta indeks unik parsial pelayaran aktif per kapal (D01) dan transaksi pencatatan riwayat otomatis (N06) | F02, F03, D01, N06 | feat/F03-tabel-pelayaran | Lulus (Zamil) |
| 2026-12-30 | Agent Alin | feat | Beranda web admin berisi jumlah akun per peran dan status (ADM-02), halaman Tentang berisi batas fungsi dan versi (ADM-06), serta `KartuAngka` dan 3 ikon baru di `ui_kit`; jumlah akun masih memakai data tiruan | SRS-F01, API-A2, D05 | feat/F01-web-beranda | Lulus (Alin) |
| 2026-12-30 | Gana | feat | Klien login mendukung pengambilan akun sendiri (`GET /auth/saya`) untuk Android dan web di paket `api_client` | API-11, F01 | feat/F01-klien-akun-saya | Lulus tes, build web, dan build APK debug (Zamil) |
| 2026-12-30 | Gana | feat | Logika antrean sinkron lokal di aplikasi mobile: batas 100 operasi siap kirim, penahanan id_lokal ditolak, penerapan hasil server sebagian, perbaikan operasi ditolak dalam transaksi, dan daftar operasi ditolak | F16 | feat/F16-logika-antrean | Lulus (Zamil) |
| 2026-12-30 | Agent Alin | feat | Halaman buat akun Nelayan dan Pengelola di web admin (ADM-04): kapal wajib untuk Nelayan, pesan galat per kolom, dan tombol "+ Buat akun" di daftar akun; masih memakai data tiruan | SRS-F01, SEC-9, API-A1, API-A2 | feat/F01-web-buat-akun | Lulus (Alin) |
| 2026-12-30 | Addin | chore | Perintah `flutter run` dan `flutter build apk` tanpa `--flavor` memakai flavor dev; build rilis tetap wajib menyebut prod atau staging | SRD 11.1, SEC-3 | chore/SEC-3-flavor-android | Lulus (Zamil) |
| 2026-12-30 | Addin | chore | Aplikasi mobile punya flavor dev, demo, staging, dan prod yang bisa terpasang bersamaan; HTTP tanpa TLS hanya diizinkan di dev dan demo, dan alamat server diperiksa sebelum dipakai | SRD 11.1, SEC-3 | chore/SEC-3-flavor-android | Lulus (Zamil) |
| 2026-12-30 | Agent Alin | feat | Menu samping web admin, daftar akun dengan pencarian (ADM-03), dan detail akun (ADM-05): reset sandi dengan batas 72 byte, ubah tautan kapal, nonaktifkan, dan aktifkan lagi; ikon di kolom isian `ui_kit` menjadi 24; akun masih memakai data tiruan | SRS-F01, SEC-9, API-A1, API-A2 | feat/F01-web-daftar-akun | Lulus (Alin) |
| 2026-12-30 | Gana | feat | Klien login mendukung pilihan platform Android dan web serta logout (`POST /auth/logout`) di paket `api_client` | F01, API-1, API-11, SEC-7 | feat/F01-klien-login-web | Lulus (Zamil) |
| 2026-12-30 | Addin | feat | Halaman Nelayan dan Pengelola memakai bar atas dan menu bawah lima tab dari design system; menekan tab membuka halamannya, dan tema terang terpasang di aplikasi mobile | F01, SYS-AUTH-1 | feat/F01-navigasi-mobile | Lulus (Zamil) |
| 2026-12-30 | Gana | feat | Klien API login Android di paket `api_client` beserta tes unit server tiruan | F01, API-1 | feat/F01-klien-login | Lulus (Zamil) |
| 2026-12-30 | Agent Alin | feat | Kerangka web admin dan halaman login (ADM-01): pesan galat, akun terkunci, dan pengalihan bila belum masuk; login masih memakai data tiruan | SRS-F01, SEC-7, TEK-2 | feat/F01-web-login | Lulus (Alin) |
| 2026-12-30 | Addin | feat | Aplikasi mobile menampilkan halaman sesuai peran: belum masuk ke halaman masuk, Nelayan dan Pengelola ke berandanya masing-masing; isi halaman masih sementara | F01, SYS-AUTH-1, SYS-AUTH-5 | feat/F01-rute-per-peran | Lulus (Zamil) |
| 2026-12-30 | Gana | feat | Basis data lokal Drift, tabel antrean sinkronisasi operasi `POST /sync`, dan provider database di aplikasi mobile | F16 | feat/F16-tabel-antrean | Lulus (Zamil) |
| 2026-12-30 | Gana | fix | Titik di luar angka saat menempel berat, misalnya `Maks. 50 kg` dan `400 kg.`, tidak lagi dianggap titik desimal | SRD 9 | fix/ui-kit-tempel-angka | Lulus (Zamil) |
| 2026-12-30 | Asisten setup | fix | Berat yang ditempel dengan titik desimal, misalnya `12.50`, tidak lagi terbaca sebagai ribuan (`1.250`) | SRD 9 | fix/ui-kit-tempel-angka | Lulus (Zamil) |
| 2026-12-30 | Agent Alin | feat | Komponen lanjutan `ui_kit`: bar atas, menu bawah, daftar, rekap, banner, dialog, tampilan kosong, memuat, dan gagal, tab, pilihan, sakelar, serta lencana sinkron | SRD 9, D05 | feat/ui-kit-komponen-lanjut | Lulus (Alin) |
| 2026-12-30 | Gana | chore | Pustaka Riverpod, go_router, dan Drift terpasang di aplikasi mobile beserta `ProviderScope` dan rute awal | TEK-1 | chore/TEK-1-pasang-pustaka-mobile | Lulus (Zamil) |
| 2026-12-30 | Agent Alin | feat | Komponen dasar `ui_kit`: tombol, kolom isian (teks, angka, sandi, tanggal, pilihan), kartu, chip status, ikon, serta format rupiah, berat, dan tanggal | SRD 9 | feat/ui-kit-komponen-dasar | Lulus (Alin) |
| 2026-12-30 | Agent Alin | feat | Paket `ui_kit`: warna, huruf, jarak, sudut, dan tema terang yang sama dengan Figma, untuk mobile dan web admin | SRD 9 | feat/ui-kit-token | Lulus (Alin) |
| 2026-12-29 | Gana | chore | Cadangan otomatis dan transfer perangkat Android dimatikan agar antrean lokal tidak pulih di perangkat lain | SEC-10 | chore/SEC-10-matikan-cadangan | Lulus (Zamil) |
| 2026-12-29 | Asisten setup | chore | CI untuk tiap PR: backend, frontend, kontrak, keamanan, dan `ci-gate`; Dependabot mingguan | SRD 12 | chore/ci | Belum |
| 2026-12-29 | Asisten setup | docs | Kontrak: persinggahan yang sudah dipakai penjualan tidak bisa dihapus (`MASIH_DIPAKAI`) | F05, API-7, SYS-DATA-2 | feat/kontrak-api | Belum |
| 2026-12-28 | Agent Naya | docs | Kontrak API pelayaran, estimasi, riwayat, penjualan, sinkronisasi, dan cek server | API-2, API-3, API-4, API-5, API-7, API-10, API-14, API-15, API-19 | feat/kontrak-api, feat/F03-kontrak-pelayaran-sync | Belum |
| 2026-12-28 | Agent Naya | docs | Kontrak API login, akun sendiri, kelola akun, dan kapal | API-1, API-11, API-12, API-13, API-A1, API-A2 | feat/kontrak-api, feat/F01-kontrak-akun-kapal | Belum |
| 2026-12-28 | Asisten setup | docs | README memuat langkah persiapan anggota tim dari clone sampai siap kerja | - | docs/persiapan-anggota | Belum |
| 2026-12-28 | Asisten setup | chore | Struktur folder proyek sesuai SRD bab 9, tanpa isi backend dan web | TEK-8 | chore/kerangka-proyek | Belum |
| 2026-12-28 | Asisten setup | chore | Proyek Flutter mobile, paket `domain` dan `api_client`, satu tes awal | TEK-1 | chore/kerangka-proyek | Belum |
| 2026-12-28 | Asisten setup | docs | README dan changelog proyek | - | chore/kerangka-proyek | Belum |
