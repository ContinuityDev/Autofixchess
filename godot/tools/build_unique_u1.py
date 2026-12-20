#!/usr/bin/env python3
"""Unique pool wave U1 generator.

Builds <root>/data/unique/u1.json plus PAC art for the first set of UniquePool species:
  assets/pokemon/<id>.png, <id>_shadow.png, assets/portraits/<id>.png,
  assets/pokemon/anim/<id>/ (up/down frames + anim.json, same rules as tools/build_roster_wave.py),
  assets/pokemon/anim8/<id>/ (all 8 directions, via tools/extract_directions8.py run on a scratch copy),
  assets/unique/u1_CREDITS.md and assets/pokemon/anim8/unique_u1_directions8.json (form -> atlas index).
Sources: pokemonAutoChess commit 1bbab47 (pokemon.ts classes, pokemons-data.csv cross-check, tracker.json,
PMDCollab atlases, portraits, pokemon-animations.ts). Ability mapping below (PAC 1-star values).
Usage: build_unique_u1.py <godot_root> [--check]
"""
import csv, json, os, re, shutil, sys, tempfile, subprocess, filecmp
sys.path.insert(0, "/workspace/pac-port/tools")
import build_roster_wave as brw
from extract_roster import load_atlas, canvas

PAC_APP = "/workspace/pac-src/app"
ORDER = ["AERODACTYL", "ABSOL", "FARFETCH_D", "SCYTHER", "ZANGOOSE", "BRUXISH", "HERACROSS",
         "SEVIPER", "MIMIKYU", "TYROGUE", "KUBFU", "CARNIVINE"]
ABILITIES = {
 "ROCK_SLIDE": ({"name": "ROCK_SLIDE", "type": "single", "power": 30, "requires_target": True},
   "PAC deals 30 to the target, doubled if the target is FLYING; the FLYING bonus is dropped."),
 "NIGHT_SLASH": ({"name": "NIGHT_SLASH", "type": "single", "power": 15, "requires_target": True},
   "PAC deals 15 to the target and can crit by default; the default-crit rule is dropped."),
 "RAZOR_WIND": ({"name": "RAZOR_WIND", "type": "single", "power": 20, "requires_target": True},
   "PAC deals 20 to the target and can crit by default; the default-crit rule is dropped."),
 "X_SCISSOR": ({"name": "X_SCISSOR", "type": "single", "power": 20, "requires_target": True},
   "PAC hits the target twice for 10 true damage; one 20-power special hit."),
 "FACADE": ({"name": "FACADE", "type": "single", "power": 20, "requires_target": True},
   "PAC deals 20 to the target, doubled if the caster has a negative status; the doubling is dropped."),
 "PSYCHIC_FANGS": ({"name": "PSYCHIC_FANGS", "type": "single", "power": 20, "requires_target": True},
   "PAC resets the target's ATK/DEF/SPEDEF boosts, then deals 20; the stat reset is dropped."),
 "CLOSE_COMBAT": ({"name": "CLOSE_COMBAT", "type": "single", "power": 30, "requires_target": True},
   "PAC deals 30 to the target and lowers the caster's DEF and SPEDEF by 2; the self debuff is dropped."),
 "VENOSHOCK": ({"name": "VENOSHOCK", "type": "single", "power": 30, "requires_target": True},
   "PAC deals 30 to the target, doubled if the target is poisoned; the poison bonus is dropped."),
 "SHADOW_SNEAK": ({"name": "SHADOW_SNEAK", "type": "single", "power": 25, "requires_target": True},
   "PAC deals 25 to the target, true damage if the target is silenced; always special damage."),
 "MACH_PUNCH": ({"name": "MACH_PUNCH", "type": "single", "power": 25, "requires_target": True},
   "PAC deals 25 to the target and resets the caster's cooldown to 100 ms; the cooldown reset is dropped."),
 "POWER_WHIP": ({"name": "POWER_WHIP", "type": "single", "power": 69, "requires_target": True},
   "PAC deals 15 + 30% of the caster's current HP (180 HP -> 69) to the target; a flat 69 at full HP."),
}
WHY = {
 "AERODACTYL": "ROCK/FLYING/FOSSIL; ROCK_SLIDE is a plain single-target hit",
 "ABSOL": "DARK; NIGHT_SLASH is a plain single-target hit",
 "FARFETCH_D": "FLYING/NORMAL; RAZOR_WIND is a plain single-target hit",
 "SCYTHER": "BUG/FLYING; X_SCISSOR is two small hits on the target",
 "ZANGOOSE": "NORMAL; FACADE is a plain single-target hit",
 "BRUXISH": "WATER/PSYCHIC; PSYCHIC_FANGS is a single-target hit",
 "HERACROSS": "BUG/FIGHTING; CLOSE_COMBAT is a single-target hit",
 "SEVIPER": "POISON/MONSTER; VENOSHOCK is a single-target hit",
 "MIMIKYU": "GHOST/FAIRY/AMORPHOUS; SHADOW_SNEAK is a single-target hit",
 "TYROGUE": "FIGHTING/HUMAN/BABY; MACH_PUNCH is a single-target hit",
 "KUBFU": "FIGHTING/BABY; MACH_PUNCH is a single-target hit",
 "CARNIVINE": "MONSTER/GRASS/FLORA; POWER_WHIP is a single-target hit; range 2",
}

