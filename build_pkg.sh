#!/usr/bin/env bash
# Adaptador para o fluxo Compilar CH para PS4. O projeto completo fica no ZIP.
set -euo pipefail
cd "$(dirname "$0")"
archive=CH-2.41-fonte.zip
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
unzip -q "$archive" -d "$work"
test "$(cat "$work/.build_version")" = 2.41
for file in ps4_main.cpp game.h screens.inc club.h tour.h posters.png stages.png build_pkg.sh; do
  test -s "$work/$file"
done
echo "Clone Hero PS4 2.41 - arquivos conferidos"
if [[ "${1:-}" == "--check" ]]; then exit 0; fi
bash "$work/build_pkg.sh"
test -s "$work/hero_v2.41.pkg"
cp "$work/hero_v2.41.pkg" ./hero.pkg
