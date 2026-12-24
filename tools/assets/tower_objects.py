"""The Mountain Tower's iron pillar, and the top of its great weight. Run from the repository root"""
import sys,os; sys.path.insert(0,os.path.dirname(__file__)); from beasts import *
from PIL import ImageDraw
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

iron_pillar(); weight_top()
