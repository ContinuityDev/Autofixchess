#!/usr/bin/env python3
"""Extract all 8 PAC directions of walk/attack/ability frames for every animated form in the port.

Output (new files only; existing assets/pokemon/anim/<id>/ files are never written):
  <out>/<id>/<clip>_<direction>_<n>.png     clip in walk|attack|ability, direction in
                                            down downright right upright up upleft left downleft.
                                            The down/up files are byte copies of the existing
                                            assets/pokemon/anim/<id>/ files, except where PAC's
                                            non-oriented rule makes the up frames the DOWN frames.
  <out>/<id>/anim8.json                     per clip/direction: frames, durations_ms, source_anim,
                                            source_direction, oriented
  <out>/directions8.json                    form -> atlas index, manifest

Direction choice follows PAC animation-manager.ts play(): orientation is the sprite's orientation
(after OrientationFlip when the board is viewed from the red side), and when
isAnimationOriented(animation, index) is false (pokemon-animations.ts: AnimationOriented[action]
false unless the per-Pokemon override is true; true unless the override is false) the DOWN frames
("0") are used for every orientation. Frames are PAC atlas frames cropped onto their source canvas,
the same way tools/extract_roster.py does it.

Usage: extract_directions8.py [--base GODOT_PROJECT] [--out DIR] [--check]
  --check: write nothing; compare the regenerated up/down frames with <base>/assets/pokemon/anim.
"""
import hashlib, io, json, os, re, sys
from PIL import Image

SRC = "/workspace/pac-source/app/public/src/assets/pokemons"
PACAPP = "/workspace/pac-src/app"
HERE = os.path.dirname(os.path.abspath(__file__))
DIRS = [("down", "0"), ("downright", "1"), ("right", "2"), ("upright", "3"),
        ("up", "4"), ("upleft", "5"), ("left", "6"), ("downleft", "7")]

def form_index(base):
    m = {}
    assets = os.path.join(base, "assets")
    for f in ["pokemon/CREDITS.md", "roster/wave1_CREDITS.md", "roster/wave2_CREDITS.md",
              "evolutions/CREDITS.md", "eggs/CREDITS.md"]:
        p = os.path.join(assets, f)
        if not os.path.exists(p):
            continue
        for line in open(p):
            cells = [c.strip().strip("`") for c in line.strip().strip("|").split("|")]
            if len(cells) >= 2 and re.fullmatch(r"[a-z0-9_]+", cells[0]):
                for c in cells[1:]:
                    if re.fullmatch(r"\d{4}(-\d{4})?", c):
                        m.setdefault(cells[0], c)
                        break
    m["melmetal"] = "0809"
    return m

def load_rules():
    ts = open(f"{PACAPP}/public/src/game/components/pokemon-animations.ts").read()
    blocks = {m.group(1): m.group(2) for m in re.finditer(r"\[Pkm\.(\w+)\]:\s*\{(.*?)\n  \}", ts, re.S)}
    at = open(f"{PACAPP}/types/Animation.ts").read()
    oriented = {m.group(1): m.group(2) == "true"
                for m in re.finditer(r"\[AnimationType\.(\w+)\]:\s*(true|false)", at.split("export const AnimationOriented")[1].split("\n}")[0])}
    pkm_index = dict(re.findall(r"\[Pkm\.(\w+)\]: \"([\w-]+)\"", open(f"{PACAPP}/types/enum/Pokemon.ts").read()))
    byidx = {}
    for k, v in pkm_index.items():
        byidx.setdefault(v, k)
    return blocks, oriented, byidx

def is_animation_oriented(action, overrides, oriented):
    # pokemon-animations.ts isAnimationOriented
    if oriented.get(action, True) is False:
        return overrides.get(action) is True
    return overrides.get(action) is not False

def load_atlas(idx):
    d = json.load(open(f"{SRC}/{idx}.json"))
    frames = {}
    for t in d["textures"]:
        im = Image.open(f"{SRC}/{t['image']}").convert("RGBA")
        for f in t["frames"]:
            frames[f["filename"]] = (f, im)
    return frames

def canvas_png(frames, name):
    f, im = frames[name]
    fr, ss, sz = f["frame"], f["spriteSourceSize"], f["sourceSize"]
    assert not f["rotated"], name
    c = Image.new("RGBA", (sz["w"], sz["h"]), (0, 0, 0, 0))
    c.paste(im.crop((fr["x"], fr["y"], fr["x"] + fr["w"], fr["y"] + fr["h"])), (ss["x"], ss["y"]))
    b = io.BytesIO()
    c.save(b, "PNG")
    return b.getvalue()

