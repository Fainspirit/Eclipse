"""Checks world plans without Archipelago. Run build_apworld.py first; this reads the package it wrote."""
import importlib.util
import json
import random
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

PACKAGE = Path(__file__).resolve().parents[2] / "build" / "darklight.apworld"
_folder = tempfile.TemporaryDirectory()
zipfile.ZipFile(PACKAGE).extractall(_folder.name)
_spec = importlib.util.spec_from_file_location("plan", Path(_folder.name) / "darklight/plan.py")
plans = importlib.util.module_from_spec(_spec)
sys.modules["plan"] = plans
_spec.loader.exec_module(plans)
PREMADE = {name: plans.read_data(f"worlds/{name}.json") for name in plans.read_data("worlds/index.json")}


def make(seed: int, **changes) -> dict:
    options = dict(biomes=plans.BIOMES, spells=plans.SPELLS, puzzle_spells=6, dungeons=4, dungeon_chests=5,
                   overworld_chests=20, quests=6, shop_items=6)
    return plans.generate(random.Random(seed), **(options | changes))


class PlanTest(unittest.TestCase):
    def test_premade_worlds_are_valid(self):
        for name in PREMADE:
            plans.check(plans.complete(plans.load_world(name, PREMADE, [])), plans.all_locations(PREMADE))

    def test_generated_worlds_are_valid_and_can_be_finished(self):
        for seed in range(200):
            plan = make(seed, dungeons=1 + seed % 8, puzzle_spells=1 + seed % 12)
            plans.check(plan, plans.all_locations(PREMADE))
            for place in plan["regions"] + plan["locations"]:
                self.assertTrue(plans.can_pass(plan, place["obstacles"], lambda spell: spell in plan["spells"]))
            self.assertGreaterEqual(sum(not p["obstacles"] for p in plan["locations"]), 10)

    def test_the_same_seed_makes_the_same_world(self):
        self.assertEqual(make(5), make(5))
        self.assertNotEqual(make(5), make(6))

    def test_disabled_spells_are_never_needed(self):
        for seed in range(50):
            self.assertLessEqual(plans.needed_spells(make(seed, spells=["flame", "blink"])), {"flame", "blink"})

    def test_a_world_without_puzzle_spells_has_no_obstacles(self):
        self.assertEqual(plans.needed_spells(make(1, spells=["charm"])), set())

    def test_saved_worlds_are_found(self):
        with tempfile.TemporaryDirectory() as folder:
            (Path(folder) / "mine.json").write_text(json.dumps(make(1)), encoding="utf-8")
            self.assertEqual(plans.load_world("mine", PREMADE, [Path(folder)]), make(1))
            for name in ["../mine", "other"]:
                self.assertRaises(ValueError, plans.load_world, name, PREMADE, [Path(folder)])


if __name__ == "__main__":
    unittest.main()
