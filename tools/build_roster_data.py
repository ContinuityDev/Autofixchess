#!/usr/bin/env python3
"""Add Wave 2 species + evolved-form ids to godot/data (combat_stats, economy, synergies, evolution).
Stats come from /workspace/pac-src/app/models/precomputed/pokemons-data.csv (tier-1 row = our 1-star base;
star_stats ratios = tier-2 / tier-1 and tier-3 / tier-1 rows of the same family).
Idempotent: safe to re-run on already-updated data."""
import csv, json, re
D = "/workspace/pac-port/godot/data"
CSV = "/workspace/pac-src/app/models/precomputed/pokemons-data.csv"
rows = {r["Name"]: r for r in csv.DictReader(open(CSV))}

# id -> (chain of PAC names by star, tier name, mapped ability)
WAVE2 = {
 "caterpie": (["CATERPIE","METAPOD","BUTTERFREE"], "Common",
   {"name":"STRING_SHOT","type":"single","power":10,"status":"paralysis","status_ms":5000,"requires_target":True}),
 "azurill":  (["AZURILL","MARILL","AZUMARILL"], "Common",
   {"name":"PLAY_ROUGH","type":"single","power":30,"requires_target":True}),
 "zubat":    (["ZUBAT","GOLBAT","CROBAT"], "Common",
   {"name":"LEECH_LIFE","type":"single","power":20,"heal_ratio":1.0,"requires_target":True}),
 "litwick":  (["LITWICK","LAMPENT","CHANDELURE"], "Common",
   {"name":"HEX","type":"single","power":20,"requires_target":True}),
 "horsea":   (["HORSEA","SEADRA","KINGDRA"], "Uncommon",
   {"name":"WHIRLPOOL","type":"single","power":24,"requires_target":True}),
 "treecko":  (["TREECKO","GROVYLE","SCEPTILE"], "Uncommon",
   {"name":"LEAF_BLADE","type":"single","power":8,"requires_target":True}),
 "omanyte":  (["OMANYTE","OMASTAR"], "Uncommon",
   {"name":"ROCK_TOMB","type":"single","power":30,"requires_target":True}),
 "larvitar": (["LARVITAR","PUPITAR","TYRANITAR"], "Rare",
   {"name":"PURSUIT","type":"single","power":35,"requires_target":True}),
 "gible":    (["GIBLE","GABITE","GARCHOMP"], "Epic",
   {"name":"DRAGON_BREATH","type":"line","power":25,"requires_target":True}),
 "timburr":  (["TIMBURR","GURDURR","CONKELDURR"], "Ultra",
   {"name":"COLUMN_CRUSH","type":"single","power":50,"requires_target":True}),
}
# 1-star form ids of the existing mergeable chains (2-star, 3-star)
EXISTING_FORMS = {
 "pikachu":["pikachu","raichu","raichu"], "bulbasaur":["bulbasaur","ivysaur","venusaur"],
 "charmander":["charmander","charmeleon","charizard"], "squirtle":["squirtle","wartortle","blastoise"],
 "geodude":["geodude","graveler","golem"], "abra":["abra","kadabra","alakazam"],
 "machop":["machop","machoke","machamp"], "gastly":["gastly","haunter","gengar"],
}
DISPLAY_TYPES = {  # PAC thresholds (config/game/synergies.ts); effects come in a later round
 "BUG":[2,4,6,8], "MONSTER":[2,4,6,8], "SOUND":[2,4,6], "FOSSIL":[2,4,6],
 "BABY":[3,5,7], "DARK":[3,5,7], "FLYING":[2,4,6,8], "LIGHT":[2,3,4,5],
}
def types(r): return [r[k] for k in ("Type 1","Type 2","Type 3","Type 4") if r[k]]
def i(r,k): return int(r[k])
def ratio(a,b): return round(b/a,2)

