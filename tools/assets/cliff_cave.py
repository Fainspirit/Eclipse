"""The outside of Cliff Cave and of Woods Hollow: a carved vine, a living creeper, and a giant dead stump.
Static art, nothing of it is part of random worlds. Run from the repository root"""
import math, random
from PIL import Image, ImageDraw
ART='assets/art/'
def c(h): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(255,)
LINE=c('1f1a2e')
STONE=[c(h) for h in ('3a3a55','565a74','7a8096','a2a9b8','ced6dc')]
LEAF=[c(h) for h in ('1e3a3c','2e5a44','48804a','74a650','acca68')]
BARK=[c(h) for h in ('2c1a30','4a2836','63403a','7c5444','98705a')]
WOOD=[c(h) for h in ('5a3830','7c5038','a07048','bc8c5c','d4ac78')]

def leaf(d,x,y,way,tone=3):
    d.polygon([(x,y),(x+3*way,y-2),(x+6*way,y),(x+3*way,y+2)],fill=LEAF[tone],outline=LEAF[1])

# A slab with a vine carved from its foot to its top, and someone small climbing it. 64 high for walls, 40 for a cliff of one level
def relief(h=64):
    im=Image.new('RGBA',(32,h)); d=ImageDraw.Draw(im)
    d.rectangle([3,6,28,h-3],fill=STONE[2],outline=LINE)
    d.rectangle([4,7,27,8],fill=STONE[4]); d.rectangle([4,h-5,27,h-4],fill=STONE[1])
    d.line([(4,13),(27,13)],fill=STONE[1]); d.line([(4,14),(27,14)],fill=STONE[3]) # the ledge it reaches
    path=[(16+round(5*math.sin(y/7.0)),y) for y in range(h-6,10,-2)]
    d.line(path,fill=STONE[0],width=3); d.line(path,fill=STONE[4],width=1)
    for i,(x,y) in enumerate(path[2::5]):
        way=1 if i%2 else -1
        d.polygon([(x,y),(x+4*way,y-3),(x+7*way,y-1),(x+3*way,y+2)],fill=STONE[3],outline=STONE[0])
    y=(h-64)//3 # The climber is in the middle
    d.ellipse([19,27+y,23,31+y],fill=STONE[4],outline=STONE[0]) # the climber
    d.line([(21,31+y),(21,37+y)],fill=STONE[0],width=2); d.line([(21,33+y),(16,30+y)],fill=STONE[0]); d.line([(21,37+y),(18,41+y)],fill=STONE[0]); d.line([(21,37+y),(23,42+y)],fill=STONE[0])
    return im

# Hanging green over a cliff face
def creeper():
    im=Image.new('RGBA',(32,64)); d=ImageDraw.Draw(im); r=random.Random(7)
    for x,length in ((4,44),(12,58),(20,34),(27,50)):
        path=[(x+round(2.5*math.sin(y/6.0+x)),y) for y in range(12,12+length,3)]
        d.line(path,fill=LEAF[1],width=2); d.line(path,fill=LEAF[2],width=1)
        for i,(px,py) in enumerate(path[1::2]): leaf(d,px,py,1 if i%2 else -1,r.choice((2,3,3,4)))
    for x in range(1,30,5): # thick growth along the lip
        d.ellipse([x-2,9+r.randrange(4),x+6,16+r.randrange(4)],fill=LEAF[r.choice((2,3))],outline=LEAF[1])
    return im

# A dead stump as wide as a house, 9 x 6 cells: the sawn and split top over two cells of bark
def stump():
    w,h=288,192; im=Image.new('RGBA',(w,h)); d=ImageDraw.Draw(im); r=random.Random(3)
    def edge(rx,ry,cx=144,cy=64,wobble=3.0):
        return [(cx+(rx+wobble*math.sin(a*7)+wobble*.6*math.sin(a*13+1))*math.cos(a),cy+(ry+wobble*.5*math.sin(a*11))*math.sin(a)) for a in (i*math.tau/90 for i in range(90))]
    # the bark, flaring into roots
    body=[(4,64),(284,64),(280,150),(288,188),(262,180),(244,191),(226,174),(190,184),(170,176),(118,176),(96,188),(72,176),(44,191),(26,178),(0,188),(8,150)]
    d.polygon(body,fill=BARK[2],outline=LINE)
    for x in range(10,282,7):
        top=70+r.randrange(30); foot=160+r.randrange(16); bend=r.randrange(-4,5)
        d.line([(x,top),(x+bend,(top+foot)//2),(x,foot)],fill=BARK[1],width=3)
        d.line([(x+3,top+6),(x+3+bend,(top+foot)//2),(x+3,foot-8)],fill=BARK[3],width=1)
    for x,y in ((40,128),(222,140),(258,104),(70,150)): # knots
        d.ellipse([x-6,y-9,x+6,y+9],fill=BARK[1],outline=BARK[0]); d.ellipse([x-2,y-4,x+2,y+4],fill=BARK[0])
    for x,y in ((20,166),(60,172),(236,168),(206,176),(268,170)): # moss
        d.ellipse([x-10,y-4,x+10,y+5],fill=LEAF[1]); d.ellipse([x-6,y-4,x+6,y+1],fill=LEAF[2])
    # the hollow the cave mouth leads into
    d.polygon([(112,188),(116,132),(130,104),(144,96),(158,104),(172,132),(176,188)],fill=BARK[0],outline=LINE)
    d.polygon([(124,188),(127,138),(144,116),(161,138),(164,188)],fill=LINE)
    # the top
    d.polygon(edge(140,60),fill=BARK[1],outline=LINE)
    d.polygon(edge(128,51,wobble=2.0),fill=WOOD[2])
    for i,k in enumerate(range(120,20,-12)):
        d.line(edge(k,k*.4,wobble=2.2)+[edge(k,k*.4,wobble=2.2)[0]],fill=WOOD[1] if i%2 else WOOD[3],width=2)
    d.polygon(edge(30,13,wobble=4.0),fill=BARK[0],outline=WOOD[0]) # rotted out
    for a in (0.3,1.5,2.4,3.5,4.4,5.6): # splits
        p=[(144+28*math.cos(a),64+12*math.sin(a))]
        for step in (0.45,0.7,1.0): p.append((144+132*step*math.cos(a+r.uniform(-.08,.08)),64+54*step*math.sin(a+r.uniform(-.08,.08))))
        d.line(p,fill=WOOD[0],width=2)
    for x,y in ((36,40),(52,32),(246,88),(232,96)):
        d.ellipse([x-12,y-6,x+12,y+6],fill=LEAF[1]); d.ellipse([x-8,y-6,x+6,y+2],fill=LEAF[2])
    # broken splinters still standing at the back
    for x,tall in ((74,22),(92,13),(196,26),(214,12)):
        d.polygon([(x-7,22),(x-2,22-tall),(x+1,16),(x+4,22-tall//2),(x+9,24)],fill=BARK[3],outline=LINE)
    return im

relief().save(ART+'vine_relief.png'); relief(40).save(ART+'vine_relief_low.png'); creeper().save(ART+'creeper.png'); stump().save(ART+'stump_outside.png')
