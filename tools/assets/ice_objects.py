"""Ice Cavern objects: the wall of ice and the lamp under ice. Run from the repository root"""
import sys,os; sys.path.insert(0,os.path.dirname(__file__)); from beasts import *
from PIL import ImageDraw
ICE=hexs('2c48a8','3c70d8','6cb0f0','a8d8f8','d0f4ff'); ROCK=hexs('3a3a55','565a74','7a8096','a2a9b8','ced6dc')
WARM=hexs('b07444','dc9c3c','f4c85c','fff0a0','ffffff')
def wall(melted):
    """A block of ice as wide as its cell and two cells tall; melting, it sinks into a puddle"""
    p=Pic(32,80); h=62*(1-melted); base=76
    if melted>0: p.ball(16,base-7,6+9*melted,3+4*melted,ICE,edge=False)
    if h>4:
        top=base-h
        p.poly([(0,base-4),(0,top+8),(5,top+2),(10,top+9),(17,top),(23,top+7),(28,top+3),(32,top+10),(32,base-4)],ICE)
        p.poly([(0,base-4),(32,base-4),(28,base),(4,base)],ICE,shade=0.15)
        for x,a,b in((6,14,34),(19,10,22),(25,28,46),(11,40,52)):
            if a<h-4: p.limb(x,top+a,x-2,min(top+b,base-6),1,0.6,ICE,lift=0.45,edge=False)
    return p.done()
def eye(lit):
    """A lamp frozen into a shard of ice on a stone foot"""
    p=Pic(32,48)
    p.ball(16,41,12,4.5,ROCK)
    p.poly([(7,39),(9,20),(16,8),(23,20),(25,39)],ICE)
    ramp=WARM if lit else hexs('1b162e','2c48a8','3c70d8','6cb0f0','6cb0f0')
    p.ball(16,28,5,6,ramp,glow=lit); p.ball(16,21,3,2,ROCK)
    p.px(11,22,(255,255,255),1,6)
    if lit:
        for x,y in((5,18),(26,16),(16,3)): p.px(x,y,(255,240,160),2,2,glow=True)
    return p.done()
os.makedirs('assets/art/ice_wall',exist_ok=True); os.makedirs('assets/art/light_eye',exist_ok=True)
wall(0).save('assets/art/ice_wall/closed.png')
strip=Image.new('RGBA',(32*8,80))
for i in range(8): strip.paste(wall((i+1)/8),(32*i,0))
strip.save('assets/art/ice_wall/open.png')
eye(False).save('assets/art/light_eye/off.png'); eye(True).save('assets/art/light_eye/on.png')
