# Autofixchess

Godot 4 port of parts of [Pokémon Auto Chess](https://github.com/keldaanCommunity/pokemonAutoChess) (GPL-3.0). Sprite and map assets come from that project. Pokémon is © Nintendo / Game Freak / The Pokémon Company.

Shop card portraits are PMDCollab SpriteCollab Normal portraits ([CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/); CHUNSOFT originals — see [`godot/assets/portraits/CREDITS.md`](godot/assets/portraits/CREDITS.md)).

This project is licensed under **GPL-3.0** — see `LICENSE`.

Owner change requests live in [CHANGES.md](CHANGES.md).

## Current features

- Board and bench placement
- Auto-combat with real stats and abilities
- Shop and economy
- Magma Cavern background

## How to run

Requires **Godot 4.3+**. Open `godot/project.godot` in the editor.

Play the Web build on GitHub Pages: https://continuitydev.github.io/Autofixchess/

## Tests

From the repo root (or with `--path` pointing at the Godot project):

```bash
godot --headless --path godot --script res://tests/test_board.gd
godot --headless --path godot --script res://tests/test_combat.gd
godot --headless --path godot --script res://tests/test_shop.gd
```

## Layout

- `godot/` — Godot 4 GDScript auto-battler project
- `docs/` — specs and notes
- `tools/` — sprite extraction, map render, and screenshot scripts
