# Roadmap: porting Pokémon Auto Chess features to our Godot 4 game

Source: https://github.com/keldaanCommunity/pokemonAutoChess (GPL-3.0), clone at `/workspace/pac-src` (commit 1bbab47). Paths below are under `app/`.
Our project: `/workspace/pac-port/godot` (GitHub ContinuityDev/Autofixchess, commit b76c217).
Direction from Hayden (t22u): keep porting features one round at a time, and **skip online options once we reach the lobby**. Offline equivalents (vs bots, local menu, local save) are fine.

Status: **Done** · **Next** (the round being written now) · **Later** (planned, in order) · **Skipped (online)** · **Skipped (other)**.

## How the original game flows (so the order below makes sense)

`game-state.ts` / `game-commands.ts` (`OnUpdatePhaseCommand` L1363) cycle three phases per stage: `TOWN` (portal or item carousel, stages 0/10/20 and 4/12/17/22/27/34) → `PICK` (shop, 20–50 s from `config/game/stages.ts`) → `FIGHT` (≤45 s) → `stopFightingPhase` (L1911: damage, death, income, bot progress, shop refill). 8 players (1 human + 7 bots). Stages 1, 2, 3, 9, 14, 19, … are PvE (`models/pve-stages.ts`); all others are PvP via `core/matchmaking.ts`. A losing player takes `ceil(stage/2) + surviving enemy units` damage (`game-room.ts` L1683). Last player alive wins.

## A. Foundations, all Done

| # | Feature | Status | Source reference | Our files |
|---|---|---|---|---|
| A1 | 8×4 board, bench, drag/drop swaps, team size = level, sell zone, sell prices | **Done** (r1) | `utils/board.ts`, `commands/game-commands.ts` L315–497, L986, `config/game/shop.ts` | `board_model.gd`, `board_view.gd`, `sell_zone.gd` |
| A2 | Real-time auto-battle: movement, range, attack, PP/ability cast, 10 abilities, statuses (paralysis, burn, poison) | **Done** (r2–3) | `core/simulation.ts`, `core/pokemon-entity.ts`, `core/pokemon-state.ts`, `core/abilities/*` | `combat_model.gd`, `combat_entity.gd`, `data/combat_stats.json` |
| A3 | Shop: tiers/odds per level, pool, refresh, lock, buy, XP/level, interest, win/loss streak | **Done** (r4–5) | `models/shop.ts`, `config/game/shop.ts`, `experience.ts`, `commands/game-commands.ts` L1069–1139, L1463 | `shop_model.gd`, `economy_model.gd`, `data/economy.json` |
| A4 | Type synergies for our 17 types (tiers, effects) | **Done** (r6) | `config/game/synergies.ts`, `core/effects/synergies.ts` | `synergy_model.gd`, `data/synergies.json` |
| A5 | PAC in-game screen layout, portrait shop cards, full-bleed art | **Done** (r6–7) | `public/src/game/*`, `pages/component/game/*` | `hud*.gd`, `shop_view.gd` |
| A6 | Area selection (portal stages 1/10/20), area backgrounds, starter pick, regional shop bonus | **Done** (r7) | `core/mini-game.ts` (portals), `models/colyseus-models/portal.ts`, `commands/game-commands.ts` L2105 | `area_*.gd`, `data/areas.json` |
| A7 | GitHub Pages web build + CHANGES.md | **Done** | none | `.github/workflows/pages.yml` |

## B. Core game loop, in dependency order

