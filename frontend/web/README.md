# NelayanKU Web Admin

Web untuk Admin mengelola akun Nelayan dan Pengelola.

| Folder | Isi |
|---|---|
| `lib/app/` | Rute dan akar aplikasi |
| `lib/data/` | Sesi login dan layanan data |
| `lib/fitur/` | Layar: `akun/`, `beranda/` |

Menjalankan dari folder ini:

```
flutter run -d chrome
```

Membangun untuk server, supaya tetap terbuka tanpa internet (TEK-2):

```
flutter build web --no-web-resources-cdn
```

Login masih memakai data tiruan di `lib/data/layanan_sesi_tiruan.dart`.
