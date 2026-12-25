#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
archive=CH-2.52-fonte.zip
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
echo 'Preparando CH 2.52'
unzip -q "$archive" -d "$work"
test "$(cat "$work/.build_version")" = 2.52
if [[ -z "${CH_CAMPAIGN:-}" ]]; then
  export CH_CAMPAIGN="$work/GH"
  if [[ -d GH && ! -f CH-01-05.zip && ! -f CH-01-05.zip.001 ]]; then
    export CH_CAMPAIGN="$PWD/GH"
  else
    python3 - "$work" <<'PY'
from pathlib import Path
import zipfile,sys,shutil
work=Path(sys.argv[1])
expected={str(Path('GH')/line.split('  ',1)[1]) for line in (work/'campaign.sha256').read_text().splitlines()}
seen=set()
for name in ('CH-01-05.zip','CH-06-11.zip'):
    src=Path(name)
    if not src.is_file():
        parts=sorted(Path('.').glob(name+'.[0-9][0-9][0-9]'))
        if not parts:sys.exit('Falta '+name+' ou suas partes')
        src=work/name
        with src.open('wb') as output:
            for i,part in enumerate(parts,1):
                if part.name!=name+'.%03d'%i:sys.exit('Falta '+name+'.%03d'%i)
                with part.open('rb') as f:shutil.copyfileobj(f,output)
    if not zipfile.is_zipfile(src):sys.exit('Arquivo incompleto: '+name)
    with zipfile.ZipFile(src) as z:
        for entry in z.infolist():
            if entry.is_dir():continue
            n=entry.filename
            if n not in expected or n in seen or entry.file_size>128*1024*1024:sys.exit('Entrada inesperada: '+n)
            seen.add(n)
            dest=work/n
            dest.parent.mkdir(exist_ok=True,parents=True)
            with z.open(entry) as f,dest.open('xb') as dst:shutil.copyfileobj(f,dst)
if expected-seen:sys.exit('Falta '+min(expected-seen))
PY
  fi
fi
python3 "$work/campaign.py" "$CH_CAMPAIGN"
if [[ "${1:-}" == "--check" ]]; then exit 0; fi
bash "$work/build_pkg.sh"
test -s "$work/hero_v2.52.pkg"
cp "$work/hero_v2.52.pkg" ./hero.pkg
