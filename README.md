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

## Menjalankan server

Perlu Docker Desktop yang sudah menyala. Go tidak perlu dipasang.

1. Salin `.env.example` menjadi `.env`, lalu isi `POSTGRES_PASSWORD` dan `SERVER_DB_PASSWORD`. Bila basis data lokal sudah pernah dibuat, `POSTGRES_PASSWORD` tetap memakai sandi yang lama.
2. Dari folder utama:

   ```sh
   docker compose --env-file .env -f infra/compose.dev.yaml up -d --build
   ```

3. Buka `http://localhost:8080/ready`. Server siap bila jawabannya `"siap":true`.

Ulangi langkah 2 setiap selesai mengambil kode baru; migrasi dijalankan otomatis dan data tidak hilang. Log server dilihat dengan `docker compose --env-file .env -f infra/compose.dev.yaml logs server`.

Perintah lain, dijalankan di PowerShell saat server menyala:

```sh
docker compose --env-file .env -f infra/compose.dev.yaml exec server nelayanku buat-admin
docker compose --env-file .env -f infra/compose.dev.yaml exec server nelayanku seed
docker compose --env-file .env -f infra/compose.dev.yaml down
```

`down` mematikan semuanya tanpa menghapus data. Jangan menambahkan `-v`, karena itu menghapus seluruh isi basis data.

HP fisik: sambungkan lewat USB, jalankan `adb reverse tcp:8080 tcp:8080`, lalu pakai alamat `http://localhost:8080`.

Akun demo ditambahkan setelah tersedia.