| # | Feature (one-line scope) | Status | Source reference |
|---|---|---|---|
| B1 | **Evolution by copies + star scaling.** 3 copies of a 1★ unit merge into a 2★ (3 of 2★ → 3★), merged unit takes the best cell, buying a 3rd copy works with a full bench, cascades, evolved names, per-star stats in combat. Mergeable: the 8 shop species; Eevee/Magikarp/Egg/Nest do not merge yet. | **Next (Round 8)** | `core/evolution-logic/count-evolution-handler.ts`, `evolution-manager.ts`; `game-room.ts` L1437–1535; `commands/game-commands.ts` L164 (`OnBuyPokemonCommand`) |
| B2 | **Bot opponents, 8-player lobby, player HP.** 7 offline bots from `data/bots.json` (PAC step format, already converted to our units, see "Round 9 pre-work" below). Bots grow one step per round. Matchmaking, round damage `ceil(stage/2)+enemy units`, bot-vs-bot results, eliminations, HUD HP/portrait cells, defeat/win screen with rank, new game. | **Later (Round 9)** | `core/bot.ts`, `bot-manager.ts`, `bot-logic.ts`, `core/matchmaking.ts`, `core/simulation.ts` L1690–1800, `game-room.ts` L1683–1740, `commands/game-commands.ts` L1400–1540, `config/game/bots.ts` |
| B3 | **Stage timeline and phase timers.** Stage counter with `StageDuration`, pick countdown that auto-starts the fight, lazy-team auto-placement when the player leaves the board empty, 45 s fight limit with HUD bar, skip/ready button. | Later | `config/game/stages.ts`, `commands/game-commands.ts` L1536 (`initializePickingPhase`), L1831 (`checkForLazyTeam`), L2145 (`initializeFightingPhase`) |
| B4 | **PvE rounds.** Stage 1 Magikarp, 2 Rattata, 3 Spearow, 9 Gyarados, 14 Mewtwo, 19+ legendary groups, with our own substitute units and reward drops (no streak/gold on PvE). | Later | `models/pve-stages.ts`, `commands/game-commands.ts` L1684, L1913–1985 |
| B5 | **Items I: components, inventory, equip.** 8 base components + the first craftable items, per-unit item slots (3), drag from inventory to unit, combine two components, stat items (`ItemStats`) in combat. Bot `items` arrays start to matter here. | Later | `types/enum/Item.ts`, `config/game/items.ts`, `core/effects/items.ts`, `commands/game-commands.ts` L579 (`OnDragDropCombineCommand`), L698 (`OnDragDropItemCommand`), L1041 (`OnUseItemCommand`) |
| B6 | **Item carousel.** Stages 4/12/17/22/27/34: floating components, player and bots pick one in turn (physics ring simplified). | Later | `core/mini-game.ts`, `config/game/stages.ts` (`ItemCarouselStages`), `commands/game-commands.ts` L2105 |
| B7 | **Additional picks.** Stages 5/8/11: choose 1 of N extra species that join the shop pool. | Later | `config/game/stages.ts` (`AdditionalPicksStages`), `commands/game-commands.ts` L1559, `models/shop.ts` L231 (`addAdditionalPokemon`) |
| B8 | **Weather.** Random weather per fight with stat effects, plus a visual overlay and HUD icon. | Later | `types/enum/Weather.ts`, `config/game/weathers.ts`, `core/simulation.ts` weather hooks |
| B9 | **Items II: effects.** Item passives and on-hit/on-cast effects, specials (scarves, stones, wands, TMs for HUMAN). | Later | `core/effects/items.ts`, `config/game/items.ts`, `config/game/effects.ts` |
| B10 | **Berries and berry trees.** Pick berries between rounds, feed units. | Later | `commands/game-commands.ts` L1139 (`OnPickBerryCommand`), `config/game/board.ts` (`BERRY_TREE_POSITIONS`), `types/enum/Item.ts` (`Berries`) |
| B11 | **Eggs, baby eggs and hatching; Ditto; Meltan/Melmetal merge.** | Later | `core/eggs.ts`, `commands/game-commands.ts` L2383 (`spawnBabyEggs`), L350–396 (Ditto/Meltan), `core/evolution-logic/hatch-evolution-handler.ts` |
| B12 | **Other evolution types.** Item, money, stack, placement, state and mega evolutions. | Later | `core/evolution-logic/*` |

## C. Content (grows after the loop works)

| # | Feature | Status | Source reference |
|---|---|---|---|
| C1 | **Roster waves.** Add ~10 species per wave (real stats, types, abilities, sprites) up to the shop pool of ~300 species. Needs a generator from `models/colyseus-models/pokemon.ts`/`precomputed` to `combat_stats.json`/`economy.json`. | Later (repeats) | `config/game/pokemons.ts`, `models/precomputed/*`, `models/colyseus-models/pokemon.ts` |
| C2 | **Abilities per wave** (our 10 now, original ~580). | Later (repeats) | `core/abilities/*`, `config/game/abilities.ts` |
| C3 | **Remaining 20+ synergies** (Bug, Flying, Ice, Dark, Steel, Sound, Baby, Light, Gourmet, Fossil, Artificial, Stellar, Aquatic, Wild, Monster…) as their units arrive; Light spotlight; terrain. | Later (repeats) | `config/game/synergies.ts`, `core/effects/synergies.ts`, `core/terrain.ts` |
| C4 | **More status effects and combat rules** (freeze, sleep, silence, wound, charm, curse…, crit, dodge, projectile timing). | Later | `config/game/statuses.ts`, `core/pokemon-entity.ts`, `core/dodge-logic.ts`, `core/attacking-state.ts` |
| C5 | **Gift shop and Town encounters.** Stages 16/18/21/23 gifts, town wanderers and encounters. | Later | `commands/game-commands.ts` L1615 (`GiftShopStages`), `config/game/town-encounters.ts`, `models/colyseus-models/wanderer.ts` |
| C6 | **Dojo training, flower pots, buried items, treasure box, dishes/cooking, fairy wands.** | Later | `core/flower-pots.ts`, `core/buried-items.ts`, `config/game/dishes.ts`, `config/game/gadgets.ts` |
| C7 | **Special game rules** as offline game options (Everyone is here, Free market, Crowded, Blood money, …). | Later | `types/enum/SpecialGameRule.ts` |
| C8 | **Alternate forms, shiny, emotions** for portraits and sprites. | Later (cosmetic) | `core/alt-form-logic.ts`, `models/colyseus-models/pokemon-customs.ts` |

