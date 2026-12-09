# Shop & Economy Feature Spec

## 1. Goal

Add a shop and gold/XP economy to our Godot 4 auto-battler: a 6-card shop with refresh and lock, unit buying to the bench, income after each fight, and buying XP to level up. All numbers live in a new `data/economy.json`; randomness uses a seeded RNG. Existing board, bench, sell zone, HUD and combat behaviour stays; all 62 board tests and 1707 combat checks must still pass.

## 2. Existing code to build on

- `BoardModel`: `level` (2–9), `phase` (`PICK`/`FIGHT`), `gold` (default 0), `units`, `add_unit`, `get_unit_at`, `max_team_size()` (= level), `sell(unit_id)`.
- `UnitData`: `id`, `unit_name`, `rarity`, `stars`, placement flags, `sell_price()`.
- `BoardHUD`: top-left panel with Level/Phase/Gold/Team labels, Level −/+ and "Toggle PICK / FIGHT".
- `Main`: `start_fight()`, `end_fight()` (also the combat Return button); `combat.result` ∈ `WIN`/`LOSS`/`DRAW` and `combat.finished`.
- Viewport 1920×1080; bench row at y ≈ 808, "BENCH" label and hint at y ≈ 875–950.

## 3. Data file: `data/economy.json`

Add `scripts/economy_data.gd` to load and validate it, following `CombatData.load_stats()`. Required contents:

| Key | Value |
|---|---|
| `shop_size` | 6 |
| `refresh_cost` | 1 |
| `starting_gold` | 5 |
| `starting_level` / `max_level` | 2 / 9 |
| `unit_tiers` | pikachu, charmander, squirtle, geodude → Common; machop → Uncommon; bulbasaur, abra → Rare; gastly → Ultra; eevee, magikarp, egg, nest → Special |
| `buy_cost_by_tier` | Common 1, Uncommon 2, Rare 3, Epic 4, Ultra 5 |
| `pool_copies_by_tier` | Common 27, Uncommon 22, Rare 18, Epic 14, Ultra 10 |
| `tier_colors` | Common #A0A0A0, Uncommon #3BC95E, Rare #41BFCC, Epic #927FFF, Ultra #E53B3B |
| `income` | base 5, interest_per_gold 10, max_interest 5, win_bonus 1, max_streak_bonus 5 |
| `xp` | buy_cost 4, buy_amount 4, per_round 2; to_next_level 2→3: 2, 3→4: 6, 4→5: 10, 5→6: 22, 6→7: 34, 7→8: 52, 8→9: 74 |

**Tier odds by level** (Common / Uncommon / Rare / Epic / Ultra):

| Level | C | U | R | E | Ul |
|---|---|---|---|---|---|
| 2 | 1.00 | 0.00 | 0.00 | 0.00 | 0.00 |
| 3 | 0.70 | 0.30 | 0.00 | 0.00 | 0.00 |
| 4 | 0.50 | 0.40 | 0.10 | 0.00 | 0.00 |
| 5 | 0.36 | 0.42 | 0.20 | 0.02 | 0.00 |
| 6 | 0.25 | 0.40 | 0.30 | 0.05 | 0.00 |
| 7 | 0.15 | 0.35 | 0.35 | 0.15 | 0.00 |
| 8 | 0.11 | 0.27 | 0.35 | 0.22 | 0.05 |
| 9 | 0.05 | 0.20 | 0.35 | 0.30 | 0.10 |

## 4. Shop

- **Size:** 6 slots, each holding one offer or empty.
- **Tiers:** as in `unit_tiers` above. No Epic unit exists yet, and Special units (Eevee, Magikarp, Egg, Bug Nest) are never offered.
- **Shared pool:** Each shop-eligible unit starts with `pool_copies_by_tier[tier]` copies (Common 27, Uncommon 22, Rare 18, Ultra 10).
  - An offered unit takes one copy out of the pool; an unsold offer returns it when its slot is replaced. A bought offer stays out (the player owns it).
  - Selling an owned shop-eligible unit returns `3^(stars−1)` copies (1/3/9).
  - The six start-up demo units are not taken from the pool.
- **Rolling one slot:**
  1. Draw `r = rng.randf()` and pick the tier from the level's odds row by cumulative sum (the first tier where `r` ≤ cumulative probability).
  2. If that tier has no copies left, fall back to the next lower tier with copies, then the next higher; if all are empty, the slot stays empty.
  3. Pick uniformly among the tier's remaining copies.
- **Refresh:** costs 1 gold; returns unsold offers to the pool and rerolls all 6 slots. Fails below 1 gold. Does not change the lock.
- **Lock toggle:** free. If locked at round end, the next PICK keeps unsold offers and only refills empty slots; the lock then turns off. If unlocked, all slots reroll.
- **Buying:** Click a shop card.
  - Needs enough gold for the tier cost and a free bench cell (y = 0).
  - Success: subtract the cost, put a new 1-star unit in the left-most free bench cell (unique id: species, or `species#n`), empty the slot.
  - Failure (bench full or not enough gold): nothing changes. No evolution/merging yet.
- **Selling:** Keep the existing sell zone and `UnitData.sell_price()` unchanged. Only add the pool return described above.

## 5. Gold, income and streaks

- **Starting gold:** 5, set by the round controller at game start. Don't change `BoardModel.gold`'s default of 0 (existing tests rely on it).
- **Income** is paid once per completed round, when the player returns from a finished fight to PICK:
  - base 5
  - interest = min(5, floor(gold / 10)), using the gold held at payout time, after the win bonus
  - streak bonus = min(5, streak value), see below
