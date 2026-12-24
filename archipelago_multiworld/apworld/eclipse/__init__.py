"""Archipelago world for Eclipse. Built and installed by build_apworld.py, which adds the data files.

RANDOM generation: makes or shuffles worlds, for the randomizer and multiworlds.
"""
from BaseClasses import Item, ItemClassification, Location, Region
from Options import OptionError
from worlds.AutoWorld import World

from . import plan as plans
from .options import EclipseOptions, WorldType

PREMADE = {name: plans.read_data(f"worlds/{name}.json") for name in plans.read_data("worlds/index.json")}
GOAL_ITEMS = {goal["item"] for goal in plans.GOALS.values()}


class EclipseItem(Item):
    game = "Eclipse"


class EclipseLocation(Location):
    game = "Eclipse"


class EclipseWorld(World):
    """A half-dragon girl explores fields and caves with sword, roll and spells."""
    game = "Eclipse"
    options_dataclass = EclipseOptions
    options: EclipseOptions
    item_name_to_id = {item["name"]: item["id"] for item in plans.ITEMS}
    location_name_to_id = plans.all_locations(PREMADE)
    item_name_groups = {"Spells": set(plans.SPELLS.values())}

    plan: dict
    contents: dict  # See plan.make_pool

    def generate_early(self):
        seed = self.random.getrandbits(31)
        try:
            self.plan = self._make_plan(seed)
            plans.check(self.plan, self.location_name_to_id)
            self.contents = plans.make_pool(self.plan, seed, {
                "goal": self.options.goal.current_key,
                "items": self.options.items.current_key,
                **{option["name"]: self._number(option["name"]) for option in plans.goal_options()}})
        except (ValueError, KeyError) as error:
            raise OptionError(f"{self.player_name}: {error}") from error
        self.needed = {plans.SPELLS[spell] for spell in plans.needed_spells(self.plan)}

    def _make_plan(self, seed: int) -> dict:
        options = self.options
        if options.world_type == WorldType.option_premade:
            return plans.complete(plans.load_world(str(options.premade_world.value), PREMADE, plans.saved_world_folders()))
        return plans.generate(seed, {
            "biomes": options.biomes.value,
            "spells": [spell for spell, name in plans.SPELLS.items() if name in options.spells.value],
            **{option["name"]: self._number(option["name"]) for option in plans.number_options()}})

    def _number(self, option_name: str) -> int:
        return getattr(self.options, option_name).value

    def create_regions(self):
        homes = {home["id"]: home["item"] for home in self.contents["homes"]}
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
            location = EclipseLocation(self.player, data["name"], data["id"], region)
            location.access_rule = self._rule(data["obstacles"])
            if plans.is_without_filler(data):  # Another game's filler is fine
                location.item_rule = lambda item: item.player != self.player or item.name not in plans.filler_names()
            region.locations.append(location)
            if data["id"] in self.contents["locked"]:
                location.place_locked_item(self.create_item(self.contents["goal"]["item"]))
            elif data["id"] in homes:
                location.place_locked_item(self.create_item(homes[data["id"]]))

    def _rule(self, obstacles: list[str]):
        return lambda state: plans.can_pass(self.plan, obstacles, lambda spell: state.has(plans.SPELLS[spell], self.player))

    def create_items(self):
        for name in self.contents["start"]:
            self.multiworld.push_precollected(self.create_item(name))
        self.multiworld.itempool += [self.create_item(name) for name in self.contents["pool"]]

    def set_rules(self):
        goal = self.contents["goal"]
        self.multiworld.completion_condition[self.player] = lambda state: state.has(goal["item"], self.player, goal["count"])

    def create_item(self, name: str) -> EclipseItem:
        if name in GOAL_ITEMS:
            # They open nothing, so balancing would only move them around
            kind = ItemClassification.progression_skip_balancing
        elif name in getattr(self, "needed", plans.SPELLS.values()):
            kind = ItemClassification.progression
        else:
            kind = ItemClassification.filler if name in plans.filler_names() else ItemClassification.useful
        return EclipseItem(name, kind, self.item_name_to_id[name], self.player)

    def get_filler_item_name(self) -> str:
        return self.random.choice(plans.filler_names())

    def fill_slot_data(self) -> dict:
        return {"plan": self.plan, "goal": self.contents["goal"], "hints": self._hints()}

    def _hints(self) -> dict:
        """What people and plaques in the game can say: where each needed spell is, and what is at each location."""
        spells, places = {}, {}
        for spell in plans.needed_spells(self.plan):
            found = self.multiworld.find_item_locations(plans.SPELLS[spell], self.player)
            if found:
                spells[spell] = {"item": found[0].item.name, "location": found[0].address, "place": found[0].name, "player": self._other(found[0].player)}
        for location in self.multiworld.get_filled_locations(self.player):
            places[str(location.address)] = {"item": location.item.name, "player": self._other(location.item.player)}
        return {"spells": spells, "places": places}

    def _other(self, player: int) -> str:
        """Empty for this game's own player."""
        return "" if player == self.player else self.multiworld.get_player_name(player)
