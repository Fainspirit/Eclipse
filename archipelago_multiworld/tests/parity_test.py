"""Checks that the game and the apworld make the same worlds. Usage: python parity_test.py <Godot executable>

RANDOM generation: a test of it.
"""
import json
import random
import subprocess
import sys
import tempfile
from pathlib import Path

from plan_test import PREMADE, plans

PROJECT = Path(__file__).resolve().parents[2]
CASES = 300


def make_case(seed: int) -> dict:
    chance = random.Random(seed)
    options = {option["name"]: chance.randint(*option["range"]) for option in plans.number_options() + plans.goal_options()}
    options["goal"] = chance.choice(list(plans.GOALS))
    options["biomes"] = chance.sample(list(plans.BIOMES), chance.randint(1, len(plans.BIOMES)))
    options["spells"] = chance.sample(list(plans.SPELLS), chance.randint(1, len(plans.SPELLS)))
    return {"seed": chance.getrandbits(31), "options": options if seed % 10 else {}}


def make(plan: dict, seed: int, options: dict) -> dict:
    try:
        return {"plan": plan, "pool": plans.make_pool(plan, seed, options)}
    except ValueError as error:
        return {"plan": plan, "pool": {"problem": str(error)}}


def main():
    cases = [make_case(seed) for seed in range(CASES)]
    expected = [make(plans.generate(case["seed"], case["options"]), case["seed"], case["options"]) for case in cases]
    for name in ("placeholder", "old_kingdom"):
        for items in ("shuffled", "home"):
            expected.append(make(plans.complete(plans.load_world(name, PREMADE, [])), 1, {"items": items}))
    with tempfile.TemporaryDirectory() as folder:
        (Path(folder) / "cases.json").write_text(json.dumps(cases), encoding="utf-8")
        subprocess.run([sys.argv[1], "--headless", "--path", PROJECT, "-s", "archipelago_multiworld/tests/print_plans.gd", "--",
                        f"--cases={folder}/cases.json", f"--out={folder}/out.json"], timeout=60)
        made = json.loads((Path(folder) / "out.json").read_text(encoding="utf-8"))
    different = [i for i, pair in enumerate(zip(expected, made)) if pair[0] != pair[1]]
    problems = sum("problem" in case["pool"] for case in expected)
    print(f"{len(made)} worlds ({problems} refused by both), {len(different)} different", different[:10])
    sys.exit(1 if different or len(made) != len(expected) else 0)


if __name__ == "__main__":
    main()
