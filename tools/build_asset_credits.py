#!/usr/bin/env python3
"""Write godot/assets/pokemon/CREDITS.md from the PMDCollab credits shipped with Pokémon Auto Chess."""
import json, sys
sys.path.insert(0, "/workspace/pac-port/tools")
from extract_roster import EVOLVED, WAVE2
CRED = json.load(open("/workspace/pac-src/app/models/precomputed/credits.json"))
names = {}
for line in open("/workspace/pac-source/app/public/src/assets/pokemons/credit_names.txt").read().split("\n")[1:]:
    p = line.split("\t")
    if len(p) >= 2 and p[0]:
        names[p[1]] = p[0]
import re
bydigits = {re.sub(r"\D", "", k): v for k, v in names.items() if re.search(r"\d{6}", k)}
def who(x):
    if x in names: return names[x]
    d = re.sub(r"\D", "", x)
    return bydigits.get(d, "Discord user " + d + " (name not listed)") if re.search(r"\d{6}", x) else x
BASE = {"pikachu":"0025","bulbasaur":"0001","charmander":"0004","squirtle":"0007","geodude":"0074","abra":"0063",
        "machop":"0066","gastly":"0092","eevee":"0133","magikarp":"0129","egg":"0000-0004","nest":"9999-0010"}
rows = [(k, v) for k, v in BASE.items()]
rows += [(k, v[0]) for k, v in EVOLVED.items()] + [(k, v[0]) for k, v in WAVE2.items()]
out = ["# Pokémon sprite and portrait credits", "",
 "All Pokémon sprites, shadows, animation frames and Normal-emotion portraits in this folder and in `assets/portraits/` are from",
 "[PMDCollab SpriteCollab](https://github.com/PMDCollab/SpriteCollab) (CC BY-NC 4.0), taken from the art bundled with",
 "[Pokémon Auto Chess](https://github.com/keldaanCommunity/pokemonAutoChess) (GPL-3.0). Artist names come from SpriteCollab's `credit_names.txt`",
 "and the per-Pokémon `credits.json` that Pokémon Auto Chess ships. Frames are cropped onto their original canvases with unchanged pixels",
 "(`tools/extract_sprites.py`, `tools/extract_anims.py`, `tools/extract_roster.py`).", "",
 "| Unit id | Dex index | Sprite artists | Portrait artists |", "|---|---|---|---|"]
for uid, idx in rows:
    c = CRED.get(idx.split("-")[0] if idx not in CRED else idx)
    if not c: out.append(f"| {uid} | {idx} | (see SpriteCollab) | (see SpriteCollab) |"); continue
    s = c["sprite_credit"]; p = c["portrait_credit"]
    out.append(f"| {uid} | {idx} | {', '.join(dict.fromkeys(who(x) for x in [s['primary']] + s['secondary']))} | {', '.join(dict.fromkeys(who(x) for x in [p['primary']] + p['secondary']))} |")
open("/workspace/pac-port/godot/assets/pokemon/CREDITS.md", "w").write("\n".join(out) + "\n")
print("\n".join(out[:16]))
