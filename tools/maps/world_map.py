"""One picture of all the land outside of a drawn world, one pixel per art pixel, without the HUD and the player.
Usage: python tools/maps/world_map.py <godot> <picture to write> [name of the world, else old_kingdom]
Opens a window for a minute. Leaves out what is inside: caves, houses and dungeons

STATIC generation: helps to make the drawn maps. Never runs in the game
"""
import glob
import os
import subprocess
import sys
import tempfile

from PIL import Image

VIEW = (480, 360)


def main():
    if len(sys.argv) not in (3, 4): sys.exit(__doc__)
    godot, target = sys.argv[1:3]
    world = sys.argv[3] if len(sys.argv) == 4 else "old_kingdom"
    with tempfile.TemporaryDirectory() as folder:
        run = subprocess.run([godot, "--audio-driver", "Dummy", "--fixed-fps", "60", "--path", ".", "-s", "tools/maps/world_map.gd", "--",
                              "--world=" + world, "--shots=" + folder.replace(os.sep, "/")], capture_output=True, text=True, timeout=600)
        shots = [([int(n) for n in os.path.basename(file)[:-4].split("_")], file) for file in glob.glob(os.path.join(glob.escape(folder), "*.png"))]
        if run.returncode or not shots: sys.exit("No complete pictures:\n" + run.stdout + run.stderr)
        start = [min(corner[i] for corner, _ in shots) for i in (0, 1)]
        end = [max(corner[i] for corner, _ in shots) + VIEW[i] for i in (0, 1)]
        whole = Image.new("RGB", (end[0] - start[0], end[1] - start[1]))
        for corner, file in sorted(shots):
            with Image.open(file) as shot:
                whole.paste(shot.convert("RGB").resize(VIEW, Image.NEAREST), (corner[0] - start[0], corner[1] - start[1]))
    whole.save(target)
    print(target, whole.size, len(shots), "pictures")


main()
