# NelayanKU

Aplikasi manajemen operasional kapal penangkap ikan untuk nelayan, pengelola kapal, dan admin.

## Persiapan anggota tim

Ikuti berurutan sebelum mengubah apa pun. Lewati langkah clone bila foldernya sudah ada.

1. Ambil kode dan pindah ke cabang kerja bersama:

   ```sh
   git clone https://github.com/Mr-Javkuds/Nelayanku.git
   cd Nelayanku
   git switch develop
   ```

2. Ambil dokumen tim ke folder `DOC`. Repo ini privat, jadi terima undangannya dan masuk ke akun GitHub lebih dulu:

   ```sh
   git clone https://github.com/Mr-Javkuds/Nelayanku-Dokumen.git DOC
   ```

3. Buka `DOC/MULAI.md` dan ikuti sampai selesai. Isinya pemasangan, pembagian tugas, dan cara kerja tim.

Folder `DOC` diabaikan git dan tidak boleh masuk ke repo ini. Semua perubahan masuk lewat PR ke `develop`.

## Teknologi

| Bagian | Teknologi |
|---|---|
| Mobile dan web admin | Flutter, Drift |
| Server | Go |
| Basis data | PostgreSQL |

## Struktur

| Folder | Isi |
|---|---|
| `frontend/` | Aplikasi mobile, web admin, dan paket bersama |
| `backend/` | Server Go |
| `contracts/` | Kontrak OpenAPI dan kasus uji bersama |
| `infra/` | Docker Compose dan skrip deploy |
| `docs/` | Dokumen dan changelog |
| `diagram/` | Berkas sumber diagram |

## Menjalankan aplikasi mobile

```sh
cd frontend
flutter pub get
cd mobile
flutter run
```

Bagian server dan akun demo ditambahkan setelah tersedia.
