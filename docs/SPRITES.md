# SPRITES.md — real Pokémon Auto Chess art for the Godot port

Source: `/workspace/pac-source/app/public/src/assets/pokemons/<index>.png/.json` are TexturePacker atlases (frame names like `Normal/Idle/Anim/<dir>/<frame>`). I already cropped one **idle frame** per unit (direction 0 = facing down, frame 0000) onto its original untrimmed canvas, so the pixel art is unchanged and all frames are centered the same way the game centers them.

## Files (all in `res://assets/pokemon/`, RGBA PNG, original pixels)

Sizes (px, w×h): pikachu 40×56, bulbasaur 32×40, charmander 32×40, squirtle 32×32, egg 24×32, nest (Bug Nest) 32×32, geodude 32×24, abra 24×48, machop 24×40, gastly 48×56, eevee 24×32, magikarp 32×32. Every unit has `<id>_shadow.png` of the same size, except nest.

Convention: file = `res://assets/pokemon/<unit_id>.png`; shadow = `<unit_id>_shadow.png` (optional, may be missing → fall back to the current placeholder circle).
Also in `res://assets/ui/`: `board_cell.png` (64×32 sheet, 2 frames of 32×32), `board_cell_0.png` (normal drop-marker, blue-grey), `board_cell_1.png` (white hover highlight), `background_applewoods.png` (384×288 map preview, optional backdrop).

## How the original draws them
- Sprite is centered (origin 0.5, 0.5) on the cell center, **scale 2** (e.g. Pikachu 40×56 → 80×112 px on screen), nearest-neighbour filtering.
- Shadow sprite (same frame size, scale 2) is drawn **under** the unit, offset **+5 px y**.

## What to change (don't touch tests' expectations)
1. Keep `UnitData` as is (ids already match filenames). Optionally add a helper `sprite_path()` returning `res://assets/pokemon/%s.png` — no constructor signature changes.
2. In `unit_view.gd`, replace the circle with the texture: `texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST`; draw shadow then sprite via `draw_texture_rect(tex, Rect2(center - size, size*2), false)` where `size = tex.get_size()` and `center = Vector2(37.5, 37.5)` (the unit node is 75×75; cell center is its middle). Cache textures in a static Dictionary. If a file is missing, fall back to the existing circle.
3. Keep the name label and ★ stars (small, bottom/top of the cell); dragged state can brighten via `modulate`.
4. Pixel art must stay crisp: also set `rendering/textures/canvas_textures/default_texture_filter=0` (Nearest) in project.godot.
5. Imports: textures need importing once — run `/workspace/tools/godot --headless --path /workspace/pac-port/godot --import` (works; tested on a copy). Tests run headless, so loading must not crash if import data is absent: use `load()` guarded by `ResourceLoader.exists()`, else fall back.
6. Don't change `board_model.gd` logic; all 62 tests must still pass:
   `/workspace/tools/godot --headless --path /workspace/pac-port/godot --script res://tests/test_board.gd`
7. Optional: use `board_cell_0/1.png` (2×) for drag markers/hover.

Screenshots after your change: `/workspace/pac-port/tools/run_shots.sh sprites` → `/workspace/pac-port/shots/sprites_*.png`.
