"""People of the side quests, the friendly ghost and the young boar. Run from the repository root"""
import sys,os; sys.path.insert(0,os.path.dirname(__file__)); from beasts import *
from PIL import ImageDraw
src=Image.open('assets/art/villager/idle.png').convert('RGBA'); N=src.width//40
HAIR=[(120,46,50),(164,70,52),(212,108,56),(240,152,76),(255,206,122)]; BLUE=[(64,72,128),(92,110,172),(116,136,192),(138,158,206)]; RED=[(124,32,64),(172,46,72),(214,72,76)]; SKIN=[(214,142,116),(244,190,152),(252,216,184)]
def save(name,anim,im):
    os.makedirs('assets/art/'+name,exist_ok=True); im.save(f'assets/art/{name}/{anim}.png')
def villager(name,hair,cloth,scarf,extra=None,skin=None,finish=None):
    o=src.copy(); m={}
    for a,b in((HAIR,hair),(BLUE,cloth),(RED,scarf),(SKIN,skin)):
        if b: m.update(zip(a,hexs(*b)))
    q=o.load()
    for y in range(o.height):
        for x in range(o.width):
            c=q[x,y]
            if c[3] and c[:3] in m: q[x,y]=(*m[c[:3]],255)
    for f in range(N):
        fr=o.crop((f*40,0,f*40+40,48)); top=fr.getbbox()[1]
        if extra: p=Pic(40,48); extra(p,top,fr); fr.alpha_composite(p.done((42,26,48)))
        if finish: fr=finish(fr,top,f)
        o.paste(fr,(f*40,0))
    save('villager_'+name,'idle',o)
def dot(fr,x,y,c,w=1,h=1): ImageDraw.Draw(fr).rectangle([x,y,x+w-1,y+h-1],fill=(*c,255))

# The silent temple keeper: bald with a topknot, long white brows and moustache, grey robe
GREY=hexs('2e2c44','4c4a64','6e6c86','9492aa','bab8c8'); WHITE=hexs('8a86ac','a8a6c8','c8c8e0','e8e8f4','ffffff')
def keeper(p,t,fr):
    skin=fr.getpixel((20,t+11))[:3]
    # bald crown over the hair
    p.ball(20,t+9,9.6,8,hexs('a86c60','d68e74','f4be98','fcd8b8','ffe8d0'))
    p.ball(20,t+1.5,2.8,2.6,WHITE); p.limb(17.5,t+3.5,22.5,t+3.5,.9,.9,CLOTH)
    # robe over body and legs, open at the collar
    p.poly([(14,t+19),(26,t+19),(29,t+38),(11,t+38)],GREY)
    p.poly([(17,t+19),(23,t+19),(20,t+28)],hexs('8a6a60','b89a80','dcc8a4','f2e6c8'),edge=False)
    p.limb(13.5,t+29,26.5,t+29,1.3,1.3,hexs('4a2836','71403c','9a5f45'))
    p.limb(20,t+31,20,t+37,.6,.6,GREY[:2],edge=False)
    for s in(-1,1):
        p.limb(20+s*1.5,t+17.5,20+s*5.5,t+22,1.5,.6,WHITE) # moustache
        p.limb(20+s*2.5,t+10,20+s*8,t+11,1.1,.9,WHITE); p.limb(20+s*8,t+11,20+s*9,t+15,.9,.5,WHITE) # brows
    p.poly([(18,t+18),(22,t+18),(20,t+25)],WHITE)
def serene(fr,t,f): # eyes closed
    skin=(252,216,184)
    for x in(13,21):
        dot(fr,x,t+12,skin,6,4); dot(fr,x+1,t+13,(104,62,58),4,1); dot(fr,x+(1 if x<20 else 4),t+14,(104,62,58))
    return fr
villager('keeper_silent',('6a6888','8c8aa8','b4b4cc','d8d8e8','ffffff'),('2e2c44','4c4a64','6e6c86','9492aa'),('4a1838','742444','a83450'),keeper,finish=serene)

# The powder maker: singed spikes, goggles pushed up, soot on the face
SOOT=hexs('100c1c','1e1a2c','2e2a40','484458','6a6678')
def powder(p,t,fr):
    for x,y,dx in((11,6,-4),(14,3,-3),(19,2,-1),(24,2,2),(28,5,4)): p.poly([(x-2.5,t+y+1),(x+dx*.8,t+y-5),(x+2.5,t+y+1)],SOOT)
    p.limb(10,t+8,30,t+8,1.2,1.2,hexs('4a2836','71403c','9a5f45'))
    for x in(15.5,24.5):
        p.ball(x,t+7.5,4,3.6,GOLDR); p.ball(x,t+7.5,2.4,2.1,ICE,edge=False); p.px(x-1.5,t+6,(255,255,255))
