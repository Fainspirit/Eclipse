"""Prints rooms of the Old Kingdom as text, with everything the drawn dungeons add to them: rows, heights and bodies.
Usage: python tools/maps/room_text.py <room> ...

STATIC generation: helps to make the drawn dungeons. Never runs in the game
"""
import glob
import json
import sys

MAP = "world/generator/maps/old_kingdom"


def read(file): return json.load(open(file, encoding="utf8"))


def lay(room, patch):
    x, y = patch["at"]
    for layer in ("rows", "heights"):
        if layer not in patch: continue
        lines = room.setdefault(layer, [])
        while len(lines) < len(room["rows"]): lines.append("")
        for row, line in enumerate(patch[layer], y):
            cells = list(lines[row].ljust(len(room["rows"][0])))
            for column, symbol in enumerate(line, x):
                if symbol != " ": cells[column] = symbol
            lines[row] = "".join(cells)


def add(room, more):
    for key, value in more.items():
        if key == "patches":
            for patch in value: lay(room, patch)
        elif isinstance(value, list): room.setdefault(key, []).extend(value)
        elif isinstance(value, dict): room.setdefault(key, {}).update(value)
        else: room[key] = value


def load():
    dungeons = [read(file) for file in sorted(glob.glob(MAP + "/*.json"))]
    rooms = {room["name"]: room for data in [read(MAP + ".json")] + dungeons for room in data["rooms"]}
    for dungeon in dungeons:
        for name, more in dungeon.get("adds", {}).items(): add(rooms[name], more)
    return rooms


def show(room):
    width = len(room["rows"][0])
    print("==", room["name"], room["at"], room.get("biome", ""))
    print("   " + "".join(str(x // 10 % 10) for x in range(width)))
    print("   " + "".join(str(x % 10) for x in range(width)))
    for y, line in enumerate(room["rows"]): print("%2d %s" % (y, line))
    for y, line in enumerate(room.get("heights", [])):
        if line.strip(): print("heights %2d %s" % (y, line))
    for body in room.get("bodies", []): print(" ", body["scene"], body["at"], body.get("name", ""), json.dumps(body.get("with", {})))
    for key in ("locations", "location_details", "entrances", "locks", "guardians"):
        if room.get(key): print(" ", key, json.dumps(room[key]))


def main():
    if len(sys.argv) < 2: sys.exit(__doc__)
    rooms = load()
    for name in sys.argv[1:]: show(rooms[name])


main()
