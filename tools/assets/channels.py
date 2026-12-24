"""Channels in the floor: the groove with what flows in it, what lies under and on it, rails and the reset stone.
Run from the repository root. Draws assets/art/channels/*.png; --sheet <file> also puts a look at all of it, on several
floors, into that file
"""
import math, os, sys
from PIL import Image, ImageDraw

ART = 'assets/art/channels/'
T = 32
LINE = (27, 22, 46, 255)
def c(h): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (255,)
LIP, LIP_D, BED, BED_D = c('b8b4c0'), c('6c6880'), c('2e2a44'), c('1d1a30')
WATER = [c('2c68c0'), c('3c8ce0'), c('78c4f0'), c('d8f4ff')]
ENERGY = [c('b07018'), c('f0b830'), c('ffe468'), c('ffffe0')]
ICE = [c('78b8d8'), c('b8e8f4'), c('f0ffff')]
BRASS = [c('7c4028'), c('b06c30'), c('dc9c3c'), c('f4c85c'), c('fff0a8')]
STONE = [c('3a3a55'), c('565a74'), c('7a8096'), c('a2a9b8'), c('ced6dc')]

def img(w=T, h=T):
    im = Image.new('RGBA', (w, h)); return im, ImageDraw.Draw(im)
def R(d, x0, y0, x1, y1, col): d.rectangle([x0, y0, x1, y1], fill=col)

def arms(mask, half):
    """Rectangles of width 2 * half from the middle to each side the mask joins, both ends included"""
    a, b = 16 - half, 15 + half
    out = [(a, a, b, b)]
    for bit, box in enumerate([(a, 0, b, a), (b, a, 31, b), (a, b, b, 31), (0, a, a, b)]):
        if mask & 1 << bit: out.append(box)
    return out

def along(mask):
    """Every arm as a function of the distance from the middle and the offset across, to a pixel"""
    ways = [(0, -1), (1, 0), (0, 1), (-1, 0)]
    for bit, (dx, dy) in enumerate(ways):
        if mask & 1 << bit:
            yield lambda s, o, dx=dx, dy=dy: (int(math.floor(15.5 + dx * s + abs(dy) * o)), int(math.floor(15.5 + dy * s + abs(dx) * o)))

def groove(mask, row):
    im, d = img()
    if not mask: return im
    for half, col in ((8, LINE), (7, LIP), (5, LIP_D), (4, BED)):
        for x0, y0, x1, y1 in arms(mask, half):
            # nothing darker across the sides that lead on
            x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, 31), min(y1, 31)
            R(d, x0, y0, x1, y1, col)
    for x0, y0, x1, y1 in arms(mask, 4): R(d, x0, y0, x1, y0 if y0 > 0 and x1 - x0 < 12 else y0, BED_D)
    for x0, y0, x1, y1 in arms(mask, 4): R(d, x0, y0, x1, y1, BED)
    if row == 0: return im
    colors = WATER if row < 5 else ENERGY if row < 9 else None
    for x0, y0, x1, y1 in arms(mask, 4 if row < 5 or row == 9 else 3): R(d, x0, y0, x1, y1, ICE[1] if colors is None else colors[1])
    def dot(x, y, col):
        if 0 <= x < T and 0 <= y < T: im.putpixel((x, y), col)
    for k, arm in enumerate(along(mask)):
        if row < 5: # ripples that travel outward, two to an arm
            f = row - 1
            for s in range(f * 2 + 1, 17, 8):
                for o, col in ((-2, WATER[2]), (-1, WATER[3]), (0, WATER[2])): dot(*arm(s + (o == -1), o), col)
                dot(*arm(s + 4, 2), WATER[0]); dot(*arm(s + 4, 1), WATER[0])
        elif row < 9: # a jagged spark that travels
            f = row - 5
            for s in range(0, 17):
                o = [-1, 0, 1, 0][(s - f * 2) % 4]
                dot(*arm(s, o), ENERGY[3]); dot(*arm(s, o + 1), ENERGY[2])
        else: # cracks in ice
            for s, o in ((3, -2), (4, -1), (5, -1), (6, 0), (10, 2), (11, 1), (12, 1), (13, 0)): dot(*arm(s, o), ICE[2])
            for s, o in ((7, 1), (8, 2), (14, -2), (15, -3)): dot(*arm(s, o), ICE[0])
    if row >= 5 and row < 9:
        R(d, 14, 14, 17, 17, ENERGY[3])
    return im

def channel_sheet():
    o = Image.new('RGBA', (16 * T, 10 * T))
    for row in range(10):
        for mask in range(16): o.paste(groove(mask, row), (mask * T, row * T))
    return o