cs = json.load(open(f"{D}/combat_stats.json"))
sy = json.load(open(f"{D}/synergies.json"))
ev_text = open(f"{D}/evolution.json").read()
ev = json.loads(ev_text)
default = ev["star_stats"]["default"]
new_blocks = {}; new_names = {}; new_forms = dict(EXISTING_FORMS)
for sid,(chain,tier,ability) in WAVE2.items():
    b = rows[chain[0]]
    cs[sid] = {"hp":i(b,"HP"),"atk":i(b,"Attack"),"defense":i(b,"Defense"),"special_defense":i(b,"Special Defense"),
               "range":i(b,"Attack Range"),"speed":i(b,"Speed"),"max_pp":i(b,"Max PP"),"ability":ability}
    sy["species_types"][sid] = types(b)
    keys = [("hp","HP"),("atk","Attack"),("defense","Defense"),("special_defense","Special Defense")]
    two = rows[chain[1]]
    blk2 = {k: ratio(i(b,c), i(two,c)) for k,c in keys}
    if len(chain) == 3:
        three = rows[chain[2]]
        blk3 = {k: ratio(i(b,c), i(three,c)) for k,c in keys}
    else:  # two-stage family: third star extends the 2-star ratios by the default 3*/2* growth
        blk3 = {k: round(blk2[k]*default["3"][k]/default["2"][k],2) for k,_ in keys}
    for k in blk3: blk3[k] = max(blk3[k], blk2[k])
    new_blocks[sid] = {"2":blk2,"3":blk3}
    nm = [c.capitalize() for c in chain]
    forms = [c.lower() for c in chain]
    if len(chain) == 2: nm.append(nm[-1]); forms.append(forms[-1])
    new_names[sid] = nm; new_forms[sid] = forms
for t,th in DISPLAY_TYPES.items():
    sy["types"][t] = {"thresholds":th,"scope":"holders","tiers":[{"name":f"{t.capitalize()} {n+1}","effects":[{"op":"display_only"}]} for n in range(len(th))]}
json.dump(cs, open(f"{D}/combat_stats.json","w"), indent=2); open(f"{D}/combat_stats.json","a").write("\n")
json.dump(sy, open(f"{D}/synergies.json","w"), indent=2); open(f"{D}/synergies.json","a").write("\n")

# economy.json: text insert so the hand layout stays
eco = open(f"{D}/economy.json").read()
if '"caterpie"' not in eco:
    add = "".join(f'    "{sid}": "{tier}",\n' for sid,(c,tier,a) in WAVE2.items())
    m = re.search(r'("unit_tiers": \{\n(?:    "[a-z]+": "[A-Za-z]+",?\n)+)', eco)
    block = m.group(1)
    lines = block.rstrip("\n").split("\n")
    if not lines[-1].endswith(","): lines[-1] += ","
    new_block = "\n".join(lines) + "\n" + add.rstrip(",\n") + "\n"
    eco = eco.replace(block, new_block)
    open(f"{D}/economy.json","w").write(eco)
json.loads(open(f"{D}/economy.json").read())

# evolution.json: text insert names, star_stats, forms
if '"caterpie"' not in ev_text:
    nm_lines = "".join(f'    "{s}": {json.dumps(n)},\n' for s,n in new_names.items())
    old = '    "gastly":     ["Gastly", "Haunter", "Gengar"]\n'
    assert old in ev_text
    ev_text = ev_text.replace(old, old.rstrip("\n") + ",\n" + nm_lines.rstrip(",\n") + "\n")
    ss = ""
    for s,b in new_blocks.items():
        f2 = ", ".join(f'"{k}": {v}' for k,v in b["2"].items()); f3 = ", ".join(f'"{k}": {v}' for k,v in b["3"].items())
        ss += f'    "{s}": {{"2": {{{f2}}},\n{" "*(len(s)+8)}"3": {{{f3}}}}},\n'
    marker = '"3": {"hp": 3.89, "atk": 2.92, "defense": 1.67, "special_defense": 1.0}}\n  }\n}'
    assert marker in ev_text
    ev_text = ev_text.replace(marker, '"3": {"hp": 3.89, "atk": 2.92, "defense": 1.67, "special_defense": 1.0}},\n' + ss.rstrip(",\n") + '\n  },\n  "forms": {\n' +
        ",\n".join(f'    "{s}": {json.dumps(f)}' for s,f in new_forms.items()) + "\n  }\n}")
    open(f"{D}/evolution.json","w").write(ev_text)
json.loads(open(f"{D}/evolution.json").read())
print("ok")
