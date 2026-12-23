from dataclasses import dataclass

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
    default = "placeholder"


class Goal(Choice):
    """gemstones: clear dungeons, each of which holds one.
    trinkets: find enough of the trinkets shuffled into the multiworld."""
    display_name = "Goal"
    option_gemstones = 0
    option_trinkets = 1
    default = 0


class GemstonesRequired(Range):
    """For the gemstones goal. No more than the world has."""
    display_name = "Gemstones Required"
    range_start = 1
    range_end = plan.MAX_DUNGEONS
    default = 3


class TrinketsRequired(Range):
    """For the trinkets goal."""
    display_name = "Trinkets Required"
    range_start = 1
    range_end = 50
    default = 5


class TrinketsAvailable(Range):
    """For the trinkets goal: how many there are. At least as many as are required."""
    display_name = "Trinkets Available"
    range_start = 1
    range_end = 60
    default = 8


class Biomes(OptionSet):
    """For generated: what the areas and dungeons look like."""
    display_name = "Biomes"
    valid_keys = plan.BIOMES
    default = frozenset(plan.BIOMES)


class Spells(OptionSet):
    """For generated: the spells that exist in this run."""
    display_name = "Spells"
    valid_keys = sorted(plan.SPELLS.values())
    default = frozenset(plan.SPELLS.values())


class PuzzleSpells(Range):
    """For generated: how many of the spells puzzles and dungeons are built around."""
    display_name = "Puzzle Spells"
    range_start = 1
    range_end = 12
    default = 6


class DungeonCount(Range):
    """For generated."""
    display_name = "Dungeon Count"
    range_start = 1
    range_end = plan.MAX_DUNGEONS
    default = 4


class DungeonChests(Range):
    """For generated: chests in each dungeon, besides its reward."""
    display_name = "Chests per Dungeon"
    range_start = 1
    range_end = plan.MAX_DUNGEON_CHESTS
    default = 5


class OverworldChests(Range):
    """For generated: chests outside dungeons, such as in caves."""
    display_name = "Overworld Chests"
    range_start = 10
    range_end = plan.MAX_OVERWORLD_CHESTS
    default = 20


class QuestCount(Range):
    """For generated: quests that give an item."""
    display_name = "Quests"
    range_start = 0
    range_end = plan.MAX_QUESTS
    default = 6


class ShopItems(Range):
    """For generated: items sold in shops."""
    display_name = "Shop Items"
    range_start = 0
    range_end = plan.MAX_SHOP_ITEMS
    default = 6


@dataclass
class DarklightOptions(PerGameCommonOptions):
    world_type: WorldType
    premade_world: PremadeWorld
    goal: Goal
    gemstones_required: GemstonesRequired
    trinkets_required: TrinketsRequired
    trinkets_available: TrinketsAvailable
    biomes: Biomes
    spells: Spells
    puzzle_spells: PuzzleSpells
    dungeon_count: DungeonCount
    dungeon_chests: DungeonChests
    overworld_chests: OverworldChests
    quests: QuestCount
    shop_items: ShopItems
    start_inventory_from_pool: StartInventoryPool
