"""The pressure plate that even light things press: the usual one in pale wood, with a feather on it. Run from the
repository root"""
import os

from PIL import Image

FROM, TO = "assets/art/pressure_plate", "assets/art/light_plate"
FEATHER = ["......##", "...####.", "..###.#.", ".###.##.", ".#.###..", ".####...", "#.......", "#......."]
LINE, PALE = (42, 26, 48, 255), (255, 250, 234, 255)
WOOD = {  # The metal of the usual one, darkest first
    (106, 52, 52): (58, 82, 92), (160, 92, 44): (84, 132, 136), (184, 108, 48): (96, 148, 148), (200, 100, 44): (84, 132, 136),
    (216, 146, 60): (132, 184, 176), (240, 154, 56): (132, 184, 176), (244, 200, 96): (184, 222, 206), (252, 208, 88): (184, 222, 206),
    (255, 240, 184): (226, 246, 230), (255, 240, 164): (226, 246, 230)}

os.makedirs(TO, exist_ok=True)
for name in ("off", "on"):
    image = Image.open(f"{FROM}/{name}.png").convert("RGBA")
    for y in range(image.height):
        for x in range(image.width):
            color = image.getpixel((x, y))
            if color[:3] in WOOD:
                image.putpixel((x, y), (*WOOD[color[:3]], 255))
    top = 9 if name == "off" else 11
    for y, row in enumerate(FEATHER):
        for x, dot in enumerate(row):
            if dot == "#":
                image.putpixel((10 + x, top + y), PALE)
                if image.getpixel((11 + x, top + y))[:3] != PALE[:3]:
                    image.putpixel((11 + x, top + y), LINE)
    image.save(f"{TO}/{name}.png")