def smudge(fr,t,f):
    for x,y,w,h in((12,17,3,2),(13,19,2,1),(26,16,2,2),(27,15,2,1),(20,11,3,1),(21,23,2,1),(17,32,3,2),(22,35,2,2)): 
        if fr.getpixel((x,t+y))[3]: dot(fr,x,t+y,(110,82,90),w,h)
    return fr
villager('powder',('100c1c','1e1a2c','2e2a40','484458','6a6678'),('3a2434','583440','7c4a4c','a0685c'),('7c2830','dc4a30','f48030'),powder,finish=smudge)

# The miner: hard helmet with a lamp, stubble
def miner(p,t,fr):
    p.poly([(9.5,t+10),(10.5,t+4),(14,t),(20,t-2),(26,t),(29.5,t+4),(30.5,t+10)],STEEL)
    p.limb(19,t-1,21,t-1,1,1,STEEL)
    p.limb(8,t+9.5,32,t+9.5,1.5,1.5,STEEL,lift=.15)
    p.ball(20,t+4.5,4.2,4,GOLDR); p.ball(20,t+4.5,2.5,2.4,hexs('fcb840','fff0a0','ffffff'),edge=False,glow=True)
def stubble(fr,t,f):
    for y in(17,18):
        for x in range(14,27):
            if (x+y)%2 and fr.getpixel((x,t+y))[:3] in((252,216,184),(244,190,152),(154,95,69),(192,133,85),(220,160,112)): dot(fr,x,t+y,(122,74,70))
    for dx,dy in((-6,-1),(6,-1),(-5,3),(5,3)): dot(fr,20+dx,t+4+dy,(255,240,160))
    return fr
villager('miner',('2c1a30','38203a','45263a','633848','85505a'),('2a2e4a','464e70','6c7898','9caabe'),('7c4028','b06c30','dc9c3c'),miner,('9a5f45','c08555','dca070'),stubble)

# The clockmaker: parted grey hair, a monocle on a chain and a brass apron
def clock(p,t,fr):
    p.poly([(15,t+22),(25,t+22),(27,t+35),(13,t+35)],GOLDR)
    p.limb(15,t+22,17,t+19,.8,.8,BROWN,edge=False); p.limb(25,t+22,23,t+19,.8,.8,BROWN,edge=False)
    p.ball(20,t+28,2.8,2.8,GOLDR,lift=.2); p.ball(20,t+28,1.8,1.8,hexs('dcc8a4','f2e6c8','fffaea'),edge=False); p.px(20,t+27,LINE,1,2); p.px(20,t+28,LINE,2,1)
    for s in(-1,1): p.limb(20+s*.5,t+17.3,20+s*4,t+17,1.1,.6,hexs('8a86ac','b4b4cc','d8d8e8')) # moustache
def monocle(fr,t,f):
    d=ImageDraw.Draw(fr); d.ellipse([21,t+10,28,t+17],outline=(250,204,96,255)); d.arc([21,t+10,28,t+17],20,160,fill=(176,108,48,255))
    for x,y in((28,16),(29,17),(29,19),(28,21),(27,23),(26,24)): dot(fr,x,t+y,(244,200,92))
    dot(fr,22,t+11,(255,255,255))
    return fr
villager('clockmaker',('45405c','6a6888','8c8aa8','b4b4cc','d8d8e8'),('241c48','383068','54488c','786cb0'),('1c5058','287078','40949c'),clock,finish=monocle)

# The child: the villager with rows and columns taken out, and two hair buns
def buns(p,t,fr):
    for x in(11,29): p.ball(x,t+5,4,4,hexs('7c4028','b06c30','dc9c3c','f4c85c','fff0a8')); p.limb(x-2,t+8,x+2,t+8,1,1,CLOTH)
def shrink(fr,t,f):
    rows=[y for y in range(48) if y-t not in(2,5,8,22,25,28,31,33)]; cols=[x for x in range(40) if x not in(12,27)]
    o=Image.new('RGBA',(40,48)); a=fr.load(); b=o.load(); off=47-1-max(i for i,y in enumerate(rows) if any(a[x,y][3] for x in range(40)))
    for i,y in enumerate(rows):
        for j,x in enumerate(cols):
            if 0<=i+off<48: b[j+1,i+off]=a[x,y]
    return o
villager('child',('7c4028','b06c30','dc9c3c','f4c85c','fff0a8'),('742444','a83450','d05058','f07c70'),('1e3a3c','2e5a44','48804a'),buns,finish=shrink)

