"""The mana heart, a dragon heart in blue, piles of golden scales, and the bushes that the sword cuts, out of pictures that are there.
Usage: python tools/assets/mana_heart.py
"""
import colorsys
import math
import os

from PIL import Image

ART = "assets/art"
SCALE = 20  # Pixels of a frame
PILES = {5: [(-5, 1), (5, 1), (0, -3)], 10: [(-7, 2), (7, 2), (0, 3), (-4, -3), (4, -3), (0, -8)]}
PILE = 32
SMALL = 48  # Pixels of a frame of flying leaves
BERRIES = {"field": ((190, 40, 90), (255, 150, 180)), "desert": ((200, 60, 40), (255, 190, 90)), "swamp": ((120, 60, 170), (210, 160, 250)),
           "volcano": ((220, 80, 20), (255, 210, 90)), "winter": ((190, 30, 50), (255, 130, 130))}


def save(picture, name):
    path = os.path.join(ART, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    picture.save(path)


def mana_heart():
    picture = Image.open(f"{ART}/dragon_heart/idle.png").convert("RGBA")
    for y in range(picture.height):
        for x in range(picture.width):
            r, g, b, a = picture.getpixel((x, y))
            hue, light, much = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
            if not a or much < 0.25 or 0.09 < hue < 0.8:
                continue  # The gold and the outline stay
            r, g, b = colorsys.hls_to_rgb(0.6, min(1, light * 1.05), much)
            picture.putpixel((x, y), (round(r * 255), round(g * 255), round(b * 255), a))
    save(picture, "mana_heart/idle.png")


def piles():
    strip = Image.open(f"{ART}/golden_scale/idle.png").convert("RGBA")
    frames = strip.width // SCALE
    for count, places in PILES.items():
        picture = Image.new("RGBA", (PILE * frames, PILE))
        for frame in range(frames):
            for i, (x, y) in enumerate(sorted(places, key=lambda place: place[1])):
                one = strip.crop(((frame + i * 2) % frames * SCALE, 0, (frame + i * 2) % frames * SCALE + SCALE, SCALE))
                picture.alpha_composite(one, (PILE * frame + (PILE - SCALE) // 2 + x, (PILE - SCALE) // 2 + 4 + y))
        save(picture, f"golden_scales_{count}/idle.png")


def bushes():
    """Those of the edge of forests, with berries, so they look like something to cut"""
    for land, (dark, bright) in BERRIES.items():
        strip = Image.open(f"{ART}/{land}_trees.png").convert("RGBA").crop((0, 104, 128, 136))
        for i in range(4):
            for x, y in ((9, 12), (18, 9), (22, 17), (13, 19), (6, 18)):
                place = (32 * i + x + i % 2 * 2, y)
                if strip.getpixel(place)[3] < 255 or strip.getpixel((place[0] + 1, place[1] + 1))[3] < 255:
                    continue
                for dx, dy, color in ((0, 0, bright), (1, 0, dark), (0, 1, dark), (1, 1, dark)):
                    strip.putpixel((place[0] + dx, place[1] + dy), color + (255,))
        save(strip, f"bushes/{land}.png")
        color = strip.getpixel((16, 14))
        leaves = Image.new("RGBA", (SMALL * 5, SMALL))
        for frame in range(5):
            for k in range(9):
                way = k * 0.7 + 0.3
                far = 3 + frame * (2 + k % 3)
                x, y = round(SMALL / 2 + math.cos(way) * far), round(SMALL / 2 + math.sin(way) * far * 0.7 + frame)
                for dx in range(2 if frame < 4 else 1):
                    if 0 <= x + dx < SMALL and 0 <= y < SMALL:
                        leaves.putpixel((SMALL * frame + x + dx, y), color if k % 2 else tuple(min(255, c + 40) for c in color[:3]) + (255,))
        save(leaves, f"bushes/{land}_leaves.png")


mana_heart()
piles()
bushes()
