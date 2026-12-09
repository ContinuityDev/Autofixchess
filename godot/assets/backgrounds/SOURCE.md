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

## Area backgrounds (area selection round)

Same pipeline as above (`gen_tilemap.mts` in the PAC root, seeded 0xc0ffee, then
`tools/render_map_background.py --scale 2`). All outputs are 2400×1536.

| File | Map | Area synergies (RegionDetails) |
|---|---|---|
| magma_cavern3.png | MagmaCavern3 | FIRE, DRAGON, MONSTER |
| tiny_woods.png | TinyWoods | BUG, BABY, NORMAL |
| amp_plains.png | AmpPlains | ELECTRIC, FIELD, SOUND |
| mt_travail.png | MtTravail | FIGHTING, HUMAN, FOSSIL |
| grass_maze.png | GrassMaze | GRASS, FIELD, NORMAL |
| northwind_field.png | NorthwindField | WATER, FIELD, SOUND |
| barren_valley.png | BarrenValley | ROCK, FIGHTING, GHOST |
| crystal_cave1.png | CrystalCave1 | PSYCHIC, SOUND, FAIRY |

`previews/<snake_id>.png` (384×288) are the upstream `app/public/src/assets/maps/<Map>-preview.png`
files, copied unchanged (same source as `assets/ui/background_applewoods.png`).
