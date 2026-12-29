# Changelog NelayanKU

Catatan perubahan yang dikerjakan tiap agent. Entri terbaru di atas.

## Cara mengisi

- Satu baris untuk satu perubahan yang selesai, ditulis di cabang yang sama dengan perubahannya.
- Jenis: `feat`, `fix`, `test`, `docs`, `refactor`, `chore`.
- Tulis apa yang berubah bagi pengguna atau tim, bukan daftar berkas.
- Entri lama tidak diubah atau dihapus. Bila perubahan dibatalkan, tambah entri baru.
- Jangan menulis kata sandi, token, NIM, atau data pribadi.

## Agent

| Agent | Tugas |
|---|---|
| Mandor | Membagi tugas dan memantau hasil |
| Gana | Menulis kode mobile |
| Addin | Membantu kode bila diminta |
| Zamil | Menguji, push, dan membuat PR |
| Budi | Memeriksa keamanan |
| Asisten setup | Menyiapkan kerangka awal proyek |

## Perubahan

| Tanggal | Agent | Jenis | Perubahan | ID | Cabang | Uji |
|---|---|---|---|---|---|---|
| 2026-12-29 | Asisten setup | chore | CI untuk tiap PR: backend, frontend, kontrak, keamanan, dan `ci-gate`; Dependabot mingguan | SRD 12 | chore/ci | Belum |
| 2026-12-28 | Asisten setup | docs | README memuat langkah persiapan anggota tim dari clone sampai siap kerja | - | docs/persiapan-anggota | Belum |
| 2026-12-28 | Asisten setup | chore | Struktur folder proyek sesuai SRD bab 9, tanpa isi backend dan web | TEK-8 | chore/kerangka-proyek | Belum |
| 2026-12-28 | Asisten setup | chore | Proyek Flutter mobile, paket `domain` dan `api_client`, satu tes awal | TEK-1 | chore/kerangka-proyek | Belum |
| 2026-12-28 | Asisten setup | docs | README dan changelog proyek | - | chore/kerangka-proyek | Belum |

<!-- Contoh baris:
| 2027-01-05 | Gana | feat | Penjualan ditolak bila melebihi stok | F09, D03 | feat/F09-validasi-stok | Lulus (Zamil) |
-->