# A gentle ghost: pale, round eyes closed in a smile, waves while talking
PALE=hexs('4c6c9c','80a4c8','b0d0e4','d8eef4','ffffff')
def ghost(f):
    p=Pic(40,48); t=f/N*tau*2; y=23+round(sin(t)*1.5); wave=7<=f<=13
    low=[(10+i*2.5,y+(19 if i%2 else 14)+sin(t+i)*1.2) for i in range(9)]
    p.poly([(12,y),(10,y+13)]+low+[(30,y+13),(28,y)],PALE)
    p.ball(20,y-3,11,11.5,PALE,lift=.1)
    p.curve([(21,y-13),(23,y-17),(27+sin(t),y-16)],2.4,.8,PALE)
    p.limb(12,y+5,8.5,y+10+sin(t),2.6,2,PALE)
    if wave: p.limb(28,y+5,34,y-1+(f%2)*1.5,2.6,2.2,PALE)
    else: p.limb(28,y+5,31.5,y+10+sin(t),2.6,2,PALE)
    INK=(52,60,110)
    for x in(15,25):
        p.px(x-2,y-3,INK); p.px(x-1,y-4,INK,2,1); p.px(x+1,y-3,INK)
        p.px(x-3 if x<20 else x+1,y,(240,168,196),3,2)
    if wave and f%2: p.px(18,y+1,INK,4,3); p.px(19,y+3,(220,110,140),2,1)
    else: p.px(18,y+1,INK); p.px(19,y+2,INK,2,1); p.px(21,y+1,INK)
    return p.done((52,60,110))
save('wraith_gentle','idle',strip([[ghost(f) for f in range(N)]]))

# The young boar: round, striped, big eyes, no tusks. Same sheet layout as the boar
TAN=hexs('5c3440','8c5440','b87c4c','dca868','f4d494'); STRIPE=hexs('71403c','9a5f45','b87c4c'); CREAM=hexs('b89a80','dcc8a4','f2e6c8','fffaea')
def piglet(d,an,t):
    b=B(1); w=t*tau if an=='walk' else 0; bob=abs(sin(w))*1.5 if w else sin(t*tau)*.5; dark=BROWN[:4]
    def eyes(x,y):
        b.px(x-1.5,y+2,LINE,3,4); b.px(x-.5,y+2,(255,255,255),1,1)
    if d==2:
        for lx,ph in((-7,0),(-3,pi),(2,pi),(6,0)): b.limb(lx,6+bob,lx+sin(w+ph)*2.4 if w else lx,2+(max(0,cos(w+ph))*1.6 if w else 0),2,1.8,dark)
        b.curve([(-10,11+bob),(-13,13+bob),(-12,16+bob+sin(t*tau))],1,.8,TAN)
        b.ball(-2,10+bob,9.5,7,TAN)
        for yy,x0,x1 in((15,-7,1),(11.5,-10,0),(8,-8,-1)): b.limb(x0,yy+bob-1,x1,yy+bob,1,1,STRIPE,edge=False)
        hy=14+bob
        b.poly([(1,hy+4),(1,hy+11),(6,hy+6)],dark)
        b.ball(6,hy,7,6.6,TAN); b.ball(12,hy-2,3.2,3,PINK); b.px(12.5,hy-1,LINE,1,2)
        b.poly([(6,hy+5),(10,hy+11),(11,hy+3)],dark); b.poly([(7.5,hy+5),(9.5,hy+8),(10,hy+4)],PINK,edge=False)
        eyes(7.5,hy+2); b.px(4,hy-2,PINK[3],2,1)
    else:
        for i,lx in enumerate((-4.5,4.5)): b.limb(lx,6+bob,lx,2+(max(0,sin(w+i*pi))*2 if w else 0),2.2,2,dark)
        b.ball(0,10+bob,8.5,7.6,TAN)
        hy=15+bob+(0 if d==0 else 1)
        for s in(-1,1):
            b.poly([(s*3,hy+5),(s*10,hy+9),(s*8,hy)],dark); b.poly([(s*5,hy+4.5),(s*8.5,hy+7),(s*7.5,hy+2.5)],PINK,edge=False)
        if d==0:
            b.ball(0,hy,8,7,TAN); b.limb(0,hy+7,0,hy+3,1,1.6,STRIPE,edge=False)
            for s in(-1,1): b.limb(s*3.5,hy+6,s*4.5,hy+4,1,1,STRIPE,edge=False)
            b.ball(0,hy-2.8,3.8,2.8,PINK)
            for s in(-1,1): b.px(s*1.6-.5,hy-2,LINE,1,2); eyes(s*4.5,hy); b.px(s*6-1,hy-2.5,PINK[2],2,1)
        else:
            for x in(-4,0,4): b.limb(x*.7,hy+4,x,6+bob,1,1,STRIPE,edge=False)
            b.ball(0,hy+1,6.5,4.5,TAN,edge=False)
            for x in(-2.5,2.5): b.limb(x,hy+4,x*1.4,hy-3,1,1,STRIPE,edge=False)
            b.curve([(0,8+bob),(2+sin(t*tau),7+bob),(1,4.5+bob)],1,.8,dark)
    return b.p.done()
for a in('idle','walk'): save('young_boar',a,strip([[piglet(d,a,i/6) for i in range(6)] for d in range(3)]))
