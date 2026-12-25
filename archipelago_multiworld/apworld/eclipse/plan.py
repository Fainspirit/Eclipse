"""World plans: which regions, locations and obstacles a world has. Plain Python, without Archipelago.

A plan is the one description of a world that everything reads. The content comes from the files in
the game's world/generator/data; this only knows how to combine them. generate and make_pool do exactly
what world_generator.gd does in the game, so a seed gives the same world in both. parity_test.py
checks that: change them together.

RANDOM generation: makes or shuffles worlds, for the randomizer and multiworlds.
"""
import json
import os
import pkgutil
import re
import sys
from pathlib import Path

FORMAT = 1
AREA_STEP = 100  # Between the ids of the same location in two areas


def read_data(name: str):
    return json.loads(pkgutil.get_data(__name__, name).decode("utf-8"))


AREAS = read_data("data/areas.json")
BIOMES = {biome["name"]: biome for biome in read_data("data/biomes.json")}
FEATURES = read_data("data/features.json")
GOALS = {goal["name"]: goal for goal in read_data("data/goals.json")}
ITEMS = read_data("data/items.json")
OBSTACLES = read_data("data/obstacles.json")
SPELLS = {item["gives"]["spell"]: item["name"] for item in ITEMS if "spell" in item["gives"]}


def number_options() -> list[dict]:
    """Of generated worlds. Every option in the data becomes one in the yaml and in the game."""
    return read_data("data/options.json") + [part["option"] for part in AREAS + FEATURES if "option" in part]


def goal_options() -> list[dict]:
    return [goal[key] for goal in GOALS.values() for key in ("required", "available") if key in goal]


class Random:
    """The same simple numbers as generator_random.gd in the game."""

    def __init__(self, seed: int):
        self.state = seed % 2147483646 + 1
        for _ in range(4):
            self.below(1)

    def below(self, limit: int) -> int:
        self.state = self.state * 48271 % 2147483647
        return self.state % limit

    def pick(self, values: list):
        return values[self.below(len(values))]

    def sample(self, values: list, count: int) -> list:
        """In random order."""
        rest = list(values)
        return [rest.pop(self.below(len(rest))) for _ in range(min(count, len(rest)))]


# --- Location names and ids ---
# Archipelago needs every name and id before anything is generated, so generated worlds, and the
# ones saved from them, take theirs from this fixed pool. Pre-made worlds have ids below 10000


def location_of(feature: dict, area: int, number: int) -> tuple[str, int]:
    """Number 0 is for features that are there once."""
    name = feature["location"].replace("{area}", str(area)).replace("{n}", str(number))
    return name, feature["first_id"] + (AREA_STEP * area if feature.get("in_each") else 0) + number


def pool_locations() -> dict[str, int]:
    most_areas = {area["name"]: area["option"]["range"][1] if "option" in area else len(BIOMES) for area in AREAS}
    ids = {}
    for feature in FEATURES:
        for area in range(1, most_areas[feature["area"]] + 1) if feature.get("in_each") else [0]:
            for number in range(1, feature["option"]["range"][1] + 1) if "option" in feature else [0]:
                name, id_ = location_of(feature, area, number)
                if name in ids or id_ in ids.values():
                    raise ValueError(f"features.json: {name} ({id_}) is used twice")
                ids[name] = id_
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
    return [base / "app_userdata/Eclipse/worlds"]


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
    if "obstacles" not in plan:
        plan["obstacles"] = {**ways_past(plan["spells"]), **{f"with_{spell}": [[spell]] for spell in plan["spells"]}}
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


