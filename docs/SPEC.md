# Port brief: Pokémon Auto Chess — board & unit placement → Godot 4

Source: https://github.com/keldaanCommunity/pokemonAutoChess (TypeScript + Phaser client, Colyseus server, GPL-3.0), v7.0.1, commit ccfb377. Rebuild **only** the player's board and the unit-placement / selling interactions as a **single-player, client-only** Godot 4.7 project (GDScript). No networking, no shop, no combat, no Pokémon art: units are placeholder shapes.

## 1. Board model (rules source of truth)

- Grid: **8 columns** (`x = 0..7`). The player owns 4 rows: **y = 0 is the bench**, **y = 1, 2, 3 are the battle rows** (front row = y 3, next to the opponent's half). (Original constants: `BOARD_WIDTH = 8`, `BOARD_SIDE_HEIGHT = 4 // 0 = bench`.)
- Positions are stored **per unit** (`positionX`, `positionY`), not in a 2D array. "Cell (x, y) is empty" = no unit has those coordinates. A cell holds at most one unit.
- Bench = 8 slots. Bench rearrangement is always allowed.
- **Team size** = number of units with `y != 0` that *count for team size*. **Max team size = player level** (player starts at level 2; max level 9; so 2..9). Some units don't count for team size (original: inanimate units, Gold Bow holders).
- Per-unit flags to model: `can_be_placed` (false only for Eggs: can't go on battle rows), `can_be_benched` (false for the Bug Nest: can't go on bench), `counts_for_team_size` (default true), `can_be_sold` (default true), `sell_price` (see §5).
- Game **phase**: `PICK` (planning) or `FIGHT`. Moves that involve a battle row are only allowed in `PICK`.

## 2. Placement rules (exact original logic)

Every drop is: dragged unit `U` from `(ox, oy)` onto cell `(x, y)`. `T` = unit currently on `(x, y)`, if any.
If `(x, y) == (ox, oy)` nothing happens (the client doesn't even send it). Out-of-bounds (`x<0 or x>=8 or y<0 or y>=4`) is rejected.

Let `dropOnBench = (y == 0)`, `dropFromBench = (oy == 0)`, `boardFull = teamSize >= level`, `empty = T is null`.

1. **Bench → bench** (any phase): allowed → **swap** `U` and `T` (or just move if empty).
2. Otherwise, if phase != `PICK`: **rejected**.
3. **Board → bench** (`dropOnBench`, from a battle row, PICK): allowed if `U.can_be_benched` AND (`T` is null OR `T.can_be_placed`) AND NOT (`boardFull` AND `T` exists AND `U.counts_for_team_size == false`) → **swap**.
4. **Anything → battle row** (PICK): allowed if `U.can_be_placed` AND (`T` is null OR `T.can_be_benched`)
   AND NOT (`dropFromBench` AND `empty` AND `boardFull` AND `U.counts_for_team_size`)
   AND NOT (`dropFromBench` AND `boardFull` AND `T != null` AND `T.counts_for_team_size == false`) → **swap**.
   In plain words: rearranging units already on the board is never blocked by the team-size limit; only bringing a *counting* unit **from the bench onto an empty battle cell** when the board is full is blocked, plus the swap of a bench unit with a non-counting board unit on a full board.
5. **Swap** = both units move: `U` → `(x, y)`, `T` → `(ox, oy)`.
6. **Rejected** drop: `U` snaps back to `(ox, oy)`; state unchanged.

Out of scope (original special cases, skip): Ditto cloning, Meltan+Melmetal merge, special game rules (CROWDED = level+3, FREE_MARKET), items, evolutions, hotkeys, flower pots / berry trees / trading platform.

## 3. Selling

- While dragging a sellable unit, a **sell zone** appears above the board. Dropping the unit on it sells it: remove unit, `gold += sell_price`.
- Cannot sell a unit that is on a battle row while phase == `FIGHT`; bench units can always be sold. Units with `can_be_sold == false` can't be sold (no sell zone shown for them).
- Sell price (generic rule): 1★ = cost of rarity; 2★/3★ = `ceil(cost * 3^(stars-1) * 0.75)`. Rarity cost: Common 1, Uncommon 2, Rare 3, Epic 4, Ultra 5. Examples (1★/2★/3★): Common 1/3/7, Rare 3/7/21, Ultra 5/12/34.

## 4. Visual layout & interaction (Phaser client)

- Cell pitch **96 px**. World size 1950×1000. Cell-center for bench: `(672 + 96x, 808)`; for battle row y≥1: `(672 + 96x, 808 − 96(y+1) + 48)`. So the **bench sits 144 px (1.5 cells) below battle row y=1**; battle rows are 96 px apart. Cells are 75×75 visual squares inside 96×96 hit areas.
- Sell zone: 768×240 px rectangle centered at about `(1008, 256)`, i.e. top-center above the board; fill `#61738A` at 0.8 alpha, hover `#6B8BB2`; text "Drop here to sell for N gold".
- During a drag, each valid drop cell shows a translucent cell marker (frame 0 = blue-grey `#5B697F` 50%); the cell under the pointer highlights white. Battle-row markers are hidden during FIGHT. The dragged unit is drawn on top.
- Releasing outside any drop zone returns the unit to its original cell.
- Use a Godot viewport of **1920×1080** with `canvas_items` stretch, and shift the original world coords by a constant offset, or just use a layout relative to the viewport center; keep the 96 px pitch and the 144 px bench gap.

## 5. Godot project layout (required)

```
/workspace/pac-port/godot/
  project.godot
  scenes/main.tscn            # board view + bench + sell zone + debug HUD (level, phase, gold, team size)
  scenes/unit.tscn            # placeholder unit: ColorRect/circle + name label + star count
  scripts/board_model.gd      # pure logic: grid state, placement validation (§2), swap, team size, sell
  scripts/unit_data.gd        # Resource/RefCounted: id, name, rarity, stars, flags, position
  scripts/board_view.gd       # rendering + coordinate mapping + drag & drop input
  scripts/unit_view.gd        # placeholder sprite + drag visuals
  scripts/sell_zone.gd
  scripts/hud.gd              # level +/-, PICK/FIGHT toggle, gold, "team X / max Y"
  tests/test_board.gd         # SceneTree script runnable with --headless --script
```

Separate logic from view: `board_model.gd` must not depend on nodes, so tests can call it directly, e.g. `model.try_drop(unit_id, x, y) -> bool`, `model.sell(unit_id) -> bool`, `model.team_size()`, `model.max_team_size()`.

## 6. Acceptance criteria (headless-testable)

Run: `/workspace/tools/godot --headless --path /workspace/pac-port/godot --script res://tests/test_board.gd` → prints PASS/FAIL per test, exits 0 only if all pass.

1. Grid is 8×4; bench = y 0; battle rows y 1–3.
2. Level 2: placing 2 bench units on battle rows succeeds; the 3rd bench→empty battle cell is rejected and the unit stays on the bench.
3. Raising level to 3 allows a 3rd unit on the board.
4. With a full board, moving a board unit to another empty board cell, or swapping two board units, succeeds.
5. With a full board, swapping a bench unit with a board unit succeeds (team size unchanged).
6. Bench → bench swap/move works in both PICK and FIGHT.
7. In FIGHT, any move from/to a battle row is rejected.
8. A unit with `can_be_placed = false` can't be dropped on a battle row; a unit with `can_be_benched = false` can't be dropped on the bench (and a board unit can't swap with it onto the bench).
9. Non-counting units don't add to team size; the two "non-counting" edge cases in §2 rules 3–4 behave as written.
10. Dropping on its own cell is a no-op; out-of-bounds is rejected.
11. Sell: bench unit sold in FIGHT succeeds; battle-row unit in FIGHT fails; gold increases by the §3 price; `can_be_sold = false` fails.
12. Cell-center mapping matches §4 (relative spacing: 96 px columns, 96 px between battle rows, 144 px bench gap).
13. Project opens and the main scene runs headless without script errors: `/workspace/tools/godot --headless --path /workspace/pac-port/godot --quit-after 60`.

Manual checks: drag feels like the original (unit follows cursor, markers appear, snap back on invalid drop), sell zone appears only while dragging, HUD shows level / phase / gold / team size.