def disc(d, teeth):
    if teeth: # moved from elsewhere: a toothed wheel of dull iron
        for i in range(12):
            a = i * math.tau / 12; x, y = 15.5 + 14 * math.cos(a), 15.5 + 14 * math.sin(a)
            R(d, round(x) - 2, round(y) - 2, round(x) + 2, round(y) + 2, LINE); R(d, round(x) - 1, round(y) - 1, round(x) + 1, round(y) + 1, STONE[1])
        d.ellipse([2, 2, 29, 29], fill=STONE[1], outline=LINE, width=1); d.ellipse([4, 4, 27, 27], outline=STONE[3], width=1)
    else: # by hand or sword: brass with four knobs
        d.ellipse([1, 1, 30, 30], fill=BRASS[2], outline=LINE, width=1); d.ellipse([3, 3, 28, 28], outline=BRASS[3], width=1)
        for x, y in ((6, 6), (25, 6), (6, 25), (25, 25)):
            d.ellipse([x - 4, y - 4, x + 4, y + 4], fill=BRASS[1], outline=LINE, width=1); R(d, x - 2, y - 2, x - 1, y - 1, BRASS[4])

def part(name):
    im, d = img()
    if name == 'turn': disc(d, False)
    elif name == 'cogs': disc(d, True)
    elif name == 'carriage': # a square sledge of brass on runners
        R(d, 1, 3, 30, 29, LINE); R(d, 2, 4, 29, 28, BRASS[1]); R(d, 3, 4, 28, 26, BRASS[2]); R(d, 3, 4, 28, 5, BRASS[3])
        for x, y in ((4, 6), (26, 6), (4, 23), (26, 23)): R(d, x, y, x + 1, y + 1, BRASS[4]); R(d, x, y + 2, x + 1, y + 2, LINE)
    elif name == 'hole':
        R(d, 0, 0, 31, 31, LINE); R(d, 1, 1, 30, 30, STONE[3]); R(d, 3, 3, 28, 28, LINE); R(d, 4, 4, 27, 27, BED_D)
        R(d, 4, 4, 27, 8, c('0c0a18')); R(d, 4, 25, 27, 27, BED)
        for x, y in ((3, 3), (25, 3), (3, 25), (25, 25)): R(d, x, y, x + 3, y + 3, STONE[2])
    elif name == 'slab': # a block of stone seen from above and in front, its top lifted
        R(d, 1, 0, 30, 29, LINE); R(d, 2, 1, 29, 24, STONE[3]); R(d, 2, 1, 29, 1, STONE[4]); R(d, 2, 1, 2, 24, STONE[4])
        R(d, 2, 25, 29, 28, STONE[1]); R(d, 2, 25, 29, 25, LINE)
    elif name == 'laid':
        R(d, 0, 0, 31, 31, LINE); R(d, 1, 1, 30, 30, STONE[3]); R(d, 1, 1, 30, 1, STONE[1]); R(d, 1, 1, 1, 30, STONE[1])
    elif name == 'spring': # a stone mouth with water welling out
        d.ellipse([6, 4, 25, 23], fill=STONE[3], outline=LINE, width=1); d.ellipse([9, 7, 22, 20], fill=WATER[1], outline=LINE, width=1)
        d.ellipse([12, 8, 19, 14], fill=WATER[2]); R(d, 14, 9, 16, 10, WATER[3])
    elif name == 'coil': # a brass coil with a spark on top
        d.ellipse([6, 16, 25, 27], fill=STONE[1], outline=LINE, width=1)
        for y in (17, 13, 9): R(d, 9, y, 22, y + 4, LINE); R(d, 10, y + 1, 21, y + 2, BRASS[3]); R(d, 10, y + 3, 21, y + 3, BRASS[1])
        d.ellipse([11, 1, 20, 10], fill=ENERGY[2], outline=LINE, width=1); R(d, 13, 3, 15, 5, ENERGY[3])
    elif name.startswith('basin'):
        full = name.endswith('full')
        d.ellipse([3, 5, 28, 28], fill=STONE[2], outline=LINE, width=1); d.ellipse([3, 3, 28, 25], fill=STONE[4], outline=LINE, width=1)
        d.ellipse([7, 6, 24, 21], fill=WATER[1] if full else BED_D, outline=LINE, width=1)
        if full:
            d.arc([10, 9, 21, 18], 180, 300, fill=WATER[3], width=2); R(d, 17, 16, 20, 16, WATER[2])
    elif name.startswith('crystal'):
        lit = name.endswith('lit')
        ramp = ENERGY if lit else [c('38344e'), c('524e6c'), c('706c8a'), c('9894ac')]
        d.ellipse([6, 18, 25, 29], fill=BRASS[2], outline=LINE, width=1)
        d.polygon([(16, 1), (24, 11), (16, 24), (8, 11)], fill=ramp[1], outline=LINE)
        d.polygon([(16, 2), (10, 11), (16, 22)], fill=ramp[2]); d.line([(16, 3), (13, 10)], fill=ramp[3])
        if lit:
            for x, y in ((3, 6), (28, 7), (4, 17), (27, 18)): R(d, x, y - 1, x, y + 1, ENERGY[3]); R(d, x - 1, y, x + 1, y, ENERGY[3])
    return im

PARTS = ['none', 'turn', 'cogs', 'carriage', 'hole', 'slab', 'laid', 'spring', 'coil', 'basin', 'basin_full', 'crystal', 'crystal_lit']

