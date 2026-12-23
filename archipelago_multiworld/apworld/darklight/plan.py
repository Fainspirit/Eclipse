"""World plans: which regions, locations and obstacles a world has. Plain Python, without Archipelago.

A plan is the one description both sides read. Pre-made worlds are plan files; generated worlds are
plans made here from the options. The game gets the plan of its run from the server.
"""
import json
import os
import pkgutil
import re
import sys
from pathlib import Path

FORMAT = 1
MAX_DUNGEONS = 8
MAX_DUNGEON_CHESTS = 12
MAX_OVERWORLD_CHESTS = 50
MAX_QUESTS = 20
MAX_SHOP_ITEMS = 20
BIOMES = ["cave", "dark_cave", "field"]
FREE_SHARE = 0.4  # Of the overworld's locations, without obstacles, so every seed can start
OBSTACLE_CHANCE = 0.5  # For the other locations


def read_data(name: str):
    return json.loads(pkgutil.get_data(__name__, name).decode("utf-8"))


ITEMS = read_data("data/items.json")
OBSTACLES = read_data("data/obstacles.json")
SPELLS = {item["gives"]["spell"]: item["name"] for item in ITEMS if "spell" in item["gives"]}


# --- Location names and ids ---
# Archipelago needs every name and id before anything is generated, so generated worlds, and the
# ones saved from them, take theirs from this fixed pool. Pre-made worlds have ids below 10000


def pool_locations() -> dict[str, int]:
    ids = {f"Overworld Chest {n}": 10000 + n for n in range(1, MAX_OVERWORLD_CHESTS + 1)}
    ids |= {f"Quest {n}": 11000 + n for n in range(1, MAX_QUESTS + 1)}
    ids |= {f"Shop Item {n}": 12000 + n for n in range(1, MAX_SHOP_ITEMS + 1)}
    for dungeon in range(1, MAX_DUNGEONS + 1):
        ids[f"Dungeon {dungeon} Reward"] = 20000 + 100 * dungeon
        ids |= {f"Dungeon {dungeon} Chest {n}": 20000 + 100 * dungeon + n for n in range(1, MAX_DUNGEON_CHESTS + 1)}
    return ids


def all_locations(premade: dict[str, dict]) -> dict[str, int]:
    ids = pool_locations()
    for plan in premade.values():
        for location in plan["locations"]:
            if location["name"] in ids or location["id"] in ids.values():
                raise ValueError(f"{plan['name']}: {location['name']} ({location['id']}) is used twice")
            ids[location["name"]] = location["id"]
    return ids


# --- Pre-made and saved worlds ---


def saved_world_folders() -> list[Path]:
    """Where the game's save_world command puts worlds on this computer."""
    if sys.platform == "win32":
        base = Path(os.environ.get("APPDATA", "")) / "Godot"
    elif sys.platform == "darwin":
        base = Path.home() / "Library/Application Support/Godot"
    else:
        base = Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share")) / "godot"
    return [base / "app_userdata/Darklight/multiworld/worlds"]


def load_world(name: str, premade: dict[str, dict], folders: list[Path]) -> dict:
    if name in premade:
        return json.loads(json.dumps(premade[name]))
    if not re.fullmatch(r"[A-Za-z0-9_-]+", name):
        raise ValueError(f"'{name}' is not a world name: use letters, digits, _ and -")
    for folder in folders:
        path = folder / f"{name}.json"
        if path.is_file():
            return json.loads(path.read_text(encoding="utf-8"))
    raise ValueError(f"There is no world '{name}'. Pre-made: {', '.join(sorted(premade))}. "
                     f"Saved ones are looked for in {', '.join(map(str, folders))}")


