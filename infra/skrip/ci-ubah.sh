#!/usr/bin/env bash
# Menulis bagian mana yang perlu diperiksa CI, dibanding commit dasar PR.
# Pakai: ci-ubah.sh <commit dasar>
set -euo pipefail

berkas="$(git diff --name-only "$1...HEAD")"
echo "$berkas" >&2

berubah() { grep -qE "$1" <<< "$berkas"; }

# Perubahan pada CI sendiri memeriksa ulang semua bagian.
ci='^\.github/workflows/ci\.yml$|^infra/skrip/ci-'

tulis() { # nama, berkas penanda, pola
  if [ -f "$2" ] && berubah "$3|$ci"; then
    echo "$1=true"
  else
    echo "$1=false"
  fi
}

# Kasus uji di contracts/ dijalankan oleh tes Go dan Dart.
tulis backend backend/go.mod '^backend/|^contracts/'
tulis frontend frontend/pubspec.yaml '^frontend/|^contracts/'
tulis kontrak contracts/openapi.yaml '^contracts/'
