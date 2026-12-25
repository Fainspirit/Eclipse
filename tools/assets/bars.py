"""Draws iron bars that stop bodies but no spells: a piece seen from the front, and one of a row that runs north.
Usage: python tools/assets/bars.py"""
import os

from PIL import Image, ImageDraw

ART = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "art")
LINE, DARK, MIDDLE, LIGHT, SHINE = (24, 20, 37), (58, 68, 102), (90, 105, 136), (139, 155, 180), (192, 203, 220)
HEIGHT = 56


def rail(draw: ImageDraw.ImageDraw, top: int):
    draw.rectangle([0, top, 31, top + 6], fill=LINE)
    draw.rectangle([0, top + 1, 31, top + 2], fill=LIGHT)
    draw.rectangle([0, top + 3, 31, top + 5], fill=MIDDLE)


def upright(draw: ImageDraw.ImageDraw, left: int, top: int, bottom: int):
    draw.rectangle([left, top, left + 4, bottom], fill=LINE)
    draw.rectangle([left + 1, top, left + 1, bottom], fill=SHINE)
    draw.rectangle([left + 2, top, left + 2, bottom], fill=MIDDLE)
    draw.rectangle([left + 3, top, left + 3, bottom], fill=DARK)


front = Image.new("RGBA", (32, HEIGHT))
draw = ImageDraw.Draw(front)
for left in (2, 10, 18, 26):
    upright(draw, left, 3, HEIGHT - 2)
    draw.polygon([(left, 4), (left + 2, 0), (left + 4, 4)], fill=LIGHT, outline=LINE)
rail(draw, 8)
rail(draw, HEIGHT - 9)
front.save(os.path.join(ART, "bars.png"))

side = Image.new("RGBA", (32, HEIGHT))
draw = ImageDraw.Draw(side)
upright(draw, 14, 30, HEIGHT - 1)
draw.rectangle([13, 8, 19, 41], fill=LINE)
draw.rectangle([14, 8, 14, 40], fill=SHINE)
draw.rectangle([15, 8, 16, 40], fill=LIGHT)
draw.rectangle([17, 8, 18, 40], fill=MIDDLE)
for top in (12, 28):
    draw.polygon([(13, top + 4), (16, top - 4), (19, top + 4)], fill=LIGHT, outline=LINE)
side.save(os.path.join(ART, "bars_side.png"))
