#!/usr/bin/env python3
"""Extract walk/attack/ability frames (UP and DOWN facing) into godot/assets/pokemon/anim/<id>/ + anim.json"""
import json, os
from PIL import Image
SRC="/workspace/pac-source/app/public/src/assets/pokemons"
OUT="/workspace/pac-port/godot/assets/pokemon/anim"
dur=json.load(open(f"{SRC}/durations.json"))
# (atlas index, attack anim, ability anim) from pokemon-animations.ts
U={"pikachu":("0025","Attack","Shock"),"bulbasaur":("0001","Attack","Shoot"),"charmander":("0004","Kick","DeepBreath"),
   "squirtle":("0007","Shoot","DeepBreath"),"geodude":("0074","Punch","Shoot"),"abra":("0063","Shoot","Charge"),
   "machop":("0066","Kick","Strike"),"gastly":("0092","Shoot","Lick"),"eevee":("0133","Attack","DeepBreath"),
   "magikarp":("0129","Attack","Hop")}
DIRS={"down":"0","up":"4"}
for uid,(idx,att,abi) in U.items():
    d=json.load(open(f"{SRC}/{idx}.json"))
    frames={}
    imgs={}
    for t in d["textures"]:
        im=Image.open(f"{SRC}/{t['image']}").convert("RGBA")
        for f in t["frames"]: frames[f["filename"]]=(f,im)
    os.makedirs(f"{OUT}/{uid}",exist_ok=True)
    meta={}
    for name,anim in (("walk","Walk"),("attack",att),("ability",abi)):
        for dn,dc in DIRS.items():
            durs=dur.get(f"{idx}/Normal/{anim}/Anim")
            n=0
            use=dc if f"Normal/{anim}/Anim/{dc}/0000" in frames else "0"
            while f"Normal/{anim}/Anim/{use}/{n:04d}" in frames:
                f,im=frames[f"Normal/{anim}/Anim/{use}/{n:04d}"]
                fr,ss,sz=f["frame"],f["spriteSourceSize"],f["sourceSize"]
                c=Image.new("RGBA",(sz["w"],sz["h"]),(0,0,0,0))
                c.paste(im.crop((fr["x"],fr["y"],fr["x"]+fr["w"],fr["y"]+fr["h"])),(ss["x"],ss["y"]))
                c.save(f"{OUT}/{uid}/{name}_{dn}_{n}.png"); n+=1
            if n:
                ms=[round(x*1000/36) for x in (durs or [])][:n] or [round(1000/12)]*n
                meta.setdefault(name,{})[dn]={"frames":n,"durations_ms":ms,"source_anim":anim}
    json.dump(meta,open(f"{OUT}/{uid}/anim.json","w"),indent=1)
    print(uid,{k:{d:v['frames'] for d,v in m.items()} for k,m in meta.items()})
