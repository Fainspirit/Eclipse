"""Helps to draw a new dungeon by script. The JSON file is what counts: once it is good, the script is thrown away
and later changes are made in the file.

    from draw import Room, save
    hall = Room("Hall", (0, 0), 26, 18)            # all rock at first
    hall.fill(".", 2, 4, 23, 14).fill("~", 5, 6, 8, 9)   # symbols of data/symbols.json
    hall.raise_ground(1, 10, 6, 17, 14)
    hall.add("torch", 4, 5, "West", glow=96.0)     # placeholder_torch.tscn, named, with properties
    hall.add("gate", 12, 2, links={"triggers": ["West", "Cellar/Plate"]}, stays_open=True)
    hall.enter("Stairs", "stairwell", 21, 6, "Cellar/Stairs")
    hall.locations[1040] = (5, 5)
    save("02_eastern_palace.json", {"name": ..., "at": ..., "plan": ..., "areas": ..., "solution": [...]}, [hall])

STATIC generation: helps to make the drawn dungeons. Never runs in the game
"""
import json
import os

FOLDER = os.path.join(os.path.dirname(__file__), "..", "..", "world", "generator", "maps", "old_kingdom")


class Room:
    def __init__(self, name: str, at: tuple, width: int, height: int, **more):
        self.name, self.at, self.more = name, at, more  # more: `is_dark`, `below`, `below_offset` and so on
        self.rows = [["#"] * width for _ in range(height)]
        self.heights = [[" "] * width for _ in range(height)]
        self.bodies, self.locations, self.guardians, self.entrances, self.location_details = [], {}, {}, {}, {}

    def fill(self, symbol: str, left: int, top: int, right: int = None, bottom: int = None):
        self._write(self.rows, symbol, left, top, right, bottom)
        return self

    def raise_ground(self, level: int, left: int, top: int, right: int = None, bottom: int = None):
        self._write(self.heights, str(level), left, top, right, bottom)
        return self

    def add(self, scene: str, x: int, y: int, name: str = "", links: dict = None, **properties):
        body = {"scene": "placeholder_" + scene, "at": [x, y]}
        body.update({key: value for key, value in (("name", name), ("with", properties), ("links", links)) if value})
        self.bodies.append(body)

    def enter(self, name: str, scene: str, x: int, y: int, to: str):
        self.entrances[name] = {"scene": "placeholder_" + scene, "at": [x, y], "to": to}

    def data(self) -> dict:
        data = {"name": self.name, "at": list(self.at), **self.more, "rows": ["".join(row) for row in self.rows]}
        if any(level != " " for row in self.heights for level in row):
            data["heights"] = ["".join(row).rstrip() for row in self.heights]
        data["bodies"] = self.bodies
        for key in ("locations", "guardians", "location_details"):
            if getattr(self, key):
                data[key] = {str(id): list(value) if isinstance(value, tuple) else value for id, value in getattr(self, key).items()}
        if self.entrances:
            data["entrances"] = self.entrances
        return data

    @staticmethod
    def _write(grid: list, symbol: str, left: int, top: int, right: int, bottom: int):
        for y in range(top, (top if bottom is None else bottom) + 1):
            for x in range(left, (left if right is None else right) + 1):
                grid[y][x] = symbol


def save(file_name: str, dungeon: dict, rooms: list):
    with open(os.path.join(FOLDER, file_name), "w", encoding="utf8", newline="\n") as file:
        file.write(_dump({**dungeon, "rooms": [room.data() for room in rooms]}) + "\n")


def _dump(value, depth: int = 0) -> str:
    """One line for each row, body and step"""
    tabs = "\t" * depth
    if isinstance(value, dict) and (depth < 3 or "rows" in value):
        lines, ends = [json.dumps(key) + ": " + _dump(entry, depth + 1) for key, entry in value.items()], "{}"
    elif isinstance(value, list) and value and (depth < 3 or isinstance(value[0], dict) or isinstance(value[0], str) and len(value) > 4):
        lines, ends = [_dump(entry, depth + 1) for entry in value], "[]"
    else:
        return json.dumps(value, ensure_ascii=False)
    return ends[0] + "\n" + ",\n".join(tabs + "\t" + line for line in lines) + "\n" + tabs + ends[1]
