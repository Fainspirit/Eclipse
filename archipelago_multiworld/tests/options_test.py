"""Lets the real Archipelago generate multiworlds of many players, whose yamls have random options of every kind,
and one of another game.

Usage: python options_test.py [first number]. Needs the apworld installed (build_apworld.py --install).
Other numbers try other options. What the game refuses, such as more trinkets than places, is left out.

RANDOM generation: a test of it.
"""
import json
import random
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from live_test import ARCHIPELAGO
from plan_test import PREMADE, plans

MULTIWORLDS = 4
PLAYERS = 8
SECONDS = 240
OTHER = {"name": "Other", "game": "ChecksFinder", "ChecksFinder": {}}  # Small, and comes with Archipelago


def make_options(chance: random.Random) -> dict:
    options = {option["name"]: chance.randint(*option["range"]) for option in plans.number_options() + plans.goal_options()}
    options["goal"] = chance.choice(list(plans.GOALS))
    options["items"] = chance.choice(["shuffled", "home"])
    options["world_type"] = chance.choice(["premade", "generated"])
    options["premade_world"] = chance.choice(list(PREMADE))
    options["biomes"] = chance.sample(list(plans.BIOMES), chance.randint(1, len(plans.BIOMES)))
    options["spells"] = chance.sample(list(plans.SPELLS), chance.randint(1, len(plans.SPELLS)))
    return options


def is_possible(options: dict) -> bool:
    """For any seed, since Archipelago picks its own."""
    try:
        for seed in range(20):
            is_premade = options["world_type"] == "premade"
            plan = plans.complete(plans.load_world(options["premade_world"], PREMADE, [])) if is_premade else plans.generate(seed, options)
            plans.make_pool(plan, seed, options)
    except ValueError:
        return False
    return True


def generate(number: int) -> str:
    """What went wrong, or nothing."""
    chance = random.Random(number)
    players = [OTHER]
    while len(players) <= PLAYERS:
        options = make_options(chance)
        if is_possible(options):
            options["spells"] = [plans.SPELLS[spell] for spell in options["spells"]]
            players.append({"name": f"Player{len(players)}", "game": "Eclipse", "Eclipse": options})
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
        (Path(folder) / "players").mkdir()
        for player in players:  # JSON is YAML, too
            (Path(folder) / f"players/{player['name']}.yaml").write_text(json.dumps(player), encoding="utf-8")
        made = subprocess.run([ARCHIPELAGO / "ArchipelagoGenerate.exe", "--player_files_path", Path(folder) / "players", "--outputpath", folder],
                              stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=SECONDS)
        return "" if list(Path(folder).glob("AP_*.zip")) else (made.stdout + made.stderr)[-2500:]


def main():
    first = int(sys.argv[1]) if len(sys.argv) > 1 else 1
    numbers = range(first, first + MULTIWORLDS)
    with ThreadPoolExecutor(MULTIWORLDS) as pool:
        problems = dict(zip(numbers, pool.map(generate, numbers)))
    for number, problem in problems.items():
        print(f"Multiworld {number} of {PLAYERS} players and another game:", problem or "ok")
    print("FAILED" if any(problems.values()) else "PASSED")
    sys.exit(1 if any(problems.values()) else 0)


if __name__ == "__main__":
    main()
