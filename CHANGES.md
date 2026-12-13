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
- [x] Round 11 — PvE Stages & Item Reward Drops (B4): all 11 PAC PvE stages (`data/pve_stages.json`: stages 1, 2, 3, 9, 14, 19, 24, 28, 32, 36, 40) with PAC board positions, stat boosts, Marowak enemy items, and neutral PvE economy (no +1 win gold, win/loss streak untouched, round income = 5 + interest); PAC reward schedule (`scripts/pve_model.gd`, `scripts/pve_reward_panel.gd`, `scripts/pve_layout.gd`): random component drops with reward toast on stages 1/3/9/19, Pick-1-of-3 reward panel on stages 2/14/24/28/32/36 (auto-pick on fight start), fixed 3-item drop on stage 40, and Marowak Atlas bonus; ChatGPT score: 0 bugs on the first try (0 code fixes, 0 visual defects); 16 suites green (`test_pve.gd` adds 1,731 checks)
- [x] Round 12 — Item Carousel (B6): PAC Item Carousel on stages 4, 12, 17 (base components + 80% fossil stone) and 22, 27, 34 (crafted items, ≤3 stones, no scarves) in `data/carousel.json`, `scripts/carousel_data.gd`, `scripts/carousel_model.gd`, `scripts/carousel_layout.gd`, `scripts/carousel_view.gd`; rotating ring overlay (`Rect2(648, 140, 720, 600)`) with 5–10 floating items, lowest-HP-first pick order (player first on stage 4), deterministic 0.75s bot picks, hover info card, turn-order strip, countdown auto-pick fallback, pick-timer pause, and overflow-safe `InventoryModel.give_back`; ChatGPT score: 0 bugs on the first try (0 code fixes, 0 visual defects, all 10 golden RNG rolls & pick sequences matched); 17 suites green (`test_carousel.gd` adds 1,161 checks)
- [x] Round 13 — Additional Picks (B7): on stages 5 (Uncommon), 8 (Rare) and 11 (Epic/Ultra), a panel offers 3 species, each paired with an item component; picking one adds that species' copies to the shop pool, gives a free 1★ unit and the component, and the badge lists unlocked picks; unanswered offers auto-pick when the fight starts; ChatGPT score: first try, parsed cleanly, new suite 1346/1346, 0 game-code bugs; one cosmetic fix: pick-result toast detail line was cut off and is now fitted to one line; 18 suites green (`test_additional_picks.gd` adds 1,346 checks)
- [x] Round 14 — Weather (B8): each fight picks weather from both boards' synergies (PAC rule: leader needs at least 8 points and no tie, otherwise Neutral), with stat effects for Rain, Drought, Windy, Snow, Smog, Night, Murky, Misty, Blood Moon and Zenith, Sandstorm chip damage, Storm lightning strikes, a board overlay, and a HUD badge with a tooltip; ChatGPT score: parsed on the first try with 0 game-code bugs; weather suite was 2211/2232 on first run due to 2 test bugs (JSON float-vs-int comparisons in 20 checks, and a strike golden from a spec error); both fixed, suite now 2232/2232; 19 suites green (`test_weather.gd` adds 2,232 checks)
