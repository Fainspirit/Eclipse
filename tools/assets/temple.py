"""Temple objects: the great hourglass. Run from the repository root"""
import sys,os; sys.path.insert(0,os.path.dirname(__file__)); from beasts import *
from PIL import Image, ImageDraw
ROCK=hexs('3a3a55','565a74','7a8096','a2a9b8','ced6dc'); SAND=hexs('6a3838','b07444','dc9c3c','f4c85c','fff0a0')
GLASS=hexs('2c48a8','3c70d8','6cb0f0','a8d8f8','d0f4ff')
def hourglass(turned):
    """Off: the sand is still above. On: it has run down"""
    p=Pic(32,48)
    p.ball(16,43,12,3.5,ROCK)
    for x in(6,26): p.limb(x,10,x,42,1.6,1.6,GOLDR)
    p.ball(16,17,7.5,7.5,GLASS); p.ball(16,34,7.5,7.5,GLASS)
    p.limb(16,23,16,28,2,2,GLASS)
    if turned: p.ball(16,37,6.5,4,SAND)
    else: p.ball(16,19,6.5,4,SAND)
    p.ball(16,8,12,3.5,ROCK); p.ball(16,5,3,2.5,GOLDR)
    p.px(12,13,(255,255,255),2,3); p.px(12,30,(255,255,255),1,3)
    im=p.done()
    d=ImageDraw.Draw(im); d.line([16,24,16,34],fill=(244,200,92,255))
    return im
os.makedirs('assets/art/hourglass',exist_ok=True)
hourglass(False).save('assets/art/hourglass/off.png'); hourglass(True).save('assets/art/hourglass/on.png')

# ---- Outside the temple: what the desert has not swallowed yet
def drift(d, w, h):
    """A heap of sand around the foot"""
    d.ellipse([1,h-10,w-2,h-1],fill=(*SAND[3],255),outline=(*LINE,255))
    d.ellipse([4,h-9,w-7,h-4],fill=(*SAND[4],255))
    for x,y in((7,h-4),(14,h-3),(23,h-5),(26,h-4)): d.point((x,y),(*SAND[2],255))
def shaft(d, top, bottom):
    d.polygon(top+[(23,bottom),(9,bottom)],fill=(*SAND[3],255),outline=(*LINE,255))
    d.line([(11,top[0][1]+2),(11,bottom)],fill=(*SAND[4],255),width=2); d.line([(20,top[-1][1]+2),(20,bottom)],fill=(*SAND[2],255),width=2)
def canvas(w,h):
    im=Image.new('RGBA',(w,h)); return im,ImageDraw.Draw(im)
def pillar():
    """With a picture: a temple, and a block jumping out of its floor"""
    im,d=canvas(32,64)
    shaft(d,[(9,8),(13,4),(16,9),(19,5),(23,11)],60)
    d.rectangle([11,17,20,42],fill=(*SAND[2],255),outline=(*SAND[0],255))
    d.polygon([(12,23),(15,20),(16,20),(19,23)],fill=(*SAND[0],255))
    for x in(12,15,18): d.line([(x,24),(x,27)],fill=(*SAND[0],255))
    d.rectangle([14,31,17,34],fill=(*SAND[4],255),outline=(*SAND[0],255))
    for x,y in((15,29),(16,29),(14,30),(17,30),(13,36),(18,36),(12,37),(19,37)): d.point((x,y),(*SAND[0],255))
    d.line([(12,39),(19,39)],fill=(*SAND[0],255))
    drift(d,32,64)
    return im
def stump():
    im,d=canvas(32,48)
    shaft(d,[(9,26),(12,22),(17,27),(23,23)],44)
    for y in(33,38): d.line([(10,y),(22,y)],fill=(*SAND[1],255))
    drift(d,32,48)
    return im
def head():
    """A king, up to his nose in it"""
    im,d=canvas(32,48)
    d.polygon([(3,44),(6,22),(11,15),(20,15),(25,22),(28,44)],fill=(*ROCK[2],255),outline=(*LINE,255))  # headdress
    for y in(24,29,34,39): d.line([(5,y),(9,y)],fill=(*GOLDR[2],255),width=2); d.line([(22,y),(26,y)],fill=(*GOLDR[2],255),width=2)
    d.rectangle([9,21,22,42],fill=(*SAND[3],255),outline=(*LINE,255))
    d.line([(10,23),(10,40)],fill=(*SAND[4],255),width=2)
    d.rectangle([9,19,22,23],fill=(*GOLDR[3],255),outline=(*LINE,255)); d.point((15,17),(*GOLDR[4],255)); d.point((16,17),(*GOLDR[4],255))
    for x in(11,18): d.line([(x,29),(x+3,29)],fill=(*LINE,255)); d.line([(x,27),(x+3,27)],fill=(*SAND[1],255))
    d.line([(15,30),(14,37),(17,37)],fill=(*SAND[1],255))
    drift(d,32,48)
    return im
