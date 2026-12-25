"""The ragged edge of a land's floor where another land begins: one tile per Shape of `GroundVisual`, solid where the floor stays.
Usage: python tools/assets/land_mask.py
"""
import math

from PIL import Image

TILE = 32
ACROSS = [round(6 + 2.6 * math.sin(x * math.tau / TILE + 0.6) + 1.7 * math.sin(3 * x * math.tau / TILE) + (x * 7 % 5 == 0)) for x in range(TILE)]
UPRIGHT = [round(6 + 2.4 * math.sin(y * math.tau / TILE + 2) + 1.8 * math.sin(3 * y * math.tau / TILE + 1) + (y * 7 % 5 == 1)) for y in range(TILE)]


def is_in(shape, x, y):
    beside, above = min(x, TILE - 1 - x), min(y, TILE - 1 - y)  # To the nearest edges
    side, top = UPRIGHT[y], ACROSS[x]
    if shape == 1:
        return above >= top
    if shape == 2:
        return beside >= side
    if shape == 3:
        return above >= top and beside >= side and (above - top) + (beside - side) >= 4
    if shape == 4:
        return above >= top or beside >= side or above + beside >= top + side - 3
    return True


picture = Image.new("RGBA", (TILE * 5, TILE))
for shape in range(5):
    for y in range(TILE):
        for x in range(TILE):
            if is_in(shape, x, y):
                picture.putpixel((shape * TILE + x, y), (255, 255, 255, 255))
picture.save("assets/art/land_mask.png")