def csv_rows():
    rows = {}
    with open(f"{PAC_APP}/models/precomputed/pokemons-data.csv") as f:
        for r in csv.DictReader(f):
            rows[r.get("Name", r.get("name", ""))] = r
    return rows

def build(root):
    cmap, classes = brw.parse_pokemon_ts()
    tracker = json.load(open(f"{PAC_APP}/models/precomputed/tracker.json"))
    pkm_index = dict(re.findall(r"\[Pkm\.(\w+)\]: \"([\w-]+)\"", open(f"{PAC_APP}/types/enum/Pokemon.ts").read()))
    known = set(json.load(open(f"{root}/data/synergies.json"))["types"])
    cfg = brw.anim_config()
    dur = json.load(open("/workspace/pac-source/app/public/src/assets/pokemons/durations.json"))
    A = f"{root}/assets"
    species, order, credits, dropped = {}, [], [], {}
    for p in ORDER:
        c = classes[cmap[p]]
        uid = p.lower()
        idx = pkm_index[p]
        assert c["rarity"] == "UNIQUE", p
        types = [t for t in c["types"] if t in known]
        drop = [t for t in c["types"] if t not in known]
        if drop:
            dropped[uid] = drop
        ab, note = ABILITIES[c["skill"]]
        species[uid] = {
            "name": tracker[idx]["name"].replace("_", " ").replace("Farfetch d", "Farfetch'd"),
            "pac": p, "dex": idx, "tier": "Unique", "pac_stars": c["stars"],
            "types": types, "pac_types": c["types"],
            "combat": {"hp": c["hp"], "atk": c["atk"], "defense": c["def"], "special_defense": c["speDef"],
                       "range": c["range"], "speed": c["speed"], "max_pp": c["maxPP"], "ability": dict(ab)},
            "pac_ability": c["skill"], "ability_note": note,
            "source": f"pokemon.ts L{c['line']} ({cmap[p]})",
        }
        order.append(uid)
        credits.append((uid, idx, species[uid]["name"]))
        brw.extract_art(uid, idx, p, cfg, dur, A)
    data = {
        "version": 1, "wave": "u1", "title": "Unique pool wave U1 (roadmap U1)",
        "source": "pokemonAutoChess commit 1bbab47 (app/): config/game/pools.ts UniquePool; models/colyseus-models/pokemon.ts class bodies; models/precomputed/tracker.json (names); core/abilities/*.ts; core/pools.ts assignUniquePropositions. Built by tools/build_unique_u1.py. See UNIQUE_U1_SPEC.md.",
        "order": order, "species": species, "dropped_types": dropped, "why": {k.lower(): v for k, v in WHY.items()},
        "pick": {"stage": 10, "count": 6, "kecleon_rate": 0.0025, "sell_price": 10, "unit_stars": 1},
    }
    os.makedirs(f"{root}/data/unique", exist_ok=True)
    with open(f"{root}/data/unique/u1.json", "w") as f:
        json.dump(data, f, indent=1); f.write("\n")
    # 8 directions: run the pinned extractor on a scratch copy holding only the new anim folders
    tmp = tempfile.mkdtemp()
    for uid in order:
        shutil.copytree(f"{A}/pokemon/anim/{uid}", f"{tmp}/assets/pokemon/anim/{uid}")
    os.makedirs(f"{tmp}/assets/roster", exist_ok=True)
    rows = ["| Unit id | Dex index | Name | Files (under `assets/`) |", "|---|---|---|---|"]
    rows += [f"| {u} | {d} | {n} | pokemon/{u}.png, pokemon/{u}_shadow.png, pokemon/anim/{u}/*, pokemon/anim8/{u}/*, portraits/{u}.png |" for u, d, n in credits]
    open(f"{tmp}/assets/roster/wave1_CREDITS.md", "w").write("\n".join(rows) + "\n")
    out = subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), "extract_directions8.py"),
                          "--base", tmp], capture_output=True, text=True)
    print("extract_directions8:", out.stdout.strip(), out.stderr.strip())
    for uid in order:
        dst = f"{A}/pokemon/anim8/{uid}"
        if os.path.exists(dst):
            shutil.rmtree(dst)
        shutil.copytree(f"{tmp}/assets/pokemon/anim8/{uid}", dst)
    man = json.load(open(f"{tmp}/assets/pokemon/anim8/directions8.json"))
    man["format"] = "pac_unique_u1_directions8_v1"
    with open(f"{A}/pokemon/anim8/unique_u1_directions8.json", "w") as f:
        json.dump(man, f, indent=1, sort_keys=True); f.write("\n")
    # the shared manifest lists every anim8 form (tests/test_directions8.gd checks its size), so add the new forms
    shared_path = f"{A}/pokemon/anim8/directions8.json"
    shared = json.load(open(shared_path))
    for uid in order:
        shared["forms"][uid] = man["forms"][uid]
    with open(shared_path, "w") as f:
        json.dump(shared, f, indent=1, sort_keys=True); f.write("\n")
    shutil.rmtree(tmp)
    os.makedirs(f"{A}/unique", exist_ok=True)
    text = ["# Unique pool wave U1 art credits", "",
            "Sprites, shadows, animation frames (up/down and all 8 directions) and Normal-emotion portraits are from [PMDCollab SpriteCollab](https://github.com/PMDCollab/SpriteCollab) (CC BY-NC 4.0),",
            "taken from the art bundled with [Pokémon Auto Chess](https://github.com/keldaanCommunity/pokemonAutoChess) (GPL-3.0), commit 1bbab47.",
            "Frames are cropped onto their original canvases with unchanged pixels (`tools/build_unique_u1.py`, `tools/extract_directions8.py`). Artist names per index are in",
            "the `credits.txt` next to each portrait in the PAC assets (`portraits/<dex>/credits.txt`) and in PAC's `models/precomputed/tracker.json`.", ""] + rows + [""]
    open(f"{A}/unique/u1_CREDITS.md", "w").write("\n".join(text))
    return data

if __name__ == "__main__":
    root = sys.argv[1]
    d = build(root)
    for u in d["order"]:
        s = d["species"][u]
        print(u, s["name"], s["dex"], ",".join(s["types"]), s["combat"]["hp"], s["combat"]["atk"], s["combat"]["ability"]["name"])
    print("dropped", d["dropped_types"])
