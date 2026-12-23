"""Archipelago world for Darklight. Built and installed by build_apworld.py, which adds the data files."""
from BaseClasses import Item, ItemClassification, Location, Region
from Options import OptionError
from worlds.AutoWorld import World

from . import plan as plans
from .options import Goal, DarklightOptions, WorldType

PREMADE = {name: plans.read_data(f"worlds/{name}.json") for name in plans.read_data("worlds/index.json")}
GEMSTONE = "Gemstone"
TRINKET = "Trinket"
HEART = "Dragon Heart"
FILLER = "Golden Scale"
HEARTS = 2


class DarklightItem(Item):
    game = "Darklight"


class DarklightLocation(Location):
    game = "Darklight"


class DarklightWorld(World):
    """A half-dragon girl explores fields and caves with sword, roll and spells."""
    game = "Darklight"
    options_dataclass = DarklightOptions
    options: DarklightOptions
    item_name_to_id = {item["name"]: item["id"] for item in plans.ITEMS}
    location_name_to_id = plans.all_locations(PREMADE)
    item_name_groups = {"Spells": set(plans.SPELLS.values())}

    plan: dict
    goal_item: str
    goal_count: int

    def generate_early(self):
        try:
            self.plan = self._make_plan()
            plans.check(self.plan, self.location_name_to_id)
        except (ValueError, KeyError) as error:
            raise OptionError(f"{self.player_name}: {error}") from error
        self.needed = {plans.SPELLS[spell] for spell in plans.needed_spells(self.plan)}
        if self.options.goal == Goal.option_gemstones:
            rewards = sum(location["kind"] == "reward" for location in self.plan["locations"])
            if rewards == 0:
                raise OptionError(f"{self.player_name}: this world has no dungeon rewards, so its goal can't be gemstones")
            self.goal_item, self.goal_count = GEMSTONE, min(self.options.gemstones_required.value, rewards)
        else:
            self.goal_item, self.goal_count = TRINKET, self.options.trinkets_required.value

    def _make_plan(self) -> dict:
        options = self.options
        if options.world_type == WorldType.option_premade:
            return plans.complete(plans.load_world(str(options.premade_world.value), PREMADE, plans.saved_world_folders()))
        enabled = {spell for spell, name in plans.SPELLS.items() if name in options.spells.value}
        return plans.generate(
            self.random, biomes=options.biomes.value, spells=enabled, puzzle_spells=options.puzzle_spells.value,
            dungeons=options.dungeon_count.value, dungeon_chests=options.dungeon_chests.value,
            overworld_chests=options.overworld_chests.value, quests=options.quests.value, shop_items=options.shop_items.value)

    def create_regions(self):
        menu = Region(self.origin_region_name, self.player, self.multiworld)
        self.multiworld.regions.append(menu)
        regions = {"": menu}
        for data in self.plan["regions"]:
            region = Region(data["name"], self.player, self.multiworld)
            self.multiworld.regions.append(region)
            regions[data["from"]].connect(region, rule=self._rule(data["obstacles"]))
            regions[data["name"]] = region
        for data in self.plan["locations"]:
            region = regions[data["region"]]
            location = DarklightLocation(self.player, data["name"], data["id"], region)
            location.access_rule = self._rule(data["obstacles"])
            region.locations.append(location)
            if data["kind"] == "reward" and self.goal_item == GEMSTONE:
                location.place_locked_item(self.create_item(GEMSTONE))

    def _rule(self, obstacles: list[str]):
        return lambda state: plans.can_pass(self.plan, obstacles, lambda spell: state.has(plans.SPELLS[spell], self.player))

    def create_items(self):
        room = len(self.multiworld.get_unfilled_locations(self.player))
        trinkets = 0
        if self.goal_item == TRINKET:
            trinkets = max(self.goal_count, self.options.trinkets_available.value)
        must_fit = sorted(self.needed) + [TRINKET] * trinkets
        if len(must_fit) > room:
            raise OptionError(f"{self.player_name}: {len(must_fit)} needed items don't fit in {room} locations")
        others = sorted(plans.SPELLS[spell] for spell in self.plan["spells"] if plans.SPELLS[spell] not in self.needed)
        self.random.shuffle(others)
        fitting = room - len(must_fit)
        for name in others[fitting:]:  # Known from the start, so no spell is missing
            self.multiworld.push_precollected(self.create_item(name))
        pool = must_fit + others[:fitting]
        pool += [HEART] * min(HEARTS, room - len(pool))
        pool += [FILLER] * (room - len(pool))
        self.multiworld.itempool += [self.create_item(name) for name in pool]

    def set_rules(self):
        self.multiworld.completion_condition[self.player] = lambda state: state.has(self.goal_item, self.player, self.goal_count)

    def create_item(self, name: str) -> DarklightItem:
        if name in (GEMSTONE, TRINKET):
            # Trinkets are many and open nothing, so balancing would only move them around
            kind = ItemClassification.progression_skip_balancing
        elif name in plans.SPELLS.values():
            kind = ItemClassification.progression if name in getattr(self, "needed", plans.SPELLS.values()) else ItemClassification.useful
        else:
            kind = ItemClassification.useful if name == HEART else ItemClassification.filler
        return DarklightItem(name, kind, self.item_name_to_id[name], self.player)

    def get_filler_item_name(self) -> str:
        return FILLER

    def fill_slot_data(self) -> dict:
        return {"plan": self.plan, "goal": {"item": self.goal_item, "count": self.goal_count}}
