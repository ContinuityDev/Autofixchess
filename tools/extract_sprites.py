#!/usr/bin/env python3
"""Crop the DOWN-facing idle frame 0 of PAC atlases onto an 80x80 transparent canvas."""
import json, sys
from PIL import Image
SRC="/workspace/pac-source/app/public/src/assets/pokemons"
OUT="/workspace/pac-port/godot/assets/pokemon"
UNITS={"pikachu":"0025","bulbasaur":"0001","charmander":"0004","squirtle":"0007","egg":"0000-0004",
       "nest":"9999-0010","geodude":"0074","abra":"0063","machop":"0066","gastly":"0092","eevee":"0133","magikarp":"0129"}
for uid,idx in UNITS.items():
    d=json.load(open(f"{SRC}/{idx}.json"))
    for kind,suffix in (("Anim",""),("Shadow","_shadow")):
        want=f"Normal/Idle/{kind}/0/0000"
        for t in d["textures"]:
            img=Image.open(f"{SRC}/{t['image']}").convert("RGBA")
            for f in t["frames"]:
                if f["filename"]==want:
                    fr=f["frame"]; ss=f["spriteSourceSize"]; sz=f["sourceSize"]
                    assert not f["rotated"]
                    canvas=Image.new("RGBA",(sz["w"],sz["h"]),(0,0,0,0))
                    canvas.paste(img.crop((fr["x"],fr["y"],fr["x"]+fr["w"],fr["y"]+fr["h"])),(ss["x"],ss["y"]))
                    canvas.save(f"{OUT}/{uid}{suffix}.png"); print(uid,suffix,sz)
