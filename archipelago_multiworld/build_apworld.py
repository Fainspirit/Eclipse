"""Packs the Archipelago world with its data. Usage: python build_apworld.py [--install]

Writes build/eclipse.apworld in the project; --install also copies it to Archipelago's custom_worlds.

RANDOM generation: makes or shuffles worlds, for the randomizer and multiworlds.
"""
import json
import os
import shutil
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
GENERATOR = HERE.parent / "world" / "generator"  # Shared with the game
TARGET = HERE.parent / "build" / "eclipse.apworld"
CUSTOM_WORLDS = Path(os.environ.get("ProgramData", "")) / "Archipelago" / "custom_worlds"


def main():
    TARGET.parent.mkdir(exist_ok=True)
    worlds = sorted((GENERATOR / "worlds").glob("*.json"))
    with zipfile.ZipFile(TARGET, "w", zipfile.ZIP_DEFLATED) as package:
        for path in sorted((HERE / "apworld/eclipse").iterdir()):
            if path.is_file():
                package.write(path, f"eclipse/{path.name}")
        for path in sorted((GENERATOR / "data").glob("*.json")):
            package.write(path, f"eclipse/data/{path.name}")
        for path in worlds:
            package.write(path, f"eclipse/worlds/{path.name}")
        package.writestr("eclipse/worlds/index.json", json.dumps([path.stem for path in worlds]))
    print("Wrote", TARGET)
    if "--install" in sys.argv:
        if not CUSTOM_WORLDS.is_dir():
            sys.exit(f"Archipelago isn't installed at {CUSTOM_WORLDS.parent}")
        print("Installed", shutil.copy(TARGET, CUSTOM_WORLDS))


if __name__ == "__main__":
    main()
