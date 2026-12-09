# Brief: add auto-battle combat to the Godot 4 Pokémon Auto Chess port

Project: `/workspace/pac-port/godot` (GDScript, 62 passing tests; `BoardModel` API must not change). Port the original simulation faithfully for the scope below only: single player, no items/synergies/weather/networking. Source notes: `COMBAT_NOTES.md`.

## 1. New files
- `scripts/combat_data.gd` – `class_name CombatData`: const stat table (§4), enemy roster (§6), constants.
- `scripts/combat_entity.gd` – `class_name CombatEntity` (RefCounted): runtime fields (id, species, team, x, y, hp, max_hp, pp, max_pp, atk, def, spe_def, range, speed, cooldown, one_sec, state, target_id, status timers, `commands`).
- `scripts/combat_model.gd` – `class_name CombatModel`: pure logic, no Nodes, deterministic.
- `scripts/combat_view.gd` – `class_name CombatView` (Control): draws 8×6 grid, units (sprites), HP/PP bars, floating damage, result banner.
- `tests/test_combat.gd` – new headless tests (own runner; exit 1 on failure). Existing `tests/test_board.gd` unchanged.
- Edit minimally: `main.gd`, `board_view.gd`, `main.tscn`/`hud.gd` only as needed.

## 2. Required API (names are fixed; the screenshot driver calls them)
`CombatModel`: `_init(seed: int = 1, crit_enabled := true)`; `setup(player_units: Array[UnitData], enemy_defs: Array) -> void`; `step(dt_ms: int = 20) -> void`; `run_until_finished(max_ms := 45000) -> String`; vars `time_ms: int`, `finished: bool`, `result: String` ("" / "WIN" / "LOSS" / "DRAW"), `entities: Array[CombatEntity]`, `events: Array[Dictionary]` (`{t, type: "attack|damage|cast|move|death|heal", src, dst, amount, ...}`); `entity_at(x,row)`; `alive(team) -> Array`.
`Main` (root, main.gd): `start_fight() -> void` (called when phase toggles to FIGHT; also keep `_on_phase_changed` toggle working), `end_fight() -> void` (back to PICK, board/units/HP untouched), `advance_fight(ms: int) -> void` (steps the model synchronously + redraws; used for deterministic screenshots), `is_fight_running() -> bool`, vars `combat: CombatModel`, `combat_view: CombatView`, `hud`, `board`.
`BoardView`: `spawn_demo_unit(species_id: String) -> String` (first free bench slot, returns unit id or ""), `place_unit(unit_id: String, x: int, y: int) -> bool` (= `model.try_drop` + `refresh()`).
Realtime: `_process` accumulates `delta` and calls `step(20)`.

## 3. Grid & mirroring (from `simulation.ts` L207–231)
Combined grid: 8 columns × 6 rows, row 0 = bottom. Player unit at board `(x, y)`, y∈1..3 → `(x, y−1)`. Enemy unit defined in the same player-style coordinates `(x, y)` → `(x, 5 − (y − 1))`, i.e. mirrored vertically only (x kept). Player front row is 2, enemy front row is 3. Bench units don't fight. Screen centre: `Vector2(672 + 96·x, 664 − 96·row)` (rows 0–2 coincide with current battle rows y=1..3; rows 3–5 extend upward). Player units face up, enemies down. While fighting, `BoardView` hides battle-row unit nodes and blocks dragging them (bench drag/sell still work); `CombatView` is shown.

