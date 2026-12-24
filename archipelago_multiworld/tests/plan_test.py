"""Checks world plans without Archipelago. Run build_apworld.py first; this reads the package it wrote.

RANDOM generation: a test of it.
"""
import importlib.util
import json
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

PACKAGE = Path(__file__).resolve().parents[2] / "build" / "eclipse.apworld"
_folder = tempfile.TemporaryDirectory()
zipfile.ZipFile(PACKAGE).extractall(_folder.name)
_spec = importlib.util.spec_from_file_location("plan", Path(_folder.name) / "eclipse/plan.py")
plans = importlib.util.module_from_spec(_spec)
sys.modules["plan"] = plans
_spec.loader.exec_module(plans)
PREMADE = {name: plans.read_data(f"worlds/{name}.json") for name in plans.read_data("worlds/index.json")}


def make(seed: int, **options) -> dict:
    return plans.generate(seed, options)


class PlanTest(unittest.TestCase):
    def test_premade_worlds_are_valid(self):
        for name in PREMADE:
            plans.check(plans.complete(plans.load_world(name, PREMADE, [])), plans.all_locations(PREMADE))

    def test_the_readme_names_every_option(self):
        text = (Path(__file__).resolve().parents[1] / "README.md").read_text(encoding="utf-8")
        for option in plans.number_options() + plans.goal_options():
            self.assertIn(f"`{option['name']}`", text)

    def test_plans_have_the_rules_of_the_drawn_dungeons(self):
        script = Path(__file__).resolve().parents[2] / "tools/maps/join_plans.py"
        checked = subprocess.run([sys.executable, script, "--check"], capture_output=True, text=True)
        self.assertEqual(checked.returncode, 0, checked.stderr)

    def test_items_at_home_lie_there(self):
        plan = plans.complete(plans.load_world("old_kingdom", PREMADE, []))
        contents = plans.make_pool(plan, 1, {"items": "home"})
        homes = {home["item"] for home in contents["homes"]}
        self.assertIn("Flame", homes)
        self.assertFalse(homes & set(contents["pool"] + contents["start"]))
        self.assertEqual(len(contents["pool"] + contents["homes"] + contents["locked"]), len(plan["locations"]))

    def test_generated_worlds_are_valid_and_can_be_finished(self):
        for seed in range(200):
            plan = make(seed, dungeon_count=1 + seed % 8, puzzle_spells=1 + seed % 12)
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

    def test_new_data_needs_no_code(self):
        plans.BIOMES["swamp"] = {"name": "swamp", "areas": ["overworld", "tower"]}
        plans.AREAS.append({"name": "tower", "region": "Tower {area}", "from": "dungeon", "obstacles": 1,
                            "option": {"name": "tower_count", "title": "", "description": "", "range": [1, 3], "default": 2}})
        plans.FEATURES.append({"kind": "fishing", "area": "tower", "in_each": True, "location": "Tower {area} Fish {n}", "first_id": 30000,
                               "free_percent": 0, "obstacle_percent": 50, "obstacles": 1,
                               "option": {"name": "fish", "title": "", "description": "", "range": [1, 9], "default": 4}})
        try:
            plan = make(3)
            plans.check(plan, plans.all_locations(PREMADE))
            self.assertEqual(sum(location["kind"] == "fishing" for location in plan["locations"]), 8)
            self.assertEqual({region["biome"] for region in plan["regions"] if region["kind"] == "tower"}, {"swamp"})
        finally:
            del plans.BIOMES["swamp"]
            plans.AREAS.pop()
            plans.FEATURES.pop()

    def test_pools_fill_the_world(self):
        for seed in range(100):
            for goal in plans.GOALS:
                plan = make(seed, overworld_chests=20)
                contents = plans.make_pool(plan, seed, {"goal": goal})
                self.assertEqual(len(contents["pool"]) + len(contents["locked"]), len(plan["locations"]))
                spells = [name for name in contents["pool"] + contents["start"] if name in plans.SPELLS.values()]
                self.assertEqual(sorted(spells), sorted(plans.SPELLS.values()))
                useful = sum(name not in plans.filler_names() for name in contents["pool"])
                self.assertGreaterEqual(useful, sum(location["kind"] == "shop" for location in plan["locations"]))

    def test_saved_worlds_are_found(self):
        with tempfile.TemporaryDirectory() as folder:
            (Path(folder) / "mine.json").write_text(json.dumps(make(1)), encoding="utf-8")
            self.assertEqual(plans.load_world("mine", PREMADE, [Path(folder)]), make(1))
            for name in ["../mine", "other"]:
                self.assertRaises(ValueError, plans.load_world, name, PREMADE, [Path(folder)])


if __name__ == "__main__":
    unittest.main()
