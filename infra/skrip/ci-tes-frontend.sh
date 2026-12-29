#!/usr/bin/env bash
# Menjalankan tes semua paket di frontend/. Dijalankan dari folder frontend.
set -euo pipefail

gagal=0
for paket in mobile web packages/*; do
  [ -f "$paket/pubspec.yaml" ] || continue
  if [ -z "$(find "$paket/test" -name '*_test.dart' -print -quit 2> /dev/null)" ]; then
    echo "== $paket: belum ada tes, dilewati"
    continue
  fi
  echo "== $paket"
  if grep -q 'sdk: flutter' "$paket/pubspec.yaml"; then
    (cd "$paket" && flutter test) || gagal=1
  else
    (cd "$paket" && dart test) || gagal=1
  fi
done
exit "$gagal"
