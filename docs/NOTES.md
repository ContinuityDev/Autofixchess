# Source references — Pokémon Auto Chess board & unit placement

Repo: https://github.com/keldaanCommunity/pokemonAutoChess, shallow-cloned to `/workspace/pac-source`
Commit: ccfb377cf6b248fa048c3ffa72c6536fb0af5773 (2026-12-08), package.json version 7.0.1. License: GPL-3.0.

## Dimensions & coordinates
- `app/config/game/board.ts` L1–8: `BOARD_WIDTH = 8`, `BOARD_HEIGHT = 6` (battle simulation, both sides), `BOARD_SIDE_HEIGHT = 4 // 0 = bench`, `BOARD_X_START = 672`, `BOARD_Y_START = 808`, `CELL_WIDTH/HEIGHT = 96`, `CELL_VISUAL_WIDTH/HEIGHT = 75`.
- `app/public/src/pages/utils/utils.ts` L8–20 `transformBoardCoordinates`: bench (y=0) → `(672+96x, 808)`; y≥1 → `(672+96x, 808 − 96(y+1) + 48)`. Bench is 144 px below row y=1; rows 96 px apart.
- `app/core/simulation.ts` L103: battle `Board(BOARD_HEIGHT, BOARD_WIDTH)` = 6×8 (not relevant to placement).
- `app/core/board.ts` L18–70: simulation `Board` cell array (`columns*y + x`), `swapCells` — combat only.
- `app/models/colyseus-models/pokemon.ts` L86–87: `positionX`, `positionY` stored per unit.
- `app/public/src/game/game-container.ts` L302–303: Phaser canvas 1950×1000.

## Bench / emptiness / auto-placement helpers
- `app/utils/board.ts` L8–10 `isOnBench` (positionY === 0); L12–21 `isPositionEmpty`; L23–31 `getFirstAvailablePositionInBench` (leftmost free bench slot); L33–60 `getFirstAvailablePositionOnBoard(board, range)` (row order by range: 1→[3,2,1], 2→[2,1,3], 3→[1,2,3]); L72–78 `getMaxTeamSize` = level (CROWDED = level+3).
- `app/rooms/game-room.ts` L1549–1559 `getTeamSize`: counts units with `positionY !== 0 && doesCountForTeamSize`.

## Unit flags
- `app/models/colyseus-models/pokemon.ts` L124 `canBeBenched = true`; L125 `canBeSold = true`; L148–150 `canBePlaced` (false for EGG); L175–180 `doesCountForTeamSize` (false for inanimate passive / Gold Bow); L21475 `BugNest.canBeBenched = false`.
- `app/core/pokemon-entity.ts` L1846–1855 `canSell`.

## Level
- `app/config/game/experience.ts` L6 `MAX_LEVEL = 9`; `app/models/colyseus-models/experience-manager.ts` L17 starting level = 2.

## Drag & drop — server rules
- Messages: `app/types/index.ts` L62 `DRAG_DROP`, L91 `DRAG_DROP_CANCEL`; L173–177 `IDragDropMessage {x, y, id}`.
- `app/rooms/game-room.ts` L471–489: DRAG_DROP handler → `OnDragDropPokemonCommand`; errors → DRAG_DROP_CANCEL.
- `app/rooms/commands/game-commands.ts` L315–465 `OnDragDropPokemonCommand.execute`:
  - L338–346 bounds check 0≤x<8, 0≤y<4
  - L347–348 dropOnBench / dropFromBench
  - L350–384 Ditto clone (out of scope)
  - L385–396 Meltan+Melmetal merge (out of scope)
  - L397–400 bench→bench always allowed
  - L401–446 PICK-only: L403–409 teamSize / isBoardFull; L413–426 board→bench; L427–445 →battle row
  - L449–451 failure → DRAG_DROP_CANCEL
- `app/rooms/commands/game-commands.ts` L467–497 `swapPokemonPositions`: swaps both units' positions.
- `app/rooms/commands/game-commands.ts` L501–576 `OnSwitchBenchAndBoardCommand` (hotkey switch; pick phase only).

## Drag & drop — client
- `app/public/src/game/scenes/game-scene.ts` L503–523: 32 drop zones (`board-zone`) for x 0–7, y 0–3, 96×96, with `board_cell` marker sprite (scale 2).
- L601–633 dragstart: show markers (battle rows only in PICK), show sell zone if sellable.
- L635–671 drag: follow pointer; markers hidden on battle rows in FIGHT / for units that can't be benched.
- L673–715 drop: board-zone → dispatch DRAG_DROP unless same cell; sell-zone → sell; else return to origin.
- L774–784 dragend without drop → back to drag start.
- L812–818 dragenter board-zone → highlight cell (frame 1).
- L377–380 `sellPokemon` → sends `SELL_POKEMON`.
- `app/public/src/game/game-container.ts` L861 send DRAG_DROP; L809–835 `handleDragDropCancel` (snap back).
- `app/public/src/game/components/sell-zone.ts` L1–79: position `transformBoardCoordinates(4, 5.5)` − (48, −24); zone 768×240; colors 0x61738A / hover 0x6B8BB2.
- `app/public/src/game/components/draggable-object.ts`: base draggable container.
- `app/public/src/assets/ui/board_cell.png`: 64×32 = 2 frames of 32×32; frame 0 blue-grey `#5B697F` @50%, frame 1 white highlight @50%.
- `app/public/src/game/depths.ts` L12 DROP_CELL 11, L22 POKEMON 21, L62 SELL_ZONE 73, L68 DRAGGED_POKEMON 80.

## Selling
- `app/rooms/game-room.ts` L545 `SELL_POKEMON`.
- `app/rooms/commands/game-commands.ts` L986–1038 `OnSellPokemonCommand`: can't sell a battle-row unit in FIGHT (L1000); `canSell` check (L1004); gold += sell price (L1011–1012); items returned.
- `app/models/shop.ts` L76–146 `getSellPrice`: 1★ = rarity cost; else `ceil(cost * 3^(stars-1) * 0.75)`; special cases (eggs, dittos, etc.).
- `app/config/game/shop.ts` L18–28 `RarityCost` (Common 1, Uncommon 2, Rare 3, Epic 4, Ultra 5, …); L97+ `SellPrices` specials.
