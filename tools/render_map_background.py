#!/usr/bin/env python3
"""Render a Pokémon Auto Chess map tilemap to a single PNG background.

Supports:
  - Town: static Tiled JSON at tilesets/Town/town.json
  - Dungeon maps (e.g. MagmaCavern3): DesignTiled JSON from initTilemap
    (generate with tools/gen_pac_tilemap.mts against a PAC checkout)

Upstream (keldaanCommunity/pokemonAutoChess @ ccfb377):
  - Town: app/public/src/assets/tilesets/Town/{town.json,tileset.png}
  - Dungeons: app/public/src/assets/tilesets/<MapName>/ + /tilemap/:map
  - Drawn at scale 2 with nearest filtering (game-scene.ts setMap)

Usage:
  python3 tools/render_map_background.py \\
    --pac-root /path/to/pokemonAutoChess \\
    --map MagmaCavern3 \\
    --tilemap /tmp/MagmaCavern3.tiled.json \\
    --out godot/assets/backgrounds/magma_cavern3.png
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

from PIL import Image


def _tileset_for_gid(tilesets: list[dict], gid: int) -> dict | None:
    chosen = None
    for ts in tilesets:
        if gid >= ts["firstgid"]:
            chosen = ts
    return chosen


def _should_draw_layer(name: str, animated_frames: bool) -> bool:
    if "_frame" not in name:
        return True
    if not animated_frames:
        return name.endswith("_frame0")
    return True


def render_tiled(
    tilemap: dict,
    tileset_dir: Path,
    scale: int,
    animated_frames: bool,
) -> Image.Image:
    tile_w = tilemap["tilewidth"]
    tile_h = tilemap["tileheight"]
    map_w = tilemap["width"]
    map_h = tilemap["height"]
    tilesets = tilemap["tilesets"]

    images: dict[str, Image.Image] = {}
    for ts in tilesets:
        path = tileset_dir / ts["image"]
        images[ts["name"]] = Image.open(path).convert("RGBA")

    out = Image.new("RGBA", (map_w * tile_w, map_h * tile_h), (0, 0, 0, 0))

    for layer in tilemap["layers"]:
        if layer.get("type") != "tilelayer" or not layer.get("visible", True):
            continue
        if not _should_draw_layer(layer["name"], animated_frames):
            continue
        opacity = float(layer.get("opacity", 1.0))
        data = layer["data"]
        for index, gid in enumerate(data):
            if gid == 0:
                continue
            ts = _tileset_for_gid(tilesets, gid)
            if ts is None:
                continue
            local_id = gid - ts["firstgid"]
            columns = ts["columns"]
            sx = (local_id % columns) * tile_w
            sy = (local_id // columns) * tile_h
            tile = images[ts["name"]].crop((sx, sy, sx + tile_w, sy + tile_h))
            if opacity < 1.0:
                alpha = tile.split()[3].point(lambda a, o=opacity: int(a * o))
                tile.putalpha(alpha)
            x = (index % map_w) * tile_w
            y = (index // map_w) * tile_h
            out.alpha_composite(tile, (x, y))

    if scale != 1:
        out = out.resize(
            (out.width * scale, out.height * scale),
            resample=Image.Resampling.NEAREST,
        )
    return out


def resolve_tilemap(pac_root: Path, map_name: str, tilemap_path: Path | None) -> tuple[dict, Path]:
    tileset_dir = pac_root / "app/public/src/assets/tilesets" / map_name
    if map_name == "Town":
        path = tileset_dir / "town.json"
        return json.loads(path.read_text()), tileset_dir
    if tilemap_path is None:
        raise SystemExit(
            f"Dungeon map {map_name} needs --tilemap (DesignTiled JSON from initTilemap)"
        )
    return json.loads(tilemap_path.read_text()), tileset_dir


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pac-root", type=Path, required=True)
    parser.add_argument("--map", required=True, help="Map name, e.g. Town or MagmaCavern3")
    parser.add_argument("--tilemap", type=Path, help="DesignTiled JSON for dungeon maps")
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--scale", type=int, default=2, help="Phaser uses 2 (default)")
    parser.add_argument(
        "--all-anim-frames",
        action="store_true",
        help="Composite every animation frame layer (default: static + frame0 only)",
    )
    args = parser.parse_args()

    tilemap, tileset_dir = resolve_tilemap(args.pac_root, args.map, args.tilemap)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    image = render_tiled(tilemap, tileset_dir, args.scale, args.all_anim_frames)
    image.save(args.out)
    print(f"Wrote {args.out} ({image.width}x{image.height}) map={args.map}")


if __name__ == "__main__":
    main()
