# Combat source references — Pokémon Auto Chess (commit ccfb377, /workspace/pac-source/app)

## Simulation / board
- `core/simulation.ts` L97–105 fields; `board = new Board(BOARD_HEIGHT=6, BOARD_WIDTH=8)` (`config/game/board.ts` L1–2).
- L207–231: **placement**: blue unit `(x, y_player − 1)` (rows 0–2); red unit `(x, 5 − (y_player − 1))` (rows 5–3). So red is mirrored vertically only (x is NOT flipped); front rows are blue row 2 and red row 3. Bench units don't fight.
- L318–351 `addPokemon`: blue faces UPRIGHT, red DOWNLEFT; entity placed on `board.setEntityOnCell`.
- L1515–1556 `update(dt)`: if either team is empty → `onFinish()`; else blue entities then red entities each `pkm.update(dt)`.
- L1653–1668 `onFinish`: blue empty & red non-empty → red wins; red empty & blue non-empty → blue wins; both non-empty (timeout) → no winner (draw).
- `rooms/commands/game-commands.ts` L1186–1225 `OnUpdateCommand`: global phase timer; `simulation.update(deltaTime)` each server tick; L1913–1920 `stopFightingPhase` force-finishes unfinished sims (timeout draw).
- `config/game/stages.ts` L35 `FIGHTING_PHASE_DURATION = 45000` ms. `config/server/network.ts` L12 `MAX_SIMULATION_DELTA_TIME = 50` ms (dt is variable ≤50 ms, ~16.7 ms server step; port uses a fixed tick).
- `core/board.ts` L18–108 Board (cells array, `forEach` scans y outer / x inner), L124–171 `orientation`, L173–184 `getAdjacentCells` (8 neighbours), L186+ `getOuterRangeCells`, L325–332 `getLineEnd`, L334–383 `getCellsBetween` (supercover line), L463–578 `getFlyAwayCell`, L811 `isOnBoard`.

## Entity & stats
- `core/pokemon-entity.ts` L88–230 fields/constructor (initial state MovingState, `resetCooldown(500)`, `oneSecondCooldown = 1000`), L232–256 canMove/canAttack/canCast, L278–291 `isTargettableBy` (enemies only), L326–328 `resetCooldown(base, speed) = round(base / (0.4 + speed*0.007))`, L485–503 state switches, L515–543 `addPP` (clamped to `[0, 2*maxPP−1]`), L748–770 `addAttack`, L942–951 `moveTo`, L963–988 `onAttack` (**+5 PP per attack**, `PP_ON_ATTACK`).
- `config/game/battle.ts` L1–10: `PP_ON_ATTACK = 5`, `ARMOR_FACTOR = 0.05`, `DEFAULT_SPEED = 50`, `DEFAULT_CRIT_CHANCE = 10` (%), `DEFAULT_CRIT_POWER = 2`, `BASE_PROJECTILE_SPEED = 4`.
- `models/precomputed/pokemons-data.csv` + `models/colyseus-models/pokemon.ts` (class per unit, e.g. Pikachu L3385, Bulbasaur L3447, Gastly L1925, Abra L2003, Egg L372, BugNest ~L21465): HP/ATK/SPE/DEF/SPEDEF/range/maxPP/skill.

## State machine
- `core/idle-state.ts` L11–83 (inanimate / frozen units; Bug Nest is INANIMATE → idle, never moves/attacks).
- `core/moving-state.ts` L19–70 update: every `round(500 / getMoveSpeed)` ms: cast if `pp>=maxPP && requiresTarget===false`; else if enemy at range → attacking state; else move one step toward nearest enemy "at sight"; L72–153 `move` (A* via `utils/pathfind.ts` L1–140, 8-neighbour, diagonal √2, units block except goal; goal = free ring cell at distance `range` around target with shortest path; first step taken). `core/move-speed.ts` L5–12: `0.5 + speed/100` cells per 500 ms-unit.
- `core/attacking-state.ts` L17–113: when cooldown ≤ 0 → `resetCooldown(1000, speed)`; keep previous target if still within range, else nearest at range; none at range → moving state; if `pp >= maxPP && canCast` → cast ability (no basic attack this cycle); else schedule `AttackCommand(delayBeforeShoot + travelTime)`. L115–123 onEnter sets `cooldown = 0`.
- `core/attack-timings.ts` L7–36: `attackDuration = 1000/(0.4+speed*0.007)`; `delayBeforeShoot = min(attackDuration/2, attackDuration*d/t)` (d,t from `types/delays.json`); `travelTime = chebyshev_dist*1000 / (4*(1+speed/100))`.
- `core/simulation-command.ts` L1–56: delayed commands (`delay -= dt; if delay < 0 execute`), `AttackCommand` → `state.attack`.
- `core/pokemon-state.ts` L1142–1252 targeting: `getTargetsAtRange` (square of Chebyshev radius `range`), `getNearestTargetAtRange` (Chebyshev, ties random), `getNearestTargetAtSight` (Manhattan, ties random). L901–987 per-tick update: commands, statuses, **+10 PP every 1000 ms** (`updateEachSecond` L989–993).

## Damage
- `core/pokemon-state.ts` L39–283 `attack`: physical damage = ATK; crit chance `critChance/100` → ×critPower(2); dodge 0 by default; target `handleDamage`.
- L423–800 `handleDamage`: `reduced = damage / (1 + 0.05 * DEF)` (physical) or `/ (1 + 0.05 * SPEDEF)` (special); true = no reduction; `ceil`, min 1; shield first; **target gains `ceil(residualDamage/10)` PP** (L733 `shouldTargetGainMana`; L569–573 reduction formulas); L824–885 `triggerDeath` removes unit from board.
- `core/pokemon-entity.ts` L354–470 `handleSpecialDamage`: `damage*(1+ap/100)` (ap = 0 here), crit only if ABILITY_CRIT effect (none) → no ability crits.
- `core/pokemon-state.ts` L285–372 `handleHeal` (heal capped at missing HP).

## Abilities (`core/abilities/`; common prologue `ability-strategy.ts` L5–35: `pp = max(0, pp − maxPP)`, `ult count++`; cast gate `cast.ts`)
- mega-drain.ts, blast-burn.ts, hydro-pump.ts (+ `effectInLine` board.ts L1009–1025), nuzzle.ts, teleport.ts, guillotine.ts, rock-slide.ts, nightmare.ts, splash.ts, happy-hour.ts, swarm.ts (Bug Nest; skipped).
- Status values: `config/game/statuses.ts` L18 FATIGUE 50 % PP-gain reduction, L22 PARALYSIS 50 % speed reduction.

## Sprites / animations
- `public/src/game/components/pokemon-animations.ts` (per-unit attack/ability animation names), `public/src/game/animation-manager.ts` L29 `FPS_POKEMON_ANIMS = 36`, `public/src/assets/pokemons/durations.json` (frame durations in 1/36 s ticks). Blue faces "up" (dir 4), red "down" (dir 0).
