# NelayanKU Mobile

Aplikasi Android untuk Nelayan dan Pengelola.

| Folder | Isi |
|---|---|
| `lib/app/` | Rute, tema, pemilihan tampilan per peran |
| `lib/data/` | Basis data lokal, antrean sinkron, repositori |
| `lib/fitur/` | Layar per peran: `nelayan/`, `pengelola/`, `akun/` |

## Menjalankan dan membangun

Tanpa `--flavor`, yang dipakai adalah `dev`. Build rilis wajib memakai `--flavor prod` atau `--flavor staging`, karena tanpa flavor hasilnya `dev` yang mengizinkan HTTP. Tiap flavor terpasang sebagai aplikasi terpisah di HP.

| Flavor | `applicationId` | Nama di HP | Alamat server |
|---|---|---|---|
| `dev` | `id.goldenfish.nelayanku.dev` | NelayanKU Dev | http atau https |
| `demo` | `id.goldenfish.nelayanku.demo` | NelayanKU Demo | http atau https |
| `staging` | `id.goldenfish.nelayanku.staging` | NelayanKU Staging | https saja |
| `prod` | `id.goldenfish.nelayanku` | NelayanKU | https saja |

```sh
flutter run --flavor dev --dart-define=ALAMAT_SERVER=http://10.0.2.2:8080
flutter build apk --debug --flavor demo --dart-define=ALAMAT_SERVER=http://server-demo.example:8080
flutter build apk --release --flavor staging --dart-define=ALAMAT_SERVER=https://staging.example
flutter build apk --release --flavor prod --dart-define=ALAMAT_SERVER=https://server.example
```

- `10.0.2.2` adalah alamat laptop dari emulator Android.
- Tulis `ALAMAT_SERVER` tanpa `/api/v1`, query, atau fragment. Pemeriksaannya di `lib/app/alamat_server.dart`.
- Jangan menulis alamat server sungguhan di repo.
- Rilis masih memakai kunci debug, jadi belum bisa dipublikasikan.