## 4. Stats (source: `pokemons-data.csv`, base form, ★ = unit's own base star; use these only, no star scaling)
| id | ★ | HP | ATK | SPE | DEF | SPEDEF | RNG | maxPP | ability | atk anim d/t |
|---|---|---|---|---|---|---|---|---|---|---|
| pikachu | 2 | 120 | 8 | 54 | 4 | 6 | 1 | 100 | NUZZLE | 7/21 |
| bulbasaur | 1 | 85 | 5 | 51 | 4 | 5 | 1 | 100 | MEGA_DRAIN | 14/28 |
| charmander | 1 | 60 | 4 | 57 | 3 | 3 | 1 | 100 | BLAST_BURN | 10/28 |
| squirtle | 1 | 60 | 5 | 50 | 2 | 2 | 3 | 100 | HYDRO_PUMP | 12/26 |
| geodude | 1 | 70 | 4 | 39 | 4 | 4 | 1 | 100 | ROCK_SLIDE | 8/22 |
| abra | 1 | 90 | 4 | 63 | 4 | 8 | 4 | 50 | TELEPORT | 17/28 |
| machop | 1 | 70 | 6 | 43 | 6 | 6 | 1 | 100 | GUILLOTINE | 14/28 |
| gastly | 1 | 90 | 12 | 60 | 6 | 6 | 2 | 90 | NIGHTMARE | 12/28 |
| eevee | 1 | 60 | 5 | 43 | 5 | 3 | 1 | 100 | HAPPY_HOUR | 8/30 |
| magikarp | 1 | 30 | 1 | 51 | 2 | 2 | 1 | 50 | SPLASH | 14/30 |
| egg | 1 | 30 | 1 | 41 | 2 | 2 | 1 | 0 | – | – |
| nest | 1 | 100 | 0 | 0 | 5 | 5 | 1 | 80 | (SWARM skipped) | – |
Egg never enters combat (can't be placed). Nest = immobile, never attacks, no ability, never moves or casts; it is a damage sponge and **does not count** for a side being alive (a side loses when it has no non-nest units). Unknown ids: skip. Defaults: crit chance 10 %, crit power ×2, dodge 0, AP 0. UnitData.stars is ignored for combat.

## 5. Rules (exact)
**Tick**: fixed `dt = 20 ms`. Per tick: `if either side has no living (non-nest) units → finish`; else for each entity (player units in insertion order, then enemies): run `update`. Timeout at `time_ms >= 45000` → DRAW. Winner: enemies all dead → WIN; players all dead → LOSS.
**Entity.update(dt)**: (1) delayed commands: `delay -= dt; if delay < 0: execute`. (2) `one_sec`: if `<= 0` → `add_pp(10)`, `one_sec = 1000` else `one_sec = max(0, one_sec − dt)`. (3) state update. (4) status timers `-= dt` (paralysis, fatigue), clear at ≤ 0.
**Start**: state MOVING, `cooldown = round(500 / (0.4 + speed·0.007))`, `one_sec = 1000`, pp 0. Entering MOVING or ATTACKING sets `cooldown = 0`.
**eff_speed** = speed × 0.5 if paralysed else speed.
**MOVING**: if `cooldown <= 0`: `cooldown = round(500 / (0.5 + eff_speed/100))`; then (a) if `pp >= max_pp` and ability needs no target (TELEPORT, NIGHTMARE, HAPPY_HOUR, SPLASH) → cast; (b) elif an enemy is at range → ATTACKING; (c) else target = nearest enemy by Manhattan distance (ties: first in scan order y asc, x asc) and move one step along A* path (8-neighbour, diagonal cost √2, heuristic Chebyshev, all entities block except the goal cell) to the free cell at Chebyshev distance exactly `range` around the target with the shortest path (ties: first in scan order). Else `cooldown = max(0, cooldown − dt)`.
**ATTACKING**: if `cooldown <= 0`: `cooldown = round(1000 / (0.4 + eff_speed·0.007))`; keep previous target if alive and within Chebyshev `range`, else nearest enemy at range (Chebyshev; ties: scan order); none → MOVING; else if `pp >= max_pp and can_cast` → cast ability (no attack this cycle); else basic attack: schedule command with `delay = min(dur/2, dur·d/t) + dist·1000 / (4·(1 + eff_speed/100))` where `dur = 1000/(0.4+eff_speed·0.007)`, `dist` Chebyshev. Else `cooldown = max(0, cooldown − dt)`.
**Basic attack execution** (if attacker alive and target alive): `dmg = atk`; if crit (seeded RNG `< 0.10`) `dmg ×= 2`; `dmg = round(dmg)`; physical hit; then attacker `add_pp(5)`.
**Damage**: physical `ceil(dmg / (1 + 0.05·def))`, special `ceil(dmg / (1 + 0.05·spe_def))`, minimum 1; `hp -= min(hp, x)`; target `add_pp(ceil(x / 10))` (x = reduced damage); `hp <= 0` → death (remove from grid immediately, emit event).
**PP**: `add_pp(v)`: if fatigued and v > 0, `v = round(v/2)`; `pp = clamp(pp + v, 0, 2·max_pp − 1)`. Casting: `pp = max(0, pp − max_pp)`. `max_pp = 0` units never cast.
**Heal**: `hp = min(max_hp, hp + n)`.

## 6. Abilities (1★ numbers, all damage special, no crit, targets = enemies only)
- **NUZZLE (pikachu, ★2 value)**: target takes 50 special; paralysed 3000 ms. (Original also jumps to the farthest enemy — skipped.)
- **MEGA_DRAIN (bulbasaur)**: 15 special to every enemy in the 8 adjacent cells; heal self `ceil(0.5 × total damage dealt)`.
- **BLAST_BURN (charmander)**: 30 special to all adjacent enemies.
- **HYDRO_PUMP (squirtle)**: 20 special to all enemies on the supercover line from caster through target extended to the board edge (`line_end = round(origin + 12·(cosθ, sinθ))`, then Red-Blob supercover cells).
- **ROCK_SLIDE (geodude)**: 30 special to target.
- **TELEPORT (abra, needs no target)**: move to the free cell with the largest minimal Chebyshev distance to enemies among cells that still have an enemy within `range` (ties: scan order); its next basic attack additionally deals 15 special to its target; cannot cast again until that attack lands. `cooldown = 100`. (Simplified from `getFlyAwayCell`.)
- **GUILLOTINE (machop)**: `3 × atk` = 18 special to target; if it kills, machop `add_pp(0.5·max_pp)`.
- **NIGHTMARE (gastly, needs no target)**: all enemies: if paralysed or fatigued → 25 special; then all enemies get fatigue 2000 ms (PP gains halved).
- **HAPPY_HOUR (eevee, no target)**: all allies (incl. self) `atk += 2` permanently for the fight.
- **SPLASH (magikarp)**: does nothing (but consumes PP, as in the original).
Each cast emits a `cast` event.

## 7. Enemy roster (fixed; take the first N where N = player's battle-row unit count, min 1; coordinates player-style (x,y))
`geodude (3,3)`, `machop (4,3)`, `gastly (3,1)`, `eevee (2,3)`, `magikarp (5,3)`, `squirtle (2,2)`, `abra (4,1)`, `charmander (1,3)`, `bulbasaur (6,3)`.

## 8. View
Sprites `res://assets/pokemon/<id>.png` (scale 2, nearest, shadow `+5 px` y). Enemies get a red ring/label (sprite untinted). HP bar (green) + PP bar (blue) under each unit, optional floating damage numbers, banner "VICTORY / DEFEAT / DRAW" on finish plus a "Return" button calling `end_fight()` (HUD toggle also returns). Optional animation frames: `res://assets/pokemon/anim/<id>/{walk,attack,ability}_{up,down}_<n>.png` + `anim.json` (per-frame ms); fall back to the idle PNG. Move tween = move cooldown.

## 9. Acceptance (tests/test_combat.gd; run `/workspace/tools/godot --headless --path /workspace/pac-port/godot --script res://tests/test_combat.gd`, exit 0 only if all pass; test_board.gd still 62/62)
1. Mirroring: player (2,3)→row 2; enemy (2,3)→row 3; player (x,1)→row 0; enemy (x,1)→row 5.
2. Basic damage with crit off: pikachu(8) vs geodude(def 4) = 7; bulbasaur(5) vs geodude = 5; squirtle(5) vs charmander(def 3)= 5.
3. Special: rock_slide on bulbasaur (spe_def 5) = ceil(30/1.25) = 24.
4. Timing: attack interval for pikachu = round(1000/(0.4+54·0.007)) = 1285 ms; a melee unit adjacent to an enemy first attacks without moving.
5. PP: +5 per attack, +10 per 1000 ms, +ceil(dmg/10) when hit; cast resets by max_pp; magikarp's SPLASH deals nothing.
6. Same seed ⇒ identical `events` on two runs.
7. Pathing: units never share a cell; melee units close the distance.
8. One test per ability on its numbers (e.g. nuzzle paralysis halves speed, mega_drain heals 50 %, hydro_pump hits the whole line, guillotine kill grants PP).
9. Finish rules: all enemies dead → WIN; all players dead → LOSS; 45 000 ms → DRAW; nest-only side loses.
10. `Main.start_fight()` / `end_fight()` leave `BoardModel` units, positions, gold and level unchanged; `run_until_finished` for pikachu+bulbasaur vs geodude+machop terminates ≤ 45 000 ms.
