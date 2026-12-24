"""Adds the pools of puddles to every tile sheet: one set of shapes per row, several rows to pick from.
The colors come from the single puddle that every sheet has. Run it again after adding a sheet."""
import glob
import math
import random

from PIL import Image

TILE, HALF = 32, 16
FIRST_ROW, VARIANTS = 50, 4
OLD = (7, 13)
TOP, SIDE = 7, 4  # How far from the edge of the tile the water begins, wherever it meets other quarters
SHAPES = ["full", "across", "upright", "outer", "inner", "alone"]


def bend(chance, depth):
    """A soft line of offsets that is 0 and level at both ends"""
    height = chance.uniform(-depth, depth)
    return [math.sin(math.pi * i / 15) ** 2 * height for i in range(16)]


def quarter(shape, chance):
    """Which pixels are wet, from the outer corner of the tile inwards"""
    across, upright = bend(chance, 2.6), bend(chance, 2.2)
    wobble = bend(chance, 0.13)

    def is_wet(u, v):
        u, v = min(max(u, 0), 15), min(max(v, 0), 15)
        if shape == "full": return True
        if shape == "across": return v >= TOP + across[u]
        if shape == "upright": return u >= SIDE + upright[v]
        angle = math.atan2(15.5 - v, 15.5 - u) if shape == "outer" else math.atan2(v + 0.5, u + 0.5)
        reach = 1 + wobble[min(15, round(angle / (math.pi / 2) * 15))]
        if shape == "outer": return math.hypot((15.5 - u) / (16 - SIDE), (15.5 - v) / (16 - TOP)) <= reach
        return math.hypot((u + 0.5) / SIDE, (v + 0.5) / TOP) >= reach
    return is_wet


def alone(number):
    """Which pixels of a whole tile are wet: spilled water that ran together, with drops beside it.
    Every spot is x, y, half its width and half its height"""
    spots = [
        [(12, 14, 8, 5), (20, 18, 8, 5), (15, 21, 5, 3), (26, 9, 2, 1.5)],
        [(17, 13, 6, 4), (11, 18, 7, 5), (21, 20, 6, 3), (4, 11, 2, 1.5), (27, 25, 2.5, 1.5)],
        [(19, 15, 9, 6), (10, 19, 5, 3), (24, 21, 4, 2.5), (6, 25, 2, 1.5)],
        [(11, 13, 6, 3.5), (18, 17, 9, 5), (12, 21, 5, 2.5), (24, 8, 3, 2)],
    ][number]
    return lambda x, y: sum(1 / (((x + 0.5 - at[0]) / at[2]) ** 2 + ((y + 0.5 - at[1]) / at[3]) ** 2 + 0.001) ** 2 for at in spots) >= 1


def tile(shape, chance, colors, number):
    water, rim, lit_water, lit_rim, deep, glint = colors
    quarters = {(x, y): quarter(shape, chance) for x in (0, 1) for y in (0, 1)}
    is_wet_alone = alone(number)
    picture = Image.new("RGBA", (TILE, TILE))
    for y in range(TILE):
        for x in range(TILE):
            right, low = x >= HALF, y >= HALF
            is_wet_in = quarters[right, low]

            def is_wet(dx, dy):
                px, py = x + dx, y + dy
                if shape == "alone": return is_wet_alone(px, py)
                return is_wet_in(TILE - 1 - px if right else px, TILE - 1 - py if low else py)
            if is_wet(0, 0):
                if not is_wet(0, -1) or not is_wet(0, -2) or not is_wet(-1, 0): color = deep
                elif not is_wet(0, 1) or not is_wet(1, 0): color = lit_water
                else: color = water
            elif is_wet(0, 1) or is_wet(1, 0): color = rim
            elif is_wet(0, -1) or is_wet(-1, 0): color = lit_rim
            else: continue
            picture.putpixel((x, y), color)
    for _ in range(chance.choice([1, 1, 2])):
        x, y, length = chance.choice([2, 5, 18, 21]), chance.choice([12, 14, 18, 20]), chance.randint(3, 7)
        spots = [(x + i, y) for i in range(length)]
        if all(picture.getpixel(spot) == water for spot in spots):
            for i, spot in enumerate(spots): picture.putpixel(spot, glint if i < 2 else lit_water)
    return picture


def main():
    for file in sorted(glob.glob("assets/art/*_tiles.png")):
        if "placeholder" in file: continue
        old = Image.open(file).convert("RGBA")
        single = old.crop((OLD[0] * TILE, OLD[1] * TILE, (OLD[0] + 1) * TILE, (OLD[1] + 1) * TILE))
        colors = [color for _, color in sorted(single.getcolors(), reverse=True) if color[3]][:6]
        sheet = Image.new("RGBA", (old.width, (FIRST_ROW + VARIANTS) * TILE))
        sheet.paste(old.crop((0, 0, old.width, FIRST_ROW * TILE)))
        chance = random.Random(7)
        for row in range(VARIANTS):
            for i, shape in enumerate(SHAPES): sheet.paste(tile(shape, chance, colors, row), (i * TILE, (FIRST_ROW + row) * TILE))
        sheet.save(file)


if __name__ == "__main__":
    main()
