"""What is missing from the front of the Castle Keep: empty flagpoles, fallen stones and a torn chain, in the colors of
the other dungeon objects. Run from the repository root"""
from PIL import Image, ImageDraw

LINE = (27, 22, 46, 255)
ROCK = [(58, 58, 85, 255), (86, 90, 116, 255), (122, 128, 150, 255), (162, 169, 184, 255), (206, 214, 220, 255)]
IRON = [(42, 46, 74, 255), (70, 78, 112, 255), (108, 120, 152, 255), (156, 170, 190, 255), (220, 230, 238, 255)]
GOLD = [(146, 92, 36, 255), (204, 146, 46, 255), (240, 196, 80, 255)]
RED = (160, 44, 64, 255)


def flagpole():
    image = Image.new("RGBA", (32, 64))
    draw = ImageDraw.Draw(image)
    draw.rectangle([9, 54, 22, 62], fill=ROCK[2], outline=LINE)
    draw.rectangle([10, 55, 21, 56], fill=ROCK[4])
    draw.rectangle([14, 6, 17, 55], fill=IRON[2], outline=LINE)
    draw.line([(15, 7), (15, 54)], fill=IRON[3])
    draw.ellipse([12, 1, 19, 8], fill=GOLD[1], outline=LINE)
    draw.point((14, 3), fill=GOLD[2])
    draw.rectangle([14, 10, 24, 12], fill=GOLD[0], outline=LINE)  # The arm that held the banner
    draw.polygon([(19, 13), (22, 13), (21, 19), (20, 16)], fill=RED, outline=LINE)  # A rag of it
    draw.line([(18, 9), (20, 30), (18, 48)], fill=ROCK[3])  # The rope
    return image


def rubble():
    image = Image.new("RGBA", (32, 32))
    draw = ImageDraw.Draw(image)
    for x, y, w, h in ((3, 12, 14, 10), (15, 8, 13, 11), (11, 19, 15, 10)):
        draw.polygon([(x + 2, y), (x + w - 1, y + 1), (x + w, y + h - 2), (x + w - 3, y + h), (x, y + h - 1)],
                     fill=ROCK[2], outline=LINE)
        draw.polygon([(x + 3, y + 1), (x + w - 2, y + 2), (x + w - 4, y + 4), (x + 2, y + 4)], fill=ROCK[3])
        draw.line([(x + 2, y + h - 2), (x + w - 3, y + h - 1)], fill=ROCK[1])
    for x, y in ((3, 26), (28, 22), (7, 7), (26, 28)):
        draw.rectangle([x, y, x + 2, y + 1], fill=ROCK[3], outline=LINE)
    return image


def chain():
    image = Image.new("RGBA", (32, 32))
    draw = ImageDraw.Draw(image)
    for i, (x, y) in enumerate(((2, 20), (7, 17), (12, 16), (17, 18), (22, 21))):
        box = [x, y, x + 7, y + 4] if i % 2 == 0 else [x + 1, y + 1, x + 6, y + 3]
        draw.ellipse(box, outline=LINE, width=3)
        draw.ellipse([box[0] + 1, box[1] + 1, box[2] - 1, box[3] - 1], outline=IRON[3])
    draw.line([(29, 24), (31, 22)], fill=IRON[4])  # Where it tore
    return image


for name, picture in (("flagpole", flagpole()), ("rubble", rubble()), ("chain", chain())):
    picture.save("assets/art/%s.png" % name)
