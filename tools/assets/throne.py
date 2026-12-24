"""The throne of the Castle Keep, in the colors of the other dungeon objects. Run from the repository root"""
from PIL import Image, ImageDraw

LINE = (27, 22, 46)
GOLD = [(90, 50, 30), (146, 92, 36), (204, 146, 46), (240, 196, 80), (255, 236, 150)]
RED = [(60, 16, 48), (108, 28, 56), (160, 44, 64), (204, 68, 72)]
ROCK = [(58, 58, 85), (86, 90, 116), (122, 128, 150), (162, 169, 184), (206, 214, 220)]

image = Image.new("RGBA", (32, 64))
draw = ImageDraw.Draw(image)


def box(x0, y0, x1, y1, color):
    draw.rectangle([x0, y0, x1, y1], fill=(*color, 255))


# A tall back with a pointed top
draw.polygon([(6, 46), (6, 12), (15, 2), (16, 2), (25, 12), (25, 46)], fill=(*GOLD[2], 255), outline=(*LINE, 255))
draw.polygon([(10, 40), (10, 15), (15, 9), (16, 9), (21, 15), (21, 40)], fill=(*RED[2], 255), outline=(*LINE, 255))
box(11, 16, 12, 39, RED[3])
box(19, 16, 20, 39, RED[1])
box(8, 13, 8, 44, GOLD[3])
box(23, 13, 23, 44, GOLD[1])
for x in (4, 24):  # Posts with knobs
    box(x, 24, x + 3, 50, LINE)
    box(x + 1, 25, x + 2, 49, GOLD[3])
    draw.ellipse([x - 1, 19, x + 4, 25], fill=(*GOLD[2], 255), outline=(*LINE, 255))
    box(x + 1, 21, x + 1, 21, GOLD[4])
box(14, 5, 17, 6, GOLD[4])
box(15, 12, 16, 14, GOLD[4])
box(5, 40, 26, 50, LINE)  # Seat and cushion
box(6, 41, 25, 44, RED[2])
box(6, 41, 25, 41, RED[3])
box(6, 45, 25, 49, GOLD[2])
box(6, 45, 25, 45, GOLD[4])
box(6, 49, 25, 49, GOLD[1])
box(2, 51, 29, 61, LINE)  # Stone step
box(3, 52, 28, 54, ROCK[3])
box(3, 52, 28, 52, ROCK[4])
box(3, 55, 28, 60, ROCK[2])
box(3, 59, 28, 60, ROCK[1])
box(7, 41, 9, 43, RED[1])  # Where someone sat for a long time
image.save("assets/art/throne.png")
