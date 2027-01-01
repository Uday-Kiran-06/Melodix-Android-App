#!/usr/bin/env bash
# Builds melodix-addon-only.tar.gz and .zip: the add-on without the owner dashboard or the usage dashboard.
#   bash services/lossless-addon/vps/pack-addon-only.sh [output directory]
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$(dirname "$HERE")"
OUT="${1:-$PWD}"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$OUT" "$STAGE/melodix-addon"
cp "$SRC"/server.mjs "$SRC"/worker.mjs "$SRC"/cache.mjs "$SRC"/pool.mjs "$SRC"/auth.mjs "$SRC"/security.mjs "$SRC"/attestation.mjs "$STAGE/melodix-addon/"
cp "$HERE"/install.sh "$STAGE/melodix-addon/"
cp "$HERE"/melodix-addon-only.env "$STAGE/melodix-addon/melodix-addon.env"
cp "$HERE"/README-addon-only.md "$STAGE/melodix-addon/README.md"
# Tells the installer this is the add-on alone.
printf 'add-on only: no owner dashboard, no usage dashboard\n' > "$STAGE/melodix-addon/ADDON_ONLY"
tar -czf "$OUT/melodix-addon-only.tar.gz" -C "$STAGE" melodix-addon
echo "$OUT/melodix-addon-only.tar.gz"
python3 - "$STAGE" "$OUT" <<'PYZIP'
import pathlib,sys,zipfile,hashlib
stage,out=map(pathlib.Path,sys.argv[1:])
archive=out/'melodix-addon-only.zip'
with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED) as z:
 for f in sorted((stage/'melodix-addon').rglob('*')):
  if f.is_file(): z.write(f,f.relative_to(stage))
(out/'melodix-addon-only.zip.sha256').write_text(hashlib.sha256(archive.read_bytes()).hexdigest()+'  '+archive.name+'\n')
print(archive)
PYZIP
