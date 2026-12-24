import sys,os; sys.path.insert(0,os.path.dirname(__file__)); from beasts import *
src=Image.open('assets/art/villager/idle.png').convert('RGBA')
HAIR=[(120,46,50),(164,70,52),(212,108,56),(240,152,76),(255,206,122)]; BLUE=[(64,72,128),(92,110,172),(116,136,192),(138,158,206)]; RED=[(124,32,64),(172,46,72),(214,72,76)]; SKIN=[(214,142,116),(244,190,152),(252,216,184)]
def re(name,hair,cloth,scarf,extra=None,skin=None):
    o=src.copy(); m={}
    for a,b in((HAIR,hair),(BLUE,cloth),(RED,scarf),(SKIN,skin)):
        if b: m.update(zip(a,hexs(*b)))
    p=o.load()
    for y in range(o.height):
        for x in range(o.width):
            c=p[x,y]
            if c[3] and c[:3] in m: p[x,y]=(*m[c[:3]],255)
    if extra:
        for f in range(o.width//40):
            fr=o.crop((f*40,0,f*40+40,48)); ys=[y for y in range(48) for x in range(40) if fr.getpixel((x,y))[3]]; top=min(ys); q=Pic(40,48); extra(q,top); h=q.done((42,26,48)); fr.alpha_composite(h); o.paste(fr,(f*40,0))
    os.makedirs('assets/art/villager_'+name,exist_ok=True); o.save(f'assets/art/villager_{name}/idle.png')
def witch(p,t): p.poly([(12,t+7),(20,t-9),(28,t+7)],hexs('2c1a48','44286c','60388c','8050ac','a878cc')); p.limb(9,t+7.5,31,t+7.5,1.6,1.6,hexs('2c1a48','44286c','60388c','8050ac','a878cc')); p.limb(13.5,t+5,26.5,t+5,1,1,GOLDR,edge=False)
def cap(p,t): p.poly([(12,t+6),(14,t),(24,t-1),(28,t+6)],hexs('1e3a3c','2e5a44','48804a','74a650','acca68')); p.limb(10,t+6,30,t+6,1.4,1.4,hexs('1e3a3c','2e5a44','48804a','74a650','acca68')); p.limb(26,t+1,31,t-5,1.2,.7,CLOTH)
def band(p,t): p.limb(12.5,t+7,27.5,t+7,1.3,1.3,CLOTH)
def beard(p,t): p.ball(20,t+20,5.5,4,hexs('8a86ac','a8a6c8','c8c8e0','e8e8f4','ffffff'))
def apron(p,t): pass
re('elder',('6a6888','8c8aa8','b4b4cc','d8d8e8','ffffff'),('5a3048','7c4460','a05c74','bc7c90'),('b06c30','dc9c3c','f4c85c'),beard)
re('witch',('241c48','383068','54488c','786cb0','a89cd4'),('383068','54488c','786cb0','a89cd4'),('5c2448','8c3458','bc4c60'),witch)
re('hunter',('4a2836','5c3440','71403c','9a5f45','c08555'),('2e5a44','48804a','74a650','acca68'),('2a2e4a','464e70','6c7898'),cap)
re('smith',('2c1a30','38203a','45263a','633848','85505a'),('5a4038','7a5848','98745c','b89474'),('2a2e4a','464e70','6c7898'),band,('9a5f45','c08555','dca070'))
re('lumberjack',('4a2028','74302c','9c4430','c86440','e08c54'),('742444','a83450','d05058','f07c70'),('1e3a3c','2e5a44','48804a'))
re('keeper',('7c4028','b06c30','dc9c3c','f4c85c','fff0a8'),('1c5058','287078','40949c','68b8b8'),('4a1838','742444','a83450'))
W=hexs('4a2836','71403c','9a5f45','c08555','e0b478')
def mk(d,n,frames):
    os.makedirs('assets/art/'+d,exist_ok=True); w,h=frames[0].size; o=Image.new('RGBA',(w*len(frames),h))
    for i,f in enumerate(frames): o.paste(f,(i*w,0))
    o.save(f'assets/art/{d}/{n}.png')
def fr(f,w=40,h=64): p=Pic(w,h); f(p); return p.done()
# lost things and mana
def axe(p,t): p.limb(10,25+sin(t*tau),22,11+sin(t*tau),1.4,1.4,W); p.poly([(18,8+sin(t*tau)),(26,8+sin(t*tau)),(27,17+sin(t*tau)),(21,16+sin(t*tau))],STEEL)
def purse(p,t): y=sin(t*tau); p.ball(16,20+y,7.5,7,BROWN); p.poly([(12,14+y),(10,9+y),(16,11.5+y),(22,9+y),(20,14+y)],BROWN); p.limb(12.5,13.8+y,19.5,13.8+y,1.1,1.1,GOLDR); p.px(15,19+y,GOLDR[3],3,3)
def keep(p,t): y=sin(t*tau); p.curve([(16+cos(a)*6,12+y+sin(a)*5) for a in[i*tau/10+.1 for i in range(11)]],1,1,GOLDR); p.poly([(16,16+y),(20.5,20+y),(16,26+y),(11.5,20+y)],hexs('5c2448','a83450','d05058','f07c70','ffd0c0'))
MANA=hexs('2c2c8c','3c5cd0','4c9cf0','8cdcfc','f0ffff')
def drop(p,t): y=sin(t*tau)*1; p.ball(16,20+y,5,5.4,MANA); p.poly([(11.6,18+y),(16,8+y),(20.4,18+y)],MANA,edge=False); p.px(13.5,17+y,(255,255,255),2,3)
def orb(p,t):
    y=sin(t*tau)*1; p.ball(16,17+y,8.6,8.6,MANA)
    q=[(16+cos(a*pi/4-pi/2)*(6.4 if a%2==0 else 2.2),17+y+sin(a*pi/4-pi/2)*(6.4 if a%2==0 else 2.2)) for a in range(8)]; p.poly(q,hexs('8cdcfc','c8f4ff','f0ffff','ffffff','ffffff'),edge=False); a=t*tau
    for k in(0,pi): p.px(16+cos(a+k)*12,17+y+sin(a+k)*5,(255,240,160),2,2)
for n,f in dict(axe=axe,savings=purse,keepsake=keep,mana_drop=drop,mana_orb=orb).items(): mk(n,'idle',[fr(lambda p,i=i:f(p,i/8),32,32) for i in range(8)])
def sign(ch,ramp):
    p=Pic(12,16)
    if ch=='!': p.poly([(3.5,1),(8.5,1),(7.5,9.5),(4.5,9.5)],ramp); p.ball(6,13,2,2,ramp)
    else: p.limb(2.5,8,5,11,1.5,1.5,ramp); p.limb(5,11,10,3.5,1.5,1.5,ramp)
    return p.done()
sign('!',GOLDR).save('assets/art/ui/quest_new.png'); sign('v',BOG[1:]+hexs('e4ffb8')).save('assets/art/ui/quest_done.png')

# A piece of a counter, as wide as a tile so they join. Light top, planks in front
os.makedirs('assets/art/items',exist_ok=True)
c=Image.new('RGBA',(32,44)); p=c.load(); w=[(42,26,48)]+W
for y in range(44):
    for x in range(32):
        if y in(0,43): k=0
        elif y<15: k=5 if y==1 else 4 if (y*5+x//9*3)%7 else 3
        elif y==15: k=5
        elif y==16: k=1
        elif y>39: k=1
        else:
            q=x%16; k=0 if q==15 and 18<y<38 else 2 if q in(0,14) or y in(18,38) else 3
            if y==17: k=2
        p[x,y]=(*w[k],255)
c.save('assets/art/counter.png')
# With a white runner under what lies on it: folded over the edge, pointed below, gold along its sides
CL=hexs('8a86ac','b4b4cc','d8d8e8','f0f0f8','ffffff'); GD=hexs('8c4c30','dc9c3c','f4c85c')
for y in range(1,43):
    for x in range(4,28):
        d=min(x-4,27-x); tip=35+min(6,int(d*.6))
        if y>tip: continue
        side=d<2 or y>tip-2
        if side: k=GD[2] if y<15 and d<2 or d==1 or y==tip-1 else GD[1]
        else: k=CL[4] if y<14 else CL[2] if y in(14,15) else CL[3] if x>22 else CL[4]
        if y==15 and side: k=GD[0]
        p[x,y]=(*k,255)
    if y>15:
        for x in range(4,28):
            d=min(x-4,27-x); tip=35+min(6,int(d*.6))
            if y==tip+1: p[x,y]=(42,26,48,255)
c.save('assets/art/counter_runner.png')
def still(n,f): fr(f,32,32).save(f'assets/art/items/{n}.png')
def gem(p): p.poly([(8,13),(12,7),(20,7),(24,13),(16,26)],hexs('5c2448','a83468','e05890','ff98b8','ffe0ec')); p.limb(9,13,23,13,.6,.6,hexs('ff98b8','ffc8d8','ffe0ec','ffffff','ffffff'),edge=False); p.px(12,9,(255,255,255),3,2)
def trinket(p): p.ball(16,18,8,8,GOLDR); p.ball(16,18,4,4,MANA); p.curve([(16+cos(a)*3,7+sin(a)*3) for a in[i*tau/10 for i in range(11)]],1,1,GOLDR)
def parcel(p):
    P=hexs('2c1a48','44286c','60388c','8050ac','a878cc'); p.poly([(6,12),(26,12),(26,27),(6,27)],P); p.limb(16,12,16,27,1.4,1.4,GOLDR,edge=False); p.limb(6,18,26,18,1.4,1.4,GOLDR,edge=False); p.curve([(16,12),(10,6),(9,11),(16,12)],1.1,1.1,GOLDR); p.curve([(16,12),(22,6),(23,11),(16,12)],1.1,1.1,GOLDR)
def potion(p): p.ball(16,20,7.6,7.6,MANA); p.limb(16,9,16,13,2.4,2.4,MANA); p.limb(13.6,8,18.4,8,1.4,1.4,W); p.px(12,17,(255,255,255),2,3)
for n,f in dict(gemstone=gem,trinket=trinket,parcel=parcel,mana_potion=potion).items(): still(n,f)
def rug():
    im=Image.new('RGBA',(100,36)); p=im.load(); C=hexs('742444','a83450','d05058'); G=hexs('dc9c3c','f4c85c'); B=hexs('1c5058','287078','40949c')
    for y in range(36):
        for x in range(100):
            if x<4 or x>95:
                if y%3!=0 and 2<y<33: p[x,y]=(*(G[1] if x in(0,99) else G[0]),255)
                continue
            d=min(x-4,95-x,y,35-y); u=abs((x-50+.5))%24; v=abs(y-17.5)
            if d==0: k=(42,26,48)
            elif d<3: k=G[1] if d==1 else G[0]
            elif d<6: k=B[1] if (x//3+y//3)%2 else B[2]
            elif d==6: k=C[0]
            else: k=G[1] if abs(u-12)+v<3.2 else C[2] if abs(u-12)+v<8 else C[1]
            p[x,y]=(*k,255)
    im.save('assets/art/rug.png')
rug()
fr(lambda p:(p.ball(16,20,10,5,hexs('2c1a48','44286c','60388c','8050ac','a878cc')),p.px(6,20,GOLDR[3],2,2),p.px(25,20,GOLDR[3],2,2)),32,32).save('assets/art/cushion.png')
def hood(p,t): p.poly([(11,t+9),(13,t),(20,t-4),(27,t),(29,t+9),(26,t+5),(20,t+3),(14,t+5)],hexs('5a3048','8c4c30','b8763c','dca050','f4cc80'))
re('peddler',('2c1a30','38203a','45263a','633848','85505a'),('5a3048','8c4c30','b8763c','dca050'),('1e3a3c','2e5a44','48804a'),hood,('9a5f45','c08555','dca070'))
o=Image.open('assets/art/villager_peddler/idle.png').convert('RGBA'); n=o.width//40
for f in range(n): # Sits: the legs are crossed under a robe
    a=o.crop((f*40,0,f*40+40,48)); b=Image.new('RGBA',(40,48)); top=a.crop((0,0,40,38)); b.alpha_composite(fr(lambda p:(p.ball(20,40,11,4.6,hexs('5a3048','8c4c30','b8763c','dca050','f4cc80')),p.ball(12,42,3,2,BROWN),p.ball(28,42,3,2,BROWN)),40,48)); b.alpha_composite(top,(0,3)); o.paste(b,(f*40,0))
o.save('assets/art/villager_peddler/idle.png')