def main():
    args = sys.argv[1:]
    base = args[args.index("--base") + 1] if "--base" in args else os.path.join(HERE, "..", "godot")
    out = args[args.index("--out") + 1] if "--out" in args else os.path.join(base, "assets", "pokemon", "anim8")
    check = "--check" in args
    animroot = os.path.join(base, "assets", "pokemon", "anim")
    forms = sorted(os.listdir(animroot))
    idxmap = form_index(base)
    blocks, oriented, byidx = load_rules()
    dur = json.load(open(f"{SRC}/durations.json"))
    manifest = {}
    stats = {"forms": 0, "new_frames": 0, "all_frames": 0, "identical_updown": 0, "diff_updown": []}
    for uid in forms:
        idx = idxmap[uid]
        name = byidx[idx]
        body = blocks.get(name, "")
        a = re.search(r"\battack:\s*AnimationType\.(\w+)", body)
        b = re.search(r"\bability:\s*AnimationType\.(\w+)", body)
        att, abi = (a.group(1) if a else "Attack"), (b.group(1) if b else "Shoot")
        ov = {}
        om = re.search(r"animationsOriented:\s*\{(.*?)\}", body, re.S)
        if om:
            for k, v in re.findall(r"\[AnimationType\.(\w+)\]:\s*(true|false)", om.group(1)):
                ov[k] = v == "true"
        frames = load_atlas(idx)
        existing = json.load(open(os.path.join(animroot, uid, "anim.json")))
        meta = {}
        d = os.path.join(out, uid)
        if not check:
            os.makedirs(d, exist_ok=True)
        for key, anim in (("walk", "Walk"), ("attack", att), ("ability", abi)):
            assert existing.get(key, {}).get("down", {}).get("source_anim", anim) == anim, (uid, key)
            o = is_animation_oriented(anim, ov, oriented)
            for dn, dc in DIRS:
                use = dc if o else "0"
                if f"Normal/{anim}/Anim/{use}/0000" not in frames:
                    use = "0"  # source lacks this direction: PAC-style fall back to DOWN
                n = 0
                blobs = []
                while f"Normal/{anim}/Anim/{use}/{n:04d}" in frames:
                    blobs.append(canvas_png(frames, f"Normal/{anim}/Anim/{use}/{n:04d}"))
                    n += 1
                assert n > 0, (uid, key, dn)
                durs = dur.get(f"{idx}/Normal/{anim}/Anim")
                ms = [round(x * 1000 / 36) for x in (durs or [])][:n] or [round(1000 / 12)] * n
                assert len(ms) == n, (uid, key, dn, len(ms), n)
                meta.setdefault(key, {})[dn] = {"frames": n, "durations_ms": ms, "source_anim": anim,
                                                "source_direction": use, "oriented": o}
                stats["all_frames"] += n
                for i, blob in enumerate(blobs):
                    fn = f"{key}_{dn}_{i}.png"
                    old = os.path.join(animroot, uid, fn)
                    if dn in ("down", "up"):
                        same = os.path.exists(old) and open(old, "rb").read() == blob
                        if same:
                            stats["identical_updown"] += 1
                        else:
                            stats["diff_updown"].append(f"{uid}/{fn}" + ("" if os.path.exists(old) else " (missing)"))
                        if not check:
                            if same:
                                with open(old, "rb") as src, open(os.path.join(d, fn), "wb") as dst:
                                    dst.write(src.read())
                            else:
                                open(os.path.join(d, fn), "wb").write(blob)
                    else:
                        stats["new_frames"] += 1
                        if not check:
                            open(os.path.join(d, fn), "wb").write(blob)
        if not check:
            with open(os.path.join(d, "anim8.json"), "w") as fh:
                json.dump(meta, fh, indent=1)
                fh.write("\n")
        manifest[uid] = {"index": idx, "pkm": name}
        stats["forms"] += 1
    if not check:
        with open(os.path.join(out, "directions8.json"), "w") as fh:
            json.dump({"format": "pac_directions8_v1", "directions": [d for d, _ in DIRS],
                       "orientation_codes": dict(DIRS), "forms": manifest}, fh, indent=1, sort_keys=True)
            fh.write("\n")
    print(json.dumps({k: (v if not isinstance(v, list) else len(v)) for k, v in stats.items()}))
    if stats["diff_updown"]:
        print("differs:", stats["diff_updown"])

if __name__ == "__main__":
    main()
