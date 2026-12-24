"""The start of a bridge that Grow finishes: broken planks reaching out of the edge of a gap, with a
green shoot. Static art, nothing of it is part of random worlds. Run from the repository root"""
import os
from PIL import Image, ImageDraw
ART='assets/art/bridge_start/'
def c(h): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(255,)
# the planks of the finished bridge, so they belong together
LINE,DARK,MID,LIGHT,EDGE=c('3c2830'),c('8a5e38'),c('9a6c40'),c('b48450'),c('cc9c64')
LEAF,VINE,BUD=c('74a650'),c('3e6a3c'),c('acca68')

# Drawn as if the bridge led down from the north edge, then turned
def planks(grown):
    im=Image.new('RGBA',(32,32)); d=ImageDraw.Draw(im)
    if not grown:
        # five planks along the way, each broken off at its own length
        for x,(length,colour) in enumerate(zip((13,19,16,21,11),(MID,LIGHT,DARK,LIGHT,MID))):
            left=1+x*6
            d.polygon([(left,0),(left+5,0),(left+5,length-3),(left+3,length),(left+2,length-2),(left,length-1)],fill=colour,outline=LINE)
            d.line([(left+1,1),(left+1,length-4)],fill=EDGE if colour!=DARK else MID)
            d.point((left+2,3),LINE); d.point((left+3,7),DARK)
        d.rectangle([0,4,31,6],fill=DARK,outline=LINE) # the beam that holds them
        for x in (3,28): d.point((x,5),EDGE)
        # a plank that hangs loose further out
        d.polygon([(8,24),(12,23),(13,27),(9,28)],fill=DARK,outline=LINE)
    # the shoot that wants to grow on, along the way
    reach=10 if grown else 29
    path=[(4,0),(8,6),(13,9 if grown else 13),(16,reach-4 if not grown else 8),(15,reach)] if not grown else [(3,0),(7,4),(12,3),(19,6),(25,2),(29,0)]
    d.line(path,fill=VINE,width=3); d.line(path,fill=LEAF,width=1)
    for x,y in (((6,5),(17,3),(26,4)) if grown else ((10,6),(18,20),(12,26))):
        d.polygon([(x,y),(x+3,y-2),(x+4,y+1),(x+1,y+2)],fill=LEAF,outline=VINE)
    if not grown: d.rectangle([14,28,16,30],fill=BUD,outline=VINE)
    return im

os.makedirs(ART,exist_ok=True)
for name,grown in (('idle',False),('grown',True)):
    down=planks(grown)
    rows=(down,down.transpose(Image.FLIP_TOP_BOTTOM),down.transpose(Image.TRANSPOSE)) # down, up, right
    sheet=Image.new('RGBA',(32,96))
    for i,row in enumerate(rows): sheet.paste(row,(0,i*32))
    sheet.save(ART+name+'.png')
