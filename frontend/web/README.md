# NelayanKU Web Admin

Web untuk Admin mengelola akun Nelayan dan Pengelola.

| Folder | Isi |
|---|---|
| `lib/app/` | Rute, menu samping, dan bar atas |
| `lib/data/` | Sesi login, akun, dan layanan data |
| `lib/fitur/` | Layar: `akun/`, `beranda/`, `tentang/` |

Menjalankan dari folder ini:

```
flutter run -d chrome
```

Membangun untuk server, supaya tetap terbuka tanpa internet (TEK-2):

```
flutter build web --no-web-resources-cdn
```

Di build rilis, login selalu memakai server. Saat pengembangan bawaannya data
tiruan di `lib/data/layanan_*_tiruan.dart`. Untuk memakai server:

```
flutter run -d chrome --dart-define=PAKAI_SERVER=true
```

Data akun belum tersambung ke server, jadi di build rilis belum tersedia.
