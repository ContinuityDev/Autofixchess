# Change requests

Add a line under 'Open' for each change you want. Grok Bot checks this file and works through new items.

## Open

- [ ] (example) describe a change here

## In progress

## Done

- [x] Board and bench placement
- [x] Auto-combat with real stats and abilities
- [x] Shop and economy
- [x] Magma Cavern background
- [x] GitHub Pages build
- [x] Synergies (17 types) and original-style HUD/shop layout
- [x] Full-bleed portrait shop cards
- [x] Area selection (8 areas, starter pick, regional shop bonus)
- [x] Items system (10 components, 54 crafted recipes, 64 PAC icons, 10-slot inventory dock with hover tooltips & recipe previews, equip/auto-combine/merge/sell rules, combat stat bonuses + 5 effects, `test_items.gd` with 762 checks; ChatGPT passed first try with 0 bugs)
- [x] Right-click Unit Detail panel (matching PAC's `game-pokemon-detail` layout with 80×80 rarity-framed portrait, filled/empty evolution stars, live combat HP/shield/PP bars, 2×5 stats grid with buffed/nerfed coloring, equipped items row, and ability footer), removed floating star pills from board/bench/combat units, moved equipped item icons to circular right-edge badges (`test_unit_detail.gd` with 3,951 checks; ChatGPT passed first try with 0 bugs, plus 1 small visual offset tweak for combat item badges)
- [x] Emera / Atlas / Looplet system (stage-20 Emera unlock + +1/round after, Connection Orb with counter, zoomable 58-node/75-link PAC Atlas with 20 live node effects including the Looplet +100 shield item and all 5 color buffs, dev shortcuts E / Shift+E / A, `test_emera.gd` with 787 checks; ChatGPT had 1 one-line type-inference bug in `atlas_panel.gd:273` which we fixed, 0 other bugs)
- [x] Offline bots, 8-player lobby, player HP, eliminations, and game-over ranking (14 converted public PAC bots in `data/bots.json` with credits in `data/BOTS_CREDITS.md`, 7-bot seeded lobby, wild rounds 1–3 + non-repeating matchmaking, `ceil(stage/2) + surviving units` damage, bot-vs-bot simulated fights, eliminations, live rank-sorted HUD cells, opponent header in FIGHT, Game Over modal with 1st–8th ranking & New Game, Emera `player_life` wired to real lobby HP, `test_bots.gd` with 8,924 checks; ChatGPT passed first try with 0 bugs)
- [x] Round 10 — Stage Timeline, Phase Timers & Lazy-Team Auto-Placement (B3): PAC `StageDuration` pick countdowns (`data/stages.json`), 45s fight countdown driven by `combat.time_ms`, lazy-team auto-placement (`scripts/lazy_team.gd`) by range-based row order on pick timeout or Ready, `Ready (R)` button & `R` shortcut, and the stage timeline strip (`scripts/timer_layout.gd`) with phase chip, countdown, and 6 upcoming `AREA`/`EMERA`/`PVE`/`PVP` badges; ChatGPT score: 0 game-code bugs; 1 test-expectation fix in `tests/test_timers.gd:346` (open team slot after leveling to 3 on stage 1); 15 suites green (`test_timers.gd` adds 642 checks)