def generate(seed: int, options: dict) -> dict:
    """Decides what the world consists of, not what its rooms look like. That is up to the game.

    Options are biomes, spells and the number options, by name. Missing ones are at their default.
    """
    random = Random(seed)
    biomes = sorted(options.get("biomes", BIOMES))
    spells = sorted(options.get("spells", SPELLS))
    numbers = {option["name"]: min(max(options.get(option["name"], option["default"]), option["range"][0]), option["range"][1])
               for option in number_options()}
    if not biomes:
        raise ValueError("Enable at least one biome")
    ways = ways_past(spells)
    useful = sorted({spell for possible in ways.values() for way in possible for spell in way})
    chosen = set(random.sample(useful, numbers["puzzle_spells"]))
    obstacles = {name: ways[name] for name in sorted(ways) if any(set(way) <= chosen for way in ways[name])}
    names = list(obstacles)

    regions, areas = [], {}
    for area in AREAS:
        fitting = [biome for biome in biomes if area["name"] in BIOMES[biome]["areas"]] or biomes
        if "option" in area:
            looks = [random.pick(fitting) for _ in range(numbers[area["option"]["name"]])]
        else:
            looks = random.sample(fitting, len(fitting))  # One area of each
        areas[area["name"]] = here = []
        for i, biome in enumerate(looks, 1):
            name = area["region"].replace("{area}", str(i))
            before = random.pick(areas[area["from"]]) if area["from"] else here[0] if here else ""
            regions.append({"name": name, "from": before, "kind": area["name"], "biome": biome,
                            "obstacles": sorted(random.sample(names, area["obstacles"]))})
            here.append(name)

    locations = []
    for feature in FEATURES:
        here = areas[feature["area"]]
        count = numbers[feature["option"]["name"]] if "option" in feature else 1
        for area in range(1, len(here) + 1) if feature.get("in_each") else [0]:
            free = random.sample(list(range(count)), (count * feature["free_percent"] + 50) // 100)
            for i in range(count):
                name, id_ = location_of(feature, area, i + 1 if "option" in feature else 0)
                region = here[area - 1] if area else random.pick(here)
                is_blocked = i not in free and random.below(100) < feature["obstacle_percent"]
                locations.append({"id": id_, "name": name, "region": region, "kind": feature["kind"],
                                  "obstacles": sorted(random.sample(names, feature["obstacles"])) if is_blocked else []})
    return {"format": FORMAT, "name": "generated", "seed": seed, "spells": spells, "obstacles": obstacles,
            "regions": regions, "locations": locations}


def make_pool(plan: dict, seed: int, options: dict) -> dict:
    """What goes into a world's locations. Options are the goal, the goals' numbers, and items: at home they
    lie where the plan says, else shuffled.

    goal: item, count. pool: item names, one for each location that isn't locked or a home. locked: location
    ids that hold the goal's item. homes: ids and their items. start: items known from the start, as they didn't fit.
    """
    random = Random(seed)
    goal = GOALS[options.get("goal", next(iter(GOALS)))]
    count = options.get(goal["required"]["name"], goal["required"]["default"])
    needed = sorted(SPELLS[spell] for spell in needed_spells(plan))
    pool = list(needed)
    locked = []
    if "locked_at" in goal:
        locked = [location["id"] for location in plan["locations"] if location["kind"] == goal["locked_at"]]
        if not locked:
            raise ValueError(f"This world has no {goal['locked_at']}, so its goal can't be {goal['name']}")
        count = min(count, len(locked))
    else:
        pool += [goal["item"]] * max(count, options.get(goal["available"]["name"], goal["available"]["default"]))
    homes = []
    if options.get("items") == "home":
        homes = [{"id": location["id"], "item": location["home"]} for location in plan["locations"]
                 if "home" in location and location["id"] not in locked]
    at_home = [home["item"] for home in homes]
    # From the start, so whatever a run puts into a place that can only be left with its item, she gets out
    known = [item["name"] for item in ITEMS if item.get("starts_shuffled")] if options.get("items") != "home" else []
    pool = [name for name in pool if name not in at_home + known]
    room = len(plan["locations"]) - len(locked) - len(homes)
    if len(pool) > room:
        raise ValueError(f"{len(pool)} needed items don't fit in {room} locations")
    others = sorted(SPELLS[spell] for spell in plan["spells"] if SPELLS[spell] not in needed + at_home + known)
    others = random.sample(others, len(others))
    fitting = room - len(pool)
    pool += others[:fitting]
    for item in ITEMS:
        pool += [item["name"]] * min(item.get("in_pool", 0), room - len(pool))
    treat = next(item["name"] for item in ITEMS if "in_pool" in item)  # More of it where nothing else is left for shops
    useful = sum(name not in needed and name != goal["item"] for name in pool)
    shops = sum(is_without_filler(location) and location["id"] not in [home["id"] for home in homes] for location in plan["locations"])
    pool += [treat] * min(shops - useful, room - len(pool))
    while len(pool) < room:
        pool.append(_pick_filler(random))
    return {"goal": {"item": goal["item"], "count": count}, "pool": pool, "locked": locked, "homes": homes,
            "start": known + others[fitting:]}


def is_without_filler(location: dict) -> bool:
    """Whether golden scales make no sense there, such as in a shop"""
    return any(feature["kind"] == location["kind"] and feature.get("has_no_filler") for feature in FEATURES)


def filler_names() -> list[str]:
    return [item["name"] for item in ITEMS if item.get("is_filler")]


def _pick_filler(random: "Random") -> str:
    fillers = [item for item in ITEMS if item.get("is_filler")]
    left = random.below(sum(item["share"] for item in fillers))
    for item in fillers:
        left -= item["share"]
        if left < 0:
            return item["name"]
    return ""
