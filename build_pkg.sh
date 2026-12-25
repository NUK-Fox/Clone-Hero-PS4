#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
archive=CH-2.50-fonte.zip
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
unzip -q "$archive" -d "$work"
test "$(cat "$work/.build_version")" = 2.50
for file in highways/fox250.png highways/rig.png highways/letters.png highways/menu.png style246.h ps4_main.cpp game.h screens.inc club.h tour.h posters.png stages.png build_pkg.sh; do test -s "$work/$file"; done
if [[ "${1:-}" == "--check" ]]; then exit 0; fi
bash "$work/build_pkg.sh"
test -s "$work/hero_v2.50.pkg"
cp "$work/hero_v2.50.pkg" ./hero.pkg
