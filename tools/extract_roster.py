#!/usr/bin/env python3
"""Extract idle sprite, shadow, portrait and walk/attack/ability animation frames for
the evolved forms of our existing chains and for the Wave 2 species.

Source: Pokémon Auto Chess assets (PMDCollab SpriteCollab atlases) in /workspace/pac-source.
Output (default): /workspace/pac-port/godot/assets/{pokemon,portraits}
Conventions match tools/extract_sprites.py and tools/extract_anims.py:
  assets/pokemon/<id>.png, <id>_shadow.png  (idle frame, direction 0, frame 0000, on the untrimmed canvas)
  assets/pokemon/anim/<id>/{walk,attack,ability}_{down,up}_<n>.png + anim.json
  assets/portraits/<id>.png (Normal emotion, 40x40)
Usage: extract_roster.py [--out DIR] [--only id,id]
"""
import json, os, re, shutil, sys
from PIL import Image

PAC = "/workspace/pac-source/app/public/src/assets"
SRC = f"{PAC}/pokemons"
ANIM_TS = "/workspace/pac-src/app/public/src/game/components/pokemon-animations.ts"
OUT = "/workspace/pac-port/godot/assets"

# our id -> (atlas index, PAC enum name)
EVOLVED = {  # forms of the 8 existing mergeable chains
 "raichu":("0026","RAICHU"),
 "ivysaur":("0002","IVYSAUR"),"venusaur":("0003","VENUSAUR"),
 "charmeleon":("0005","CHARMELEON"),"charizard":("0006","CHARIZARD"),
 "wartortle":("0008","WARTORTLE"),"blastoise":("0009","BLASTOISE"),
 "graveler":("0075","GRAVELER"),"golem":("0076","GOLEM"),
 "kadabra":("0064","KADABRA"),"alakazam":("0065","ALAKAZAM"),
 "machoke":("0067","MACHOKE"),"machamp":("0068","MACHAMP"),
 "haunter":("0093","HAUNTER"),"gengar":("0094","GENGAR"),
}
WAVE2 = {
 "caterpie":("0010","CATERPIE"),"metapod":("0011","METAPOD"),"butterfree":("0012","BUTTERFREE"),
 "azurill":("0298","AZURILL"),"marill":("0183","MARILL"),"azumarill":("0184","AZUMARILL"),
 "zubat":("0041","ZUBAT"),"golbat":("0042","GOLBAT"),"crobat":("0169","CROBAT"),
 "litwick":("0607","LITWICK"),"lampent":("0608","LAMPENT"),"chandelure":("0609","CHANDELURE"),
 "horsea":("0116","HORSEA"),"seadra":("0117","SEADRA"),"kingdra":("0230","KINGDRA"),
 "treecko":("0252","TREECKO"),"grovyle":("0253","GROVYLE"),"sceptile":("0254","SCEPTILE"),
 "omanyte":("0138","OMANYTE"),"omastar":("0139","OMASTAR"),
 "larvitar":("0246","LARVITAR"),"pupitar":("0247","PUPITAR"),"tyranitar":("0248","TYRANITAR"),
 "gible":("0443","GIBLE"),"gabite":("0444","GABITE"),"garchomp":("0445","GARCHOMP"),
 "timburr":("0532","TIMBURR"),"gurdurr":("0533","GURDURR"),"conkeldurr":("0534","CONKELDURR"),
}

def anim_config():
    """Parse attack/ability AnimationType per Pkm enum name from pokemon-animations.ts."""
    text = open(ANIM_TS).read()
    cfg = {}
    for m in re.finditer(r"\[Pkm\.([A-Z0-9_]+)\]:\s*\{(.*?)\n  \}", text, re.S):
        body = m.group(2)
        a = re.search(r"\battack:\s*AnimationType\.(\w+)", body)
        b = re.search(r"\bability:\s*AnimationType\.(\w+)", body)
        cfg[m.group(1)] = (a.group(1) if a else "Attack", b.group(1) if b else "Shoot")
    return cfg

def load_atlas(idx):
    d = json.load(open(f"{SRC}/{idx}.json"))
    frames = {}
    for t in d["textures"]:
        im = Image.open(f"{SRC}/{t['image']}").convert("RGBA")
        for f in t["frames"]:
            frames[f["filename"]] = (f, im)
    return frames

def canvas(frames, name):
    f, im = frames[name]
    fr, ss, sz = f["frame"], f["spriteSourceSize"], f["sourceSize"]
    assert not f["rotated"], name
    c = Image.new("RGBA", (sz["w"], sz["h"]), (0, 0, 0, 0))
    c.paste(im.crop((fr["x"], fr["y"], fr["x"] + fr["w"], fr["y"] + fr["h"])), (ss["x"], ss["y"]))
    return c

def extract(uid, idx, name, cfg, dur, out):
    frames = load_atlas(idx)
    report = {"id": uid, "index": idx}
    # idle sprite + shadow
    for kind, suffix in (("Anim", ""), ("Shadow", "_shadow")):
        want = f"Normal/Idle/{kind}/0/0000"
        if want in frames:
            canvas(frames, want).save(f"{out}/pokemon/{uid}{suffix}.png")
            report["sprite" if not suffix else "shadow"] = True
    # portrait
    p = f"{PAC}/portraits/{idx}/Normal.png"
    shutil.copy(p, f"{out}/portraits/{uid}.png")
    report["portrait"] = True
    # animations
    att, abi = cfg.get(name, ("Attack", "Shoot"))
    d = f"{out}/pokemon/anim/{uid}"
    os.makedirs(d, exist_ok=True)
    meta = {}
    counts = {}
    for key, anim in (("walk", "Walk"), ("attack", att), ("ability", abi)):
        for dn, dc in (("down", "0"), ("up", "4")):
            use = dc if f"Normal/{anim}/Anim/{dc}/0000" in frames else "0"
            n = 0
            while f"Normal/{anim}/Anim/{use}/{n:04d}" in frames:
                canvas(frames, f"Normal/{anim}/Anim/{use}/{n:04d}").save(f"{d}/{key}_{dn}_{n}.png")
                n += 1
            if n:
                durs = dur.get(f"{idx}/Normal/{anim}/Anim")
                ms = [round(x * 1000 / 36) for x in (durs or [])][:n] or [round(1000 / 12)] * n
                meta.setdefault(key, {})[dn] = {"frames": n, "durations_ms": ms, "source_anim": anim}
                counts[f"{key}_{dn}"] = n
    json.dump(meta, open(f"{d}/anim.json", "w"), indent=1)
    report["anim"] = counts
    report["anim_files"] = sum(counts.values())
    return report

def main():
    out = OUT
    only = None
    args = sys.argv[1:]
    if "--out" in args: out = args[args.index("--out") + 1]
    if "--only" in args: only = set(args[args.index("--only") + 1].split(","))
    os.makedirs(f"{out}/pokemon/anim", exist_ok=True); os.makedirs(f"{out}/portraits", exist_ok=True)
    cfg = anim_config()
    dur = json.load(open(f"{SRC}/durations.json"))
    reports = []
    for table in (EVOLVED, WAVE2):
        for uid, (idx, name) in table.items():
            if only and uid not in only: continue
            r = extract(uid, idx, name, cfg, dur, out)
            r["group"] = "evolved" if table is EVOLVED else "wave2"
            reports.append(r)
            print(uid, idx, "attack/ability:", cfg.get(name), r["anim"])
    json.dump(reports, open("/workspace/pac-port/roster_work/extract_report.json", "w"), indent=1)

if __name__ == "__main__":
    main()
