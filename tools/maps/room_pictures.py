"""Pictures of whole rooms of a drawn dungeon, with a grid of cell numbers.
Usage: python tools/maps/room_pictures.py <godot> <part of the dungeon's file name> <folder for the pictures>

STATIC generation: helps to make the drawn dungeons. Never runs in the game
"""
import glob
import os
import subprocess
import sys

from PIL import Image, ImageDraw

godot, part, folder = sys.argv[1:]
folder = os.path.abspath(folder)
os.makedirs(folder, exist_ok=True)
for old in glob.glob(os.path.join(glob.escape(folder), "*@*.png")):
    os.remove(old)
subprocess.run([godot, "--audio-driver", "Dummy", "--fixed-fps", "60", "--path", ".", "-s", "debug/tests/dungeon_test.gd", "--", f"--dungeon={part}",
                "--only=solved", "--pictures", f"--shots={folder}"], stdout=subprocess.DEVNULL, timeout=150)
rooms = {}
for file in glob.glob(os.path.join(glob.escape(folder), "*@*.png")):
    name, corner = os.path.basename(file)[:-4].split("@")
    rooms.setdefault(name, []).append((tuple(int(n) for n in corner.split(",")), file))
for name, parts in rooms.items():
    pictures = [(corner, Image.open(file).convert("RGB").resize((480, 360), Image.NEAREST)) for corner, file in parts]
    size = [max(corner[i] + picture.size[i] for corner, picture in pictures) for i in (0, 1)]
    whole = Image.new("RGB", size)
    for corner, picture in sorted(pictures, key=lambda pair: pair[0]):
        whole.paste(picture, corner)
    draw = ImageDraw.Draw(whole)
    for x in range(0, size[0], 160):
        draw.text((x + 2, 1), str(x // 32), fill=(255, 255, 0))
    for y in range(0, size[1], 160):
        draw.text((2, y + 1), str(y // 32), fill=(255, 255, 0))
    whole.save(os.path.join(folder, name + ".png"))
for _, file in sum(rooms.values(), []):
    os.remove(file)
print(sorted(rooms))
