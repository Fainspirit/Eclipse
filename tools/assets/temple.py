"""Temple objects: the great hourglass. Run from the repository root"""
import sys,os; sys.path.insert(0,os.path.dirname(__file__)); from beasts import *
from PIL import ImageDraw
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
