# NelayanKU

Aplikasi manajemen operasional kapal penangkap ikan untuk nelayan, pengelola kapal, dan admin.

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