def check(plan: dict, location_ids: dict[str, int]):
    """Raises ValueError when the plan can't be used."""
    if plan.get("format") != FORMAT:
        raise ValueError(f"World plan has format {plan.get('format')}, expected {FORMAT}")
    known = {""}
    for region in plan["regions"]:
        if region["name"] in known or region["from"] not in known:
            raise ValueError(f"Region {region['name']} is there twice, or comes before the one it is reached from")
        known.add(region["name"])
    names = [location["name"] for location in plan["locations"]]
    if len(names) != len(set(names)):
        raise ValueError("A location is there twice")
    for location in plan["locations"]:
        if location_ids.get(location["name"]) != location["id"]:
            raise ValueError(f"Unknown location {location['name']} ({location['id']})")
        if location["region"] not in known - {""}:
            raise ValueError(f"{location['name']} is in an unknown region")
    for place in plan["regions"] + plan["locations"]:
        for obstacle in place["obstacles"]:
            if not plan["obstacles"].get(obstacle):
                raise ValueError(f"{place['name']}: nothing gets past {obstacle}")
    for ways in plan["obstacles"].values():
        for way in ways:
            if not set(way) <= set(plan["spells"]):
                raise ValueError(f"An obstacle needs a spell that isn't enabled: {way}")


def complete(plan: dict) -> dict:
    """Pre-made worlds may leave out the spells and obstacles, for all of them."""
    plan.setdefault("spells", sorted(SPELLS))
    plan.setdefault("obstacles", ways_past(plan["spells"]))
    return plan


def ways_past(spells) -> dict[str, list[list[str]]]:
    """The obstacles that can be passed with some of these spells, and how."""
    ways = {name: [way for way in ways if set(way) <= set(spells)] for name, ways in OBSTACLES.items()}
    return {name: possible for name, possible in ways.items() if possible}


def needed_spells(plan: dict) -> set[str]:
    """Every spell that some obstacle in the world can be passed with."""
    used = {obstacle for place in plan["regions"] + plan["locations"] for obstacle in place["obstacles"]}
    return {spell for obstacle in used for way in plan["obstacles"][obstacle] for spell in way}


def can_pass(plan: dict, obstacles: list[str], has_spell) -> bool:
    return all(any(all(has_spell(spell) for spell in way) for way in plan["obstacles"][obstacle]) for obstacle in obstacles)


# --- Generated worlds ---


def generate(random, *, biomes, spells, puzzle_spells: int, dungeons: int, dungeon_chests: int, overworld_chests: int,
             quests: int, shop_items: int) -> dict:
    """Decides what the world consists of, not what its rooms look like. That is up to the game."""
    ids = pool_locations()
    biomes, spells = sorted(biomes), sorted(spells)
    if not biomes:
        raise ValueError("Enable at least one biome")
    ways = ways_past(spells)
    useful = sorted({spell for possible in ways.values() for way in possible for spell in way})
    chosen = set(random.sample(useful, min(puzzle_spells, len(useful))))
    obstacles = {name: possible for name, possible in ways.items() if any(set(way) <= chosen for way in possible)}
    names = sorted(obstacles)

    def pick(most: int) -> list[str]:
        return sorted(random.sample(names, min(most, len(names))))

    regions = [{"name": f"Overworld {i}", "from": "Overworld 1" if i > 1 else "", "kind": "overworld", "biome": biome, "obstacles": []}
               for i, biome in enumerate(random.sample(biomes, len(biomes)), 1)]
    overworld = [region["name"] for region in regions]
    locations = []

    def add(name: str, region: str, kind: str, needed: list[str]):
        locations.append({"id": ids[name], "name": name, "region": region, "kind": kind, "obstacles": needed})

    outside = [(f"Overworld Chest {n}", "chest") for n in range(1, overworld_chests + 1)]
    outside += [(f"Quest {n}", "quest") for n in range(1, quests + 1)]
    outside += [(f"Shop Item {n}", "shop") for n in range(1, shop_items + 1)]
    free = set(random.sample([name for name, _ in outside], round(len(outside) * FREE_SHARE)))
    for name, kind in outside:
        add(name, random.choice(overworld), kind, [] if name in free or random.random() > OBSTACLE_CHANCE else pick(1))
    for n in range(1, dungeons + 1):
        dungeon = f"Dungeon {n}"
        regions.append({"name": dungeon, "from": random.choice(overworld), "kind": "dungeon", "biome": random.choice(biomes), "obstacles": pick(1)})
        for chest in range(1, dungeon_chests + 1):
            add(f"{dungeon} Chest {chest}", dungeon, "chest", pick(1) if random.random() < OBSTACLE_CHANCE else [])
        add(f"{dungeon} Reward", dungeon, "reward", pick(2))
    return {"format": FORMAT, "name": "generated", "spells": spells, "obstacles": obstacles, "regions": regions, "locations": locations}
