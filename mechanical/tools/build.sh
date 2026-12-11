#!/usr/bin/env bash
# Export printable STLs and an assembly render from the OpenSCAD source.
# Usage: bash mechanical/tools/build.sh [out_dir]   (default: mechanical/out)
# Fails if any assert() in the model fails.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
src="$here/source/collar_enclosure.scad"
out="${1:-$here/out}"
mkdir -p "$out"

for part in base lid boot; do
  echo "== $part"
  openscad --hardwarnings -q -D "part=\"$part\"" -o "$out/collar_$part.stl" "$src"
done

echo "== assembly render"
openscad --hardwarnings -D 'part="assembly"' --imgsize=1200,900 \
  --camera=0,0,0,60,0,200,0 --viewall --autocenter --colorscheme=Tomorrow \
  -o "$out/collar_assembly.png" "$src" 2>&1 | grep ECHO || true

ls -l "$out"