## D. Interface and offline "lobby" equivalents

| # | Feature | Status | Source reference |
|---|---|---|---|
| D1 | Unit info panel: hover/click shows stats, ability text, synergies, items. | Later | `public/src/pages/component/game/game-pokemon-detail.tsx`, `ability/*` |
| D2 | In-game DPS/damage meter and combat log. | Later | `core/dps.ts` |
| D3 | Offline main menu: New game vs bots (bot difficulty, special rule, seed), Continue, Settings, Quit. Replaces the online lobby. | Later | `public/src/pages/lobby.tsx` (online parts dropped), `pages/preparation.tsx` (only the bot/difficulty/rule options), `config/game/bots.ts` |
| D4 | Pause menu, volume, language, hotkeys, settings stored locally. | Later | `pages/component/options/*`, `main-sidebar/*` |
| D5 | After-game screen: ranking, per-round damage, team recap, stats saved locally. | Later | `rooms/after-game-room.ts`, `pages/after-game.tsx`, `models/colyseus-models/game-record.ts` |
| D6 | Local save/resume of a game in progress. | Later | none (our own) |
| D7 | Sound/music per stage. | Later | `config/game/music.ts` |
| D8 | Offline bot editor (build your own bots and save them locally). | Later (optional) | `pages/component/bot-builder/*` (the online upload/approval is dropped) |
| D9 | Team planner, synergy wheel, tier list as local tools. | Later (optional) | `config/game/gadgets.ts` |

## E. Skipped

| Feature | Why | Source reference |
|---|---|---|
| Accounts, login, profile, trainer card, titles, achievements | Online / account | `pages/auth.tsx`, `models/mongo-models/user-metadata.ts`, `models/titles.ts` |
| Online lobby, rooms, preparation room, custom lobbies, matchmaking by server | Online | `rooms/custom-lobby-room.ts`, `rooms/preparation-room.ts` |
| Elo, ranked mode, ladders, leaderboards, rank rewards | Online | `core/elo-engine.ts`, `core/elo.ts`, `config/game/elo.ts`, `pages/component/leaderboard/*` |
| Tournaments, brackets | Online | `core/tournament-logic.ts`, `models/mongo-models/tournament.ts` |
| Chat, emotes to other players, moderation, reports, bans | Online | `models/mongo-models/chat-v2.ts`, `pages/component/chat/*`, `moderation/*` |
| Trading, spectating, Double Up (2v2 co-op), reconnection | Multiplayer | `core/trade-logic.ts`, `Transfer.SPECTATE`, `rooms/commands/game-commands.ts` (`DOUBLE_UP`) |
| Collection, boosters, shop currency, emotions unlocks, expeditions, atlas (account meta-progress) | Account | `core/collection.ts`, `core/expeditions.ts`, `models/colyseus-models/atlas-manager.ts` |
| Replays, statistics server, meta report, tier lists from server data | Online | `pages/replay.tsx`, `models/mongo-models/*statistic*` |
| Publishing/approving user bots | Online (the bot **data** is used, see B2) | `app.config.ts` L697–913 |
| Translations, patch notes, wiki, Twitch tools, sprite tracker | Not game features | `pages/translations.tsx`, `component/patchnotes/*` |

## Why Round 8 is Evolution, not Bots

Round 7's notes pointed at bots next, but the converted bot boards already have 2★/3★ units from round ~5 on (their stars are what PAC calls Charmeleon/Charizard, and so on). Our port has stars on `UnitData` and in sell prices, but **no way to make a 2★/3★ unit and no stat scaling**: units at ★2/★3 have the same stats as ★1 in combat. A player who cannot merge copies would lose every bot fight from round ~6. So B1 (merge + star stats) goes first, then B2 (bots) lands on a working economy. B1 is also small, so the polish nits fit into the same round.

## Round 9 pre-work (done now, not yet in the project)

- `/workspace/pac-port/round9_prework/bots.json` (goes to `godot/data/bots.json` in Round 9): 14 public bots from the game's own bot list, converted to our 10 species with `tools/build_bots.py` (sources in `/workspace/pac-port/bots_src/`, PAC unit → our species by evolution family, else by shared type and range; unit `stars` kept from the PAC form; bench cells dropped; `items` kept for later). Format: `{"format":"pac_bot_steps_v1","bots":[{id,name,avatar,pac_avatar,author,elo,steps:[{roundsRequired, board:[{name,source,stars,x,y,items,emotion,shiny}]}]}]}`. Elo 391 to 1385. Not shipped to ChatGPT in Round 8 so it stays out of the context; it goes in the Round 9 zip.
- Author names must be credited (`CREDITS.md`) when bots go in.
- Round 9 decisions to take then: lobby = 7 bots drawn with a seeded RNG, spread by elo; bot step = rounds completed; bot-vs-bot results by a seeded `CombatModel` run; PvE stages left to B4, so round 1 is the first PvP round against a bot's empty/2-unit board.
