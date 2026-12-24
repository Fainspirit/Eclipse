"""The Mountain Tower's iron pillar, and the top of its great weight. Run from the repository root"""
import sys,os; sys.path.insert(0,os.path.dirname(__file__)); from beasts import *
from PIL import ImageDraw
import math
GOLDR=hexs('7c4028','b06c30','dc9c3c','f4c85c','fff0a8')
ART='assets/art/'
IRON=hexs('2a2e4a','464e70','6c7898','9caabe','dce6ee')
def save(n,im):
    f=ART+n+'.png'; os.makedirs(os.path.dirname(f),exist_ok=True); im.save(f)
def canvas(w,h):
    im=Image.new('RGBA',(w,h)); return im,ImageDraw.Draw(im)
def R(d,x0,y0,x1,y1,c): d.rectangle([x0,y0,x1,y1],fill=(*c,255)) # both ends included
def P(d,pts,c,line=None): d.polygon(pts,fill=(*c,255),outline=(*(line or c),255))
def diamond(d,cx,cy,r,c): P(d,[(cx,cy-r),(cx+r,cy),(cx,cy+r),(cx-r,cy)],c)

def iron_pillar():
    im,d=canvas(32,48)
    R(d,5,40,26,47,LINE); R(d,6,41,25,46,IRON[1]); R(d,6,41,25,42,IRON[3]) # foot
    R(d,8,10,23,41,LINE); R(d,9,11,22,40,IRON[2]); R(d,10,11,12,40,IRON[3]); R(d,11,11,11,40,IRON[4]); R(d,19,11,22,40,IRON[1])
    for y in(18,33): # bands
        R(d,7,y-1,24,y+3,LINE); R(d,8,y,23,y+2,IRON[3]); R(d,8,y+2,23,y+2,IRON[1])
        for x in(10,15,20): d.point((x,y+1),(*IRON[4],255))
    R(d,4,2,27,11,LINE); R(d,5,3,26,10,IRON[2]); R(d,5,3,26,4,IRON[4]); R(d,5,9,26,10,IRON[1]) # head
    diamond(d,15.5,7,3,LINE); diamond(d,15.5,7,2,GOLDR[3])
    save('iron_pillar',im)

def weight_top(w=256,h=384):
    # seen from above: a riveted iron slab that fills the shaft, with the ring of its chain in the middle
    im,d=canvas(w,h)
    R(d,0,0,w-1,h-1,LINE); R(d,2,2,w-3,h-3,IRON[2]); R(d,2,2,w-3,5,IRON[4]); R(d,2,2,5,h-3,IRON[3]); R(d,w-6,6,w-3,h-3,IRON[1]); R(d,2,h-10,w-3,h-3,IRON[0])
    for y in range(64,h-32,64): R(d,6,y,w-7,y+1,IRON[0]); R(d,6,y+2,w-7,y+2,IRON[3])
    for x in range(64,w,64): R(d,x,6,x+1,h-11,IRON[0]); R(d,x+2,6,x+2,h-11,IRON[3])
    for y in range(10,h-16,32):
        for x in range(10,w-12,32): R(d,x,y,x+4,y+4,LINE); R(d,x+1,y+1,x+3,y+3,IRON[3]); d.point((x+1,y+1),(*IRON[4],255))
    cx,cy=w//2,h//2
    d.ellipse([cx-44,cy-44,cx+43,cy+43],fill=(*IRON[1],255),outline=(*LINE,255),width=2)
    d.ellipse([cx-34,cy-34,cx+33,cy+33],fill=(*IRON[2],255),outline=(*IRON[3],255),width=2)
    d.ellipse([cx-18,cy-20,cx+17,cy+15],outline=(*LINE,255),width=10); d.ellipse([cx-16,cy-18,cx+15,cy+13],outline=(*GOLDR[2],255),width=6)
    R(d,cx-6,cy+8,cx+5,cy+26,LINE); R(d,cx-4,cy+9,cx+3,cy+24,IRON[4])
    save('weight_top',im)

ROCK=hexs('3a3a55','565a74','7a8096','a2a9b8','ced6dc'); RUST=hexs('45263a','6a3838','8c5038','b07444','d09c5c')

def shaft_rail():
    # one cell of a guide rail down the side of the shaft: two bars with ties, the darkness between them
    im,d=canvas(32,32)
    for y in(6,22): R(d,8,y,23,y+3,LINE); R(d,9,y+1,22,y+2,IRON[1])
    for x in(8,19):
        R(d,x,0,x+4,31,LINE); R(d,x+1,0,x+3,31,IRON[2]); R(d,x+1,0,x+1,31,IRON[3])
        for y in(7,23): d.point((x+2,y),(*IRON[4],255))
    save('shaft_rail',im)

