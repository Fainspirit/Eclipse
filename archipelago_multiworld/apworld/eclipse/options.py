"""The yaml's options. All but the first few are made from the game's data files.

RANDOM generation: makes or shuffles worlds, for the randomizer and multiworlds.
"""
from dataclasses import make_dataclass

from Options import Choice, FreeText, OptionSet, PerGameCommonOptions, Range, StartInventoryPool

from . import plan


class WorldType(Choice):
    """premade: shuffle the items of the world named in premade_world.
    generated: make up a new world for this seed, from the options below it."""
    display_name = "World Type"
    option_premade = 0
    option_generated = 1
    default = 0


class PremadeWorld(FreeText):
    """For premade: a world that comes with the game, or one saved with the game's save_world command."""
    display_name = "Premade World"
    default = "old_kingdom"


class Items(Choice):
    """For premade: home leaves every spell in the dungeon, quest or shop made for it, where the world has one.
    shuffled: they can be anywhere, also in other games."""
    display_name = "Items"
    option_shuffled = 0
    option_home = 1
    default = 0


class Biomes(OptionSet):
    """For generated: what the areas and dungeons look like."""
    display_name = "Biomes"
    valid_keys = sorted(plan.BIOMES)
    default = frozenset(plan.BIOMES)


class Spells(OptionSet):
    """For generated: the spells that exist in this run."""
    display_name = "Spells"
    valid_keys = sorted(plan.SPELLS.values())
    default = frozenset(plan.SPELLS.values())


def _make(name: str, base: type, description: str, **values) -> type:
    class_name = "".join(word.capitalize() for word in name.split("_"))
    return type(base)(class_name, (base,), {"__doc__": description, "__module__": __name__, **values})


def _make_range(option: dict, prefix="") -> type:
    return _make(option["name"], Range, prefix + option["description"], display_name=option["title"],
                 range_start=option["range"][0], range_end=option["range"][1], default=option["default"])


Goal = _make("goal", Choice, "\n".join(f"{name}: {goal['description']}" for name, goal in plan.GOALS.items()),
             display_name="Goal", default=0, **{f"option_{name}": i for i, name in enumerate(plan.GOALS)})

EclipseOptions = make_dataclass("EclipseOptions", [
    ("world_type", WorldType),
    ("premade_world", PremadeWorld),
    ("items", Items),
    ("goal", Goal),
    *((option["name"], _make_range(option)) for option in plan.goal_options()),
    ("biomes", Biomes),
    ("spells", Spells),
    *((option["name"], _make_range(option, "For generated: ")) for option in plan.number_options()),
    ("start_inventory_from_pool", StartInventoryPool),
], bases=(PerGameCommonOptions,))
