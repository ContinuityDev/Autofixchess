# Background source — MagmaCavern3

Map: **MagmaCavern3** (DungeonPMDO)

Upstream files (pokemonAutoChess @ ccfb377):

- `app/public/src/assets/tilesets/MagmaCavern3/` (`tileset_*.png` + `metadata.json`)
- Preview reference: `app/public/src/assets/maps/MagmaCavern3-preview.png`
- Tilemap built like the live game via `initTilemap("MagmaCavern3")` in `app/core/design.ts`
  (layers at scale 2, nearest filter — see `game-scene.ts` `setMap`)

Regenerate:

```bash
tools/gen_pac_tilemap.sh /path/to/pokemonAutoChess MagmaCavern3 /tmp/MagmaCavern3.tiled.json
python3 tools/render_map_background.py \
  --pac-root /path/to/pokemonAutoChess \
  --map MagmaCavern3 \
  --tilemap /tmp/MagmaCavern3.tiled.json \
  --out godot/assets/backgrounds/magma_cavern3.png
```

Output: `magma_cavern3.png` (2400×1536 = 50×32 tiles × 24px × scale 2).
Placed at viewport (0,0) so Design `arenaRect` [13,2]–[29,18] sits under the 8×6 board
(same origin as Phaser’s tilemap layers).
