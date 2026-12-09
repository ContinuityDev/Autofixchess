# Emera / Atlas assets

All graphics and sounds in this folder are copied unchanged from [Pokémon Auto Chess](https://github.com/keldaanCommunity/pokemonAutoChess) (GPL-3.0, `app/public/src/assets/`), except where noted:

- `emera.png`, `connection_orb.png` ← `assets/ui/`; `orb_large.png`, `blank|pink|red|yellow|green|blue|awakening|legendary|max.png`, `locked.png`, `unlocked.png` ← `assets/atlas/` (`CONNECTION_ORB.png`, `<COLOUR>_EMERA.png`, …; names lower-cased).
- `items/` ← `assets/item/` (`LOOPLET`, `EMERA`, `GOLDEN_EMERA`, `AWAKENING_EMERA` and the nine Atlas reward items; names lower-cased, `EMERA.png` is stored as `emera_item.png`).
- `sounds/` ← `assets/sounds/emera*.ogg`.
- `encounters/<node id>.png` are the **Normal** portraits of the Atlas encounter Pokémon (Celebi uses the shiny variant, as in PAC), mirrored from PAC's `assets/portraits/`. They come from [PMDCollab SpriteCollab](https://github.com/PMDCollab/SpriteCollab) under [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/); the per-artist credits are in SpriteCollab's credits files (see also `assets/portraits/CREDITS.md`).

Pokémon and all related names are © Nintendo / Game Freak / Creatures. The Atlas graph (`data/emeras.json`) is derived from PAC's `app/config/game/atlas.ts`.