for name,picture in(('buried_pillar',pillar()),('pillar_stump',stump()),('buried_head',head())): picture.save('assets/art/'+name+'.png')

# ---- Loose sand: a sheet of 3 x 3 tiles for a heap seen from above, with its front below; a slope up to a ledge; a grate
import math, random
def loose_sand():
    os.makedirs('assets/art/loose_sand',exist_ok=True)
    TOP=hexs('dc9c3c','e6b04c','f4c85c','fadc7c','fff0a0'); rnd=random.Random(7)
    def ripple(x,y):
        """Shade of the wind's ripples, the same again after 32 pixels"""
        turn=math.tau/32
        wave=math.sin(turn*(4*y+0)+1.6*math.sin(turn*x)+0.8*math.sin(turn*(2*x+y)))
        return 4 if wave>.93 else 3 if wave>.55 else 1 if wave<-.9 else 2
    def edge(i): return 2+round(1.2*math.sin(i*math.tau/16)+0.8*math.sin(i*math.tau/32*3))
    im=Image.new('RGBA',(96,128)); p=im.load()
    for y in range(96):
        for x in range(96):
            left,right,top,bottom=x-edge(y),95-edge(y+9)-x,y-edge(x),95-y
            near=min(left,right,top)
            corner=min(math.hypot(max(0,12-left),max(0,12-top)),math.hypot(max(0,12-right),max(0,12-top)))
            low=min(math.hypot(max(0,12-left),max(0,12-bottom)),math.hypot(max(0,12-right),max(0,12-bottom)))
            if near<0 or bottom<0 or min(12.5,99)<max(math.hypot(max(0,12-left),max(0,12-top)),math.hypot(max(0,12-right),max(0,12-top))): continue
            shade=ripple(x,y)
            if near<2: shade=0
            elif near<5: shade=max(1,shade-1)
            if left>=2 and 2<=min(left,top)<6: shade=min(4,shade+1)
            p[x,y]=(*TOP[shade],255)
    for y in range(32): # the front, which runs out at the foot
        for x in range(96):
            slant=y/31; out=edge(x) if y>27 else 0
            if y>=32-max(0,out-1) and x%3: continue
            if x<edge(y) or x>95-edge(y+9): continue
            shade=3 if y<2 else 2 if slant<.35 else 1 if slant<.8 else 0
            if (x*5+y*3+int(3*math.sin(x/5)))%17==0: shade=min(4,shade+1)
            if (x*3-y*2)%23==0: shade=max(0,shade-1)
            p[x,y+96]=(*TOP[shade],255)
    im.save('assets/art/loose_sand/heap.png')
    im=Image.new('RGBA',(48,64)); p=im.load()
    for y in range(64): # wider at the foot
        half=13+10*(y/63)**1.4
        for x in range(48):
            off=abs(x+.5-24+1.2*math.sin(y/4)); 
            if off>half or (y>58 and off>half-(y-58)*2.2): continue
            shade=ripple(x,int(y*1.3))
            if off>half-2: shade=0
            elif off>half-5: shade=1
            if y<3: shade=3
            p[x,y]=(*TOP[shade],255)
    im.save('assets/art/loose_sand/slope.png')
    im=Image.new('RGBA',(32,32)); d=ImageDraw.Draw(im)
    d.rectangle([2,2,29,29],fill=(*ROCK[1],255),outline=(*LINE,255)); d.rectangle([5,5,26,26],fill=(*LINE,255))
    for x in range(8,26,5): d.line([(x,5),(x,26)],fill=(*ROCK[3],255),width=2)
    d.line([(5,15),(26,15)],fill=(*ROCK[2],255),width=2); d.line([(3,3),(28,3)],fill=(*ROCK[3],255))
    for x,y in((3,27),(4,28),(9,28),(22,28),(28,25),(27,28),(3,8)): d.point((x,y),(*TOP[3],255))
    im.save('assets/art/loose_sand/grate.png')
loose_sand()
