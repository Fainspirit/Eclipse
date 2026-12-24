"""The iron pillar that sparks run along. Run from the repository root"""
from PIL import Image, ImageDraw

LINE = (34, 24, 46)
IRON = [(42, 46, 74), (70, 78, 112), (108, 120, 152), (156, 170, 190), (220, 230, 238)]
SPARK = [(196, 140, 40), (255, 224, 102)]

image = Image.new("RGBA", (32, 56))
draw = ImageDraw.Draw(image)


def box(left, top, right, bottom, color):
    draw.rectangle([left, top, right, bottom], fill=(*color, 255))


def band(top, height, left, right):
    """A ring around the post, lit from the left"""
    box(left, top, right, top + height + 1, LINE)
    box(left + 1, top + 1, right - 1, top + height, IRON[2])
    box(left + 1, top + 1, right - 1, top + 1, IRON[4])
    box(right - 4, top + 2, right - 1, top + height, IRON[1])


box(9, 12, 22, 49, LINE)  # The post
box(10, 12, 21, 48, IRON[2])
box(11, 12, 13, 48, IRON[3])
box(18, 12, 21, 48, IRON[1])
box(15, 16, 16, 44, SPARK[0])  # The line that carries the current
box(15, 16, 15, 44, SPARK[1])
draw.ellipse([10, 1, 21, 12], fill=(*IRON[2], 255), outline=(*LINE, 255))
box(13, 3, 14, 5, IRON[4])
band(10, 4, 7, 24)
band(30, 3, 8, 23)
band(46, 7, 5, 26)
image.save("assets/art/iron_pillar.png")
