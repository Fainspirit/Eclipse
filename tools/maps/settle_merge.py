"""Settles the conflicts in the world's map after merging a drawn dungeon: keeps ours, takes out the rooms the dungeon
replaces, leads their doors to it, raises the version and joins the plans.
Usage: python tools/maps/settle_merge.py OldRoom[,OldRoom] ["OldRoom/Entrance=NewRoom/WayOut" ...]   ("" when no room goes)

STATIC generation: helps to make the drawn dungeons. Never runs in the game
"""
import json
import re
import subprocess
import sys

MAP = "world/generator/maps/old_kingdom.json"
PLAN = "world/generator/worlds/old_kingdom.json"


def without_room(text, name):
    start = text.index('\t\t{"name": "%s", ' % name)
    end = start + re.search(r"\n\t\t\]\},?\n", text[start:]).end()
    was_last = not text[start:end].rstrip().endswith(",")
    before = text[:start].rstrip().rstrip(",") + "\n" if was_last else text[:start]
    return before + text[end:]


def main():
    if len(sys.argv) < 2: sys.exit(__doc__)
    if subprocess.run(["git", "ls-files", "-u", "--", MAP, PLAN], capture_output=True, text=True, check=True).stdout:
        for file in (MAP, PLAN): subprocess.run(["git", "checkout", "--ours", "--", file], check=True)
    text = open(MAP, encoding="utf8").read()
    for name in filter(None, sys.argv[1].split(",")): text = without_room(text, name)
    for pair in sys.argv[2:]:
        old, new = ('"%s"' % place for place in pair.split("="))
        if text.count(old) != 1: sys.exit("%s is there %d times" % (old, text.count(old)))
        text = text.replace(old, new)
    text = re.sub(r'"version": (\d+)', lambda found: '"version": %d' % (int(found[1]) + 1), text, count=1)
    json.loads(text)
    open(MAP, "w", encoding="utf8", newline="\n").write(text)
    subprocess.run([sys.executable, "tools/maps/join_plans.py"], check=True)


main()