- **Win bonus:** +1 gold when a fight ends in WIN, applied when the result is known. A loss or draw gives no win bonus.
- **Streaks:** `streak_value` = consecutive same non-draw results minus 1 (start 0), with a `streak_type` WIN/LOSS. A repeated result adds 1, a different result resets to 0, a DRAW changes nothing. Examples: W → 0, W W → 1, W W W → 2; then L → 0.

## 6. Experience and levels

- **Buy XP:** Costs 4 gold and gives 4 XP. It fails if gold < 4 or the player is already level 9.
- **Passive XP:** +2 XP per completed round, added at the same time as income.
- **XP needed per level:** see `to_next_level` above.
- Start at level 2, 0 XP; max level 9. Excess XP carries over (multiple level-ups at once). At level 9, XP shows 0.
- Level-ups raise the team size automatically through `BoardModel.max_team_size()`.
- Keep the existing Level −/+ buttons as manual overrides for testing. When they change the level, reset current XP to 0.

## 7. Round flow

1. **Game start:** gold 5, level 2, round 1, PICK. Roll the shop once.
2. **PICK:** buy, refresh, lock, buy XP, move and sell units.
3. **FIGHT:** toggle to FIGHT and run combat. Shop buttons are disabled. Lock can still be toggled.
4. **Result:** when combat finishes, show the existing VICTORY/DEFEAT/DRAW banner, and apply the win bonus and streak update once.
5. **Return to PICK:** if the fight finished, pay income and passive XP, increment the round, and do the automatic shop roll (respecting lock). If the player left before the fight finished, no payout, no round change, no reroll.
   - `test_combat.gd` starts a fight, advances 2 s and calls `end_fight()`, then checks that gold is unchanged. That case counts as leaving early.

## 8. Determinism

- One `RandomNumberGenerator` owned by the shop/economy model, settable seed (default 1); no global `randf()`. Same seed + same actions → same shops. Combat keeps its own RNG.

## 9. UI

- **Shop bar** (`scripts/shop_view.gd`): horizontal bar along the bottom, below the hint (roughly y 955–1070), not overlapping the bench, labels, hint, HUD or result banner.
  - Six cards, each with sprite (`assets/pokemon/<id>.png`, nearest filter), name, gold cost, and a border in the tier colour.
  - Empty slots show an empty card. Unaffordable cards (or bench full) are dimmed; clicking them does nothing.
- **Shop controls**, at the left end of the bar:
  - "Refresh (1)"
  - "Lock" / "Unlock", showing its state
  - "Buy XP (4)"
- **HUD additions:**
  - XP text "XP: cur / needed" and a small XP bar under the Level line. At level 9 show "MAX".
  - "Round: n"
  - Streak text, e.g. "Win streak: 3" (streak_value + 1) or "Loss streak: 2"
- Keep the existing HUD layout and controls, the Magma background and the current board look.

## 10. Suggested code split

`economy_data.gd` (data), `shop_model.gd` (pool, slots, seeded RNG, refresh/lock/buy), `economy_model.gd` (income, streaks, XP), `shop_view.gd` (shop bar). Wire them into `main.gd`/`hud.gd` without changing the public APIs the screenshot drivers use (`Main.start_fight/end_fight/advance_fight/is_fight_running`, `BoardView.spawn_demo_unit/place_unit`).

## 11. Tests: `tests/test_shop.gd`

Headless `SceneTree` script in the same style as `test_board.gd`, printing PASS/FAIL per check and a final count. Cases:

1. Data loads; shop size 6, refresh cost 1, buy costs 1/2/3/4/5.
2. New game: gold 5, level 2, XP 0, 6 filled slots, no Special units offered.
3. Pool starts: Pikachu 27, Machop 22, Bulbasaur 18, Gastly 10. After the initial roll, total copies removed = number of filled slots.
4. Level 2 odds: over many seeded rolls, every offer is Common.
5. Same seed → identical shop sequences; a different seed → (very likely) a different sequence.
6. Refresh costs 1 gold and replaces all slots; with 0 gold it fails and changes nothing; unsold offers return to the pool.
7. Buy: gold decreases by the tier cost, the unit appears in the left-most free bench cell, the slot is empty, and the pool is not refunded.
8. Buy fails with not enough gold, and with a full bench (8 bench cells taken); in both cases gold, slot and bench are unchanged.
9. Lock: locked at round end → unsold offers stay and only empty slots refill; lock is off afterwards. Unlocked → all slots reroll.
10. Income: base 5; gold 0 → interest 0; gold 23 → 2; gold 50 → 5; gold 99 → 5 (cap).
11. Win bonus +1 on WIN only.
12. Streaks: W, W, W → values 0, 1, 2; then L → 0; D keeps the value; 7 losses → streak bonus capped at 5.
13. Buy XP: 4 gold → 4 XP; level 2 + 2 XP → level 3; buying XP at level 9 fails with no charge.
14. Passive XP +2 after a completed round; XP carries over, e.g. level 3 with 5 XP + 4 XP → level 4 with 3 XP.
15. Level-up raises `max_team_size()`.
16. Selling an owned shop-eligible unit returns 1 copy (1-star) to the pool; existing sell prices are unchanged.
17. Leaving a fight early (fight not finished) gives no income, XP or reroll.
18. Existing suites: `test_board.gd` 62 passed, `test_combat.gd` 1707 checks, 0 failures.