def parts_sheet():
    o = Image.new('RGBA', (len(PARTS) * T, T))
    for i, name in enumerate(PARTS): o.paste(part(name), (i * T, 0))
    return o

def rail_sheet(): # frame 0 runs east, frame 1 north
    im, d = img()
    for x in (3, 13, 23): R(d, x, 4, x + 5, 27, LINE); R(d, x + 1, 5, x + 4, 26, BRASS[0])
    for y in (7, 21): R(d, 0, y, 31, y + 3, LINE); R(d, 0, y + 1, 31, y + 2, STONE[3])
    o = Image.new('RGBA', (2 * T, T)); o.paste(im, (0, 0)); o.paste(im.transpose(Image.ROTATE_90), (T, 0))
    return o

def reset_stone(): # a short pillar with a ring that leads back to itself
    im, d = img()
    d.ellipse([4, 22, 27, 31], fill=STONE[1], outline=LINE, width=1)
    R(d, 7, 8, 24, 27, LINE); R(d, 8, 9, 23, 26, STONE[2]); R(d, 8, 9, 10, 26, STONE[3])
    d.ellipse([6, 3, 25, 15], fill=STONE[4], outline=LINE, width=1)
    d.arc([10, 13, 21, 24], 300, 210, fill=LINE, width=4); d.arc([11, 14, 20, 23], 305, 205, fill=BRASS[3], width=2)
    d.polygon([(17, 11), (23, 14), (18, 18)], fill=BRASS[3], outline=LINE)
    return im

def sheet(path):
    channel, parts, rail, reset = channel_sheet(), parts_sheet(), rail_sheet(), reset_stone()
    def g(mask, row): return channel.crop((mask * T, row * T, mask * T + T, row * T + T))
    def p(name): i = PARTS.index(name); return parts.crop((i * T, 0, i * T + T, T))
    scene = Image.new('RGBA', (12 * T, 5 * T))
    def put(x, y, *layers):
        for layer in layers: scene.alpha_composite(layer, (x * T, y * T))
    put(0, 0, g(6, 1), p('spring')); put(1, 0, g(10, 2)); put(2, 0, g(14, 3)); put(3, 0, p('turn'), g(12, 0)); put(4, 0, g(5, 0)); put(5, 0, g(15, 0)); put(6, 0, g(1, 0))
    put(7, 0, g(8, 0), p('basin')); put(8, 0, g(8, 1), p('basin_full')); put(9, 0, g(10, 9)); put(10, 0, p('cogs'), g(10, 0))
    put(0, 1, g(6, 5), p('coil')); put(1, 1, g(10, 6)); put(2, 1, g(14, 7)); put(3, 1, p('turn'), g(12, 5)); put(4, 1, g(5, 8)); put(5, 1, g(15, 5)); put(6, 1, g(1, 6))
    put(7, 1, g(8, 0), p('crystal')); put(8, 1, g(8, 5), p('crystal_lit')); put(9, 1, p('cogs'), g(10, 5)); put(10, 1, p('turn'), g(3, 1))
    for x in (0, 1, 2): put(x, 2, rail.crop((0, 0, T, T)))
    put(1, 2, p('carriage'), g(10, 0)); put(3, 2, rail.crop((T, 0, 2 * T, T))); put(3, 2, p('carriage'), g(5, 2))
    put(4, 2, p('hole')); put(5, 2, p('laid'), g(10, 2)); put(6, 2, p('laid'), g(3, 6))
    put(7, 2, p('slab')); scene.alpha_composite(g(5, 0), (7 * T, 2 * T - 6)); put(8, 2, p('slab')); scene.alpha_composite(g(3, 0), (8 * T, 2 * T - 6))
    put(9, 2, reset)
    put(0, 3, g(6, 1), p('spring')); put(1, 3, g(10, 2)); put(2, 3, p('turn'), g(10, 3)); put(3, 3, g(10, 4)); put(4, 3, g(12, 1)); put(4, 4, g(3, 2)); put(5, 4, p('laid'), g(10, 3)); put(6, 4, g(10, 4)); put(7, 4, g(8, 1), p('basin_full'))
    floors = ['field', 'cave', 'volcano', 'winter', 'desert', 'temple']
    whole = Image.new('RGB', (scene.width * 2, scene.height * 3))
    for i, name in enumerate(floors):
        tiles = Image.open(f'assets/art/{name}_tiles.png').convert('RGBA')
        floor = tiles.crop((0, 0, T, T))
        ground = Image.new('RGBA', scene.size)
        for x in range(12):
            for y in range(5): ground.paste(floor, (x * T, y * T))
        ground.alpha_composite(scene)
        whole.paste(ground.convert('RGB'), ((i % 2) * scene.width, (i // 2) * scene.height))
    whole.resize((whole.width * 2, whole.height * 2), Image.NEAREST).save(path)

os.makedirs(ART, exist_ok=True)
channel_sheet().save(ART + 'channel.png'); parts_sheet().save(ART + 'parts.png'); rail_sheet().save(ART + 'rail.png'); reset_stone().save(ART + 'reset.png')
if '--sheet' in sys.argv: sheet(sys.argv[sys.argv.index('--sheet') + 1])