def links(d,x,y0,y1,ramp=IRON):
    for i,y in enumerate(range(y0,y1,6)):
        if i%2==0: d.ellipse([x-4,y,x+4,y+9],outline=(*LINE,255),width=3); d.ellipse([x-3,y+1,x+3,y+8],outline=(*ramp[3],255),width=1)
        else: R(d,x-1,y,x+1,y+9,LINE); R(d,x,y+1,x,y+8,ramp[2])

def chain():
    # hangs from the dark above, with the hook that carries the weight
    im,d=canvas(32,64)
    links(d,16,0,46)
    d.arc([8,44,24,60],300,200,fill=(*LINE,255),width=6); d.arc([9,45,23,59],300,200,fill=(*IRON[3],255),width=3)
    save('shaft_chain',im)

def floor_cog():
    im,d=canvas(64,64)
    for i in range(10):
        a=i*math.tau/10; x,y=32+26*math.cos(a),32+26*math.sin(a); R(d,int(x)-4,int(y)-4,int(x)+4,int(y)+4,LINE); R(d,int(x)-3,int(y)-3,int(x)+3,int(y)+3,IRON[1])
    d.ellipse([8,8,55,55],fill=(*IRON[1],255),outline=(*LINE,255),width=2); d.ellipse([14,14,49,49],fill=(*IRON[2],255),outline=(*IRON[3],255),width=2)
    for i in range(4):
        a=i*math.tau/4+.4; x,y=32+12*math.cos(a),32+12*math.sin(a); d.ellipse([x-4,y-4,x+4,y+4],fill=(*IRON[0],255),outline=(*LINE,255))
    d.ellipse([28,28,35,35],fill=(*RUST[3],255),outline=(*LINE,255))
    save('floor_cog',im)

def scorch():
    # where lightning struck: a ragged patch of soot, the split stone glowing where it went in
    im,d=canvas(64,64); S=(34,28,40)
    for box,a in(((12,20,44,42),80),((24,16,52,36),80),((20,28,48,48),80),((22,23,42,40),130),((28,26,39,36),190)): 
        layer,l=canvas(64,64); l.ellipse(box,fill=(*S,a)); im.alpha_composite(layer)
    d=ImageDraw.Draw(im)
    bolt=[(25,21),(32,28),(29,31),(37,35),(34,38),(41,45)]
    d.line(bolt,fill=(*S,255),width=4); d.line(bolt,fill=(248,214,120,255),width=1)
    for x,y in((15,26),(49,23),(46,46),(19,44),(52,33),(31,14)): R(d,x,y,x+1,y+1,S)
    save('scorch',im)

def nail(d,x,y,dx,dy):
    d.line([x,y,x+dx,y+dy],fill=(*LINE,255),width=3); d.line([x,y,x+dx,y+dy],fill=(*IRON[3],255),width=1)
    R(d,x+dx-2,y+dy-1,x+dx+2,y+dy+1,LINE); R(d,x+dx-1,y+dy,x+dx+1,y+dy,IRON[4])

def nail_rock():
    im,d=canvas(32,40)
    P(d,[(3,37),(2,26),(7,14),(15,8),(23,12),(29,24),(29,37),(20,39),(10,39)],ROCK[2],LINE)
    P(d,[(7,15),(15,9),(19,19),(9,27),(4,26)],ROCK[3]); P(d,[(21,14),(28,25),(28,36),(20,38),(19,25)],ROCK[1])
    d.line([(15,10),(13,18),(17,23),(14,31)],fill=(34,28,40,255),width=2) # split by a strike
    for x,y,dx,dy in((8,20,-6,-5),(12,13,-2,-9),(20,13,4,-9),(25,22,6,-4),(10,30,-7,1),(22,30,6,2),(16,26,1,-7)): nail(d,x,y,dx,dy)
    save('nail_rock',im)

def lightning_rod():
    im,d=canvas(32,64)
    R(d,9,56,22,62,LINE); R(d,10,57,21,61,ROCK[2]); R(d,10,57,21,57,ROCK[4])
    for pts in ([(16,57),(16,34),(20,22),(15,10),(17,2)],):
        d.line(pts,fill=(*LINE,255),width=6); d.line(pts,fill=(*IRON[2],255),width=4); d.line(pts,fill=(*IRON[3],255),width=1)
    d.line([(20,23),(28,17)],fill=(*LINE,255),width=4); d.line([(20,23),(28,17)],fill=(*IRON[2],255),width=2)
    for x,y in((17,2),(28,16)): d.ellipse([x-2,y-2,x+2,y+2],fill=(*GOLDR[3],255),outline=(*LINE,255))
    nail(d,14,40,-6,-3); nail(d,18,30,6,3)
    save('lightning_rod',im)

iron_pillar(); weight_top(); shaft_rail(); chain(); floor_cog(); scorch(); nail_rock(); lightning_rod()
