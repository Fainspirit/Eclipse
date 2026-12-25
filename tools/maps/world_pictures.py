"""One picture with many whole rooms of the Old Kingdom beside each other, such as all of a land or a dungeon.
Usage: python tools/maps/world_pictures.py <godot> <folder for the pictures> <room or part of a dungeon's file name> ...
Opens a window for a minute to take pictures of every room; with "-" instead of <godot> it uses those in the folder.

STATIC generation: helps to make the drawn dungeons. Never runs in the game
"""
import glob
import json
import math
import os
import subprocess
import sys

from PIL import Image

MAP = "world/generator/maps/old_kingdom.json"
VIEW = (480, 360)
TILE = 32
COLUMNS = 4
SIZE = (470, 380)


def rooms_of(file): return json.load(open(file, encoding="utf8"))["rooms"]


def picture_of(room, folder):
    size = [len(room["rows"][0]) * TILE, len(room["rows"]) * TILE]
    across, down = (math.ceil(size[i] / VIEW[i]) for i in (0, 1))
    whole = Image.new("RGB", size)
    for k in range(across * down):
        shot = Image.open(os.path.join(folder, "%s_%d.png" % (room["name"], k))).convert("RGB").resize(VIEW, Image.NEAREST)
        parts = ((k % across, across), (k // across, down))
        corner = [round(min(max((n + 0.5) * size[i] / count - VIEW[i] / 2, 0), size[i] - VIEW[i])) for i, (n, count) in enumerate(parts)]
        whole.paste(shot, corner)
    whole.thumbnail(SIZE, Image.LANCZOS)
    return whole


def main():
    if len(sys.argv) < 4: sys.exit(__doc__)
    godot, folder, wanted = sys.argv[1], os.path.abspath(sys.argv[2]), sys.argv[3:]
    os.makedirs(folder, exist_ok=True)
    if godot != "-":
        subprocess.run([godot, "--audio-driver", "Dummy", "--fixed-fps", "60", "--path", ".", "-s", "debug/tests/builder_test.gd", "--", "--only=drawn_map", "--shots=" + folder], capture_output=True)
    rooms = [room for room in rooms_of(MAP) if room["name"] in wanted]
    for file in sorted(glob.glob(MAP[:-5] + "/*.json")):
        is_wanted = any(part in os.path.basename(file) for part in wanted)
        rooms += [room for room in rooms_of(file) if is_wanted or room["name"] in wanted]
    if not rooms: sys.exit("No such rooms")
    sheet = Image.new("RGB", (COLUMNS * (SIZE[0] + 6), math.ceil(len(rooms) / COLUMNS) * (SIZE[1] + 6)))
    for i, room in enumerate(rooms): sheet.paste(picture_of(room, folder), (i % COLUMNS * (SIZE[0] + 6), i // COLUMNS * (SIZE[1] + 6)))
    sheet.save(os.path.join(folder, "sheet.png"))
    print(os.path.join(folder, "sheet.png"), [room["name"] for room in rooms])


main()
