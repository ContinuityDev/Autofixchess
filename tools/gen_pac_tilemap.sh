#!/bin/bash
# Generate DesignTiled JSON for a PAC dungeon map via initTilemap.
# Usage: tools/gen_pac_tilemap.sh <pac-root> <MapName> <out.json>
set -euo pipefail
PAC_ROOT=${1:?pac-root}
MAP=${2:-MagmaCavern3}
OUT=${3:-/tmp/${MAP}.tiled.json}
mkdir -p "$PAC_ROOT/app/public/dist/client/assets"
ln -sfn ../../../src/assets/tilesets "$PAC_ROOT/app/public/dist/client/assets/tilesets"
SCRIPT=$(mktemp /tmp/gen_pac_tilemap.XXXXXX.mts)
cat > "$SCRIPT" <<'EOF'
import { writeFileSync } from "fs"
import { initTilemap } from "./app/core/design.ts"
let seed = 0xc0ffee
Math.random = () => {
  seed = (seed * 1664525 + 1013904223) >>> 0
  return seed / 0x100000000
}
const mapName = process.argv[2]
const out = process.argv[3]
const tilemap = initTilemap(mapName as any)
writeFileSync(out, JSON.stringify(tilemap))
console.log(`Wrote ${out} layers=${tilemap.layers.length} size=${tilemap.width}x${tilemap.height}`)
EOF
(cd "$PAC_ROOT" && npx --yes tsx "$SCRIPT" "$MAP" "$OUT")
rm -f "$SCRIPT"
