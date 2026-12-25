"""Creatures of the Drowned Shrine that never leave the water: the jelly and the pike. Run from the repository root"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from paint import *
from beasts import *

BELL = hexs('4c2c6c', '7c48a0', 'b070c8', 'dca0e0', 'fcd8f8')
SCALE = hexs('1c2c48', '2c4c6c', '44789c', '74acbc', 'b8dcd4')
FOAM = hexs('6cb0f0', 'a8d8f8', 'd0f4ff', 'ffffff')


def done(b, an, t):
    return b.p.done(flash=.55 if an == 'hurt' and t < .5 else 0)


def ripple(b, t, width):
    b.p.ball(b.cx, b.f, width + sin(t * tau), 3.4, FOAM[:2], edge=False)


def jelly(d, an, t):
    b = B(1)
    beat = sin(t * tau)
    ripple(b, t, 11)
    for i in range(-2, 3): b.curve([(i * 3, 8), (i * 3.6 + beat, 4), (i * 3 - beat * 2, 0)], 1.6, .7, BELL)
    b.ball(0, 12 + beat, 9.5 + beat * .8, 8 - beat * .8, BELL)
    b.ball(0, 8 + beat, 10 + beat, 2.6, BELL)
    b.px(-5, 16 + beat, (255, 255, 255), 3, 2, True)
    for s in (-1, 1): b.px(s * 3.5 - 1, 11 + beat, LINE, 2, 1 if an == 'hurt' else 3)
    return done(b, an, t)


def pike(d, an, t):
    b = B(1)
    sway = sin(t * tau) * 2
    ripple(b, t, 15 if d == 2 else 9)
    if d == 2:
        b.poly([(-10, 6), (-18, 12 + sway), (-16, 6), (-18, 1 + sway)], SCALE)
        b.ball(-1, 6, 12, 5.5, SCALE)
        b.poly([(-6, 10), (-3, 18), (3, 10)], SCALE)
        b.poly([(8, 9), (19, 6), (8, 2)], SCALE)
        for x in (12, 15): b.poly([(x, 5), (x + 1, 2), (x + 2, 5)], BONE)
        b.px(8, 9, (255, 210, 80), 3, 1 if an == 'hurt' else 2, True)
    else:
        b.ball(sway * .4, 7, 7, 7, SCALE)
        b.poly([(-2, 11), (sway, 21), (2, 11)], SCALE)
        for s in (-1, 1): b.poly([(s * 6, 8), (s * 13, 4 + sway * s * .5), (s * 6, 3)], SCALE)
        if d == 0:
            b.ball(0, 3, 5, 3.4, SCALE)
            for x in (-3, 0, 3): b.poly([(x - 1, 3), (x, 0), (x + 1, 3)], BONE)
            for s in (-1, 1): b.px(s * 4 - 1, 8, (255, 210, 80), 2, 1 if an == 'hurt' else 2, True)
        else: b.poly([(-6, 1), (0, 6), (6, 1), (0, 3)], SCALE)
    return done(b, an, t)


for name, paint, ways in (('jelly', jelly, 1), ('pike', pike, 3)):
    folder = f'assets/art/{name}/'
    os.makedirs(folder, exist_ok=True)
    for an, count in (('idle', 8), ('hurt', 4)):
        strip([[paint(d, an, i / count) for i in range(count)] for d in range(ways)]).save(folder + an + '.png')
    strip([[paint(d, 'hurt', 0), paint(d, 'hurt', .6)] + [puff(48, 48, 24, 32, i / 6) for i in range(6)] for d in range(ways)]).save(folder + 'die.png')
