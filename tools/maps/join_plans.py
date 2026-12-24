"""Puts the plans of all drawn dungeons into the world plans that the game and the apworld read.
Usage: python tools/maps/join_plans.py [--check]

STATIC generation: helps to make the drawn dungeons. What it writes is also what the randomizer shuffles
"""
import glob
import json
import os
import sys

GENERATOR = os.path.join(os.path.dirname(__file__), "..", "..", "world", "generator")


def rows(entries: list) -> str:
    return ",\n".join("\t\t" + json.dumps(entry, ensure_ascii=False) for entry in entries)


def join(name: str) -> str:
    with open(os.path.join(GENERATOR, "worlds", name + ".json"), encoding="utf8") as file:
        world = json.load(file)
    regions = [region for region in world["regions"] if not region.get("is_drawn")]
    locations = [location for location in world["locations"] if not location.get("is_drawn")]
    waiting = []
    for path in sorted(glob.glob(os.path.join(GENERATOR, "maps", name, "*.json"))):
        with open(path, encoding="utf8") as file:
            plan = json.load(file)["plan"]
        waiting += [{**region, "is_drawn": True} for region in plan["regions"]]
        # A dungeon may replace a place of the world that wasn't drawn yet
        ids = [location["id"] for location in plan["locations"]]
        names = [region["name"] for region in plan["regions"]]
        regions = [region for region in regions if region["name"] not in names]
        locations = [location for location in locations if location.get("is_drawn") or location["id"] not in ids]
        locations += [{**location, "is_drawn": True} for location in plan["locations"]]
    while waiting:  # Each after the one it is reached from
        known = {region["name"] for region in regions}
        ready = [region for region in waiting if region["from"] in known]
        if not ready:
            raise SystemExit("No way to " + ", ".join(region["name"] for region in waiting))
        regions += ready
        waiting = [region for region in waiting if region not in ready]
    ids = [location["id"] for location in locations]
    names = [location["name"] for location in locations]
    for double in {x for x in ids if ids.count(x) > 1} | {x for x in names if names.count(x) > 1}:
        raise SystemExit(f"{double} is there twice")
    head = "".join(f"\t{json.dumps(key)}: {json.dumps(value)},\n" for key, value in world.items() if key not in ("regions", "locations"))
    return f'{{\n{head}\t"regions": [\n{rows(regions)}\n\t],\n\t"locations": [\n{rows(locations)}\n\t]\n}}\n'


for folder in glob.glob(os.path.join(GENERATOR, "maps", "*", "")):
    name = os.path.basename(os.path.dirname(folder))
    path = os.path.join(GENERATOR, "worlds", name + ".json")
    joined = join(name)
    if "--check" in sys.argv:
        with open(path, encoding="utf8") as file:
            if json.load(file) != json.loads(joined):
                raise SystemExit(name + " is out of date. Run tools/maps/join_plans.py")
    else:
        with open(path, "w", encoding="utf8", newline="\n") as file:
            file.write(joined)
