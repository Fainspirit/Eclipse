import sys,os,math; sys.path.insert(0,os.path.dirname(__file__))
from paint import *
sin,cos,pi,tau=math.sin,math.cos,math.pi,math.tau
BROWN=hexs('4a2836','71403c','9a5f45','c08555','e0b478'); MANE=hexs('2c1a30','45263a','633848','85505a','a86c68')
BONE=hexs('8a6a60','b89a80','dcc8a4','f2e6c8','fffaea'); PINK=hexs('8a3f50','b45e62','d98478','f0a890','ffd0b4')
STONE=hexs('3a3a55','565a74','7a8096','a2a9b8','ced6dc'); WOOL=hexs('6d6f92','9498b4','bcc2d4','dde2ec','fbfcff')
FIRE=hexs('a82838','dc4a30','f48030','fcb840','fff0a0'); COAL=hexs('241828','3a2434','583440','7c4a4c','a0685c')
ICE=hexs('2c4c94','4680c4','6cb4e4','a4e0f4','f0feff'); FROST=hexs('3c5a9c','6a8cc8','9cbce4','c8e0f6','ffffff')
SAND=hexs('6c3c40','985c48','c48850','e4b468','f8dc98'); MAW=hexs('3c1030','601c3c','8c2c48','b44454','d86860')
BOG=hexs('1e3a3c','2e5a44','48804a','74a650','acca68'); BELLY=hexs('6c7848','98a05c','c4c47c','e4e0a4','f8f6cc')
CAP=hexs('5c2448','8c3458','bc4c60','e07468','f8a884')
STEEL=hexs('2a2e4a','464e70','6c7898','9caabe','dce6ee'); GOLDR=hexs('7c4028','b06c30','dc9c3c','f4c85c','fff0a8'); CLOTH=hexs('4a1838','742444','a83450','d05058','f07c70')
SHROUD=hexs('241c48','383068','54488c','786cb0','a89cd4'); VOID=hexs('100c20','181230','201840','2c2050','382860')
TEAL=(110,250,220)
class B:
    def __init__(s,k,w=48,h=48,foot=42): s.k=k; s.p=Pic(int(w*k),int(h*k)); s.cx=w*k/2; s.f=foot*k
    def P(s,x,y): return s.cx+x*s.k,s.f-y*s.k
    def ball(s,x,y,rx,ry,r,**a): s.p.ball(*s.P(x,y),rx*s.k,ry*s.k,r,**a)
    def limb(s,x0,y0,x1,y1,a,b,r,**q): s.p.limb(*s.P(x0,y0),*s.P(x1,y1),a*s.k,b*s.k,r,**q)
    def curve(s,pts,a,b,r,**q): s.p.curve([s.P(*q0) for q0 in pts],a*s.k,b*s.k,r,**q)
    def poly(s,pts,r,**q): s.p.poly([s.P(*q0) for q0 in pts],r,**q)
    def px(s,x,y,c,w=1,h=1,glow=False): s.p.px(*s.P(x,y),c,max(1,round(w*s.k)),max(1,round(h*s.k)),glow)
    def eye(s,x,y,sz=1,**q): s.p and eye(s.p,*s.P(x,y),s.k*sz,**q)
def horn(b,x,y,side,ramp,big=1): # curled
    b.curve([(x+side*(1+4.5*big*(1-cos(a))/1.4)*1.0,y+4*big*sin(a)) for a in [i*pi*1.45/8 for i in range(9)]],2.4*big,.8,ramp)
def boar(d,an,t,k=1,ram=False,boss=False):
    b=B(k); w=t*tau if an in('walk','charge') else 0; hurt=an=='hurt'; ch=an in('charge','windup'); bob=abs(sin(w))*1.5 if an in('walk','charge') else sin(t*tau)*.5
    if an=='windup': bob=-1.5+sin(t*tau*3)*.6
    body,mane=(WOOL,WOOL) if ram else (BROWN,MANE); leg=STONE if ram else MANE; face=STONE if ram else BROWN; st=4 if an=='charge' else 2.6
    if d==2:
        x=-2 if ch and an=='windup' else 0
        for i,(lx,ph) in enumerate([(-8,0),(6,pi),(-5,pi),(9,0)]): b.limb(lx+x,8+bob,lx+x+sin(w+ph)*st,2+max(0,cos(w+ph))*2*(w!=0),2.6,2.2,leg)
        b.limb(-13,14+bob,-17,18+bob+sin(t*tau)*2,1.4,1,mane)
        b.ball(-2+x,14+bob,13,9.5,body)
        if ram:
            for a in range(5): b.ball(-11+a*5+x,20+bob-abs(a-2)*1.4,3.8,3.4,WOOL,edge=a%2==0)
        else:
            for a in range(6): b.poly([(-10+a*4+x,20+bob),(-9+a*4+x,27+bob-abs(a-3)),(-5+a*4+x,20+bob)],MANE)
        hy=13+bob-(3 if ch else 0); hx=11+x+(2 if an=='charge' else 0)
        b.ball(hx,hy,7.5,7.2,face); b.ball(hx+6,hy-2,4,3.6,PINK if not ram else STONE); b.px(hx+7,hy-1,LINE,1,1.6)
        if ram: horn(b,hx-3,hy+3,-1,BONE,1.15)
        else:
            b.curve([(hx+4,hy-4),(hx+7.5,hy-3.5),(hx+8.5,hy+1)],1.5,.7,BONE); b.poly([(hx-4,hy+5),(hx-4,hy+11),(hx+1,hy+6)],BROWN)
        b.eye(hx+2,hy+2,shut=hurt,iris=(230,70,50) if ch else (236,176,60))
    else:
        for i,lx in enumerate((-6.5,6.5)): b.limb(lx,8+bob,lx,2+max(0,sin(w+i*pi))*3,2.8,2.4,leg)
        b.ball(0,14+bob,10.5,10,body)
        if ram:
            for a in range(5): b.ball(-8+a*4,21+bob-abs(a-2)*1.2,3.6,3.2,WOOL,edge=a%2==0)
        else:
            for a in range(4): b.poly([(-6+a*3,21+bob),(-4.5+a*3,29+bob-abs(a-1.5)),(-1+a*3,21+bob)],MANE)
        if d==0:
            hy=11+bob-(3 if ch else 0); b.ball(0,hy,8,7.4,face)
            if not ram:
                for s in(-1,1): b.poly([(s*8,hy+4),(s*9,hy+11),(s*3,hy+7)],BROWN)
            b.ball(0,hy-3,4.6,3.6,PINK if not ram else STONE)
            for s in(-1,1):
                b.px(s*1.8-.5,hy-2.5,LINE,1,1.6)
                if ram: horn(b,s*5,hy+3,s,BONE,1.1)
                else: b.curve([(s*4.5,hy-5),(s*7,hy-4),(s*7.2,hy+.5)],1.5,.7,BONE)
            for s in(-1,1): b.eye(s*4,hy+2,shut=hurt,iris=(230,70,50) if ch else (236,176,60),flip=-s)
        else:
            b.limb(0,12+bob,sin(t*tau)*2,5+bob,1.5,1,mane)
            if ram:
                for s in(-1,1): horn(b,s*6,20+bob,s,BONE,1)
            else:
                for s in(-1,1): b.poly([(s*8,19+bob),(s*8,26+bob),(s*3,22+bob)],BROWN)
    if boss and d!=1: b.px(-1 if d==0 else 9,22+bob-(3 if ch else 0),TEAL,2,2,True)
    return b.p.done(flash=.55 if hurt and t<.5 else 0)
def imp(d,an,t,k=1,cold=False,boss=False):
    b=B(k); hurt=an=='hurt'; cast=an=='cast'; y=17+sin(t*tau)*2+(2 if cast else 0); F=ICE if cold else FIRE; core=FROST if cold else COAL
    if cold: # a crystal with shards around it
        for i in range(5):
            a=t*tau*(2 if cast else 1)/5*1+i*tau/5; r=15 if not cast else 12; sx,sy=cos(a)*r,sin(a)*5
            if sy>0: b.poly([(sx,y+sy+4),(sx+2,y+sy),(sx,y+sy-4),(sx-2,y+sy)],F)
        b.poly([(0,y+15),(8,y+6),(8,y-4),(0,y-14),(-8,y-4),(-8,y+6)],F)
        b.poly([(0,y+15),(8,y+6),(3,y+4),(0,y+6)],F,shade=.7); b.poly([(8,y+6),(8,y-4),(3,y-3),(3,y+4)],F,shade=.3); b.poly([(-8,y+6),(0,y+15),(0,y+6),(-3,y+4)],F,shade=.95)
        b.poly([(0,y-14),(8,y-4),(3,y-3),(-3,y-3)],F,shade=.1)
        if boss:
            for s in(-1,1): b.poly([(s*7,y+7),(s*15,y+17),(s*9,y+1)],F); b.poly([(s*8,y-2),(s*17,y-1),(s*7,y-7)],F)
            b.poly([(-3,y+13),(0,y+24),(3,y+13)],F)
        if d!=1:
            ox=0 if d==0 else 3
            b.ball(ox,y+1,4.4,4.6,VOID)
            if hurt: b.px(ox-3,y+1,TEAL,6,1.2)
            else: b.ball(ox,y+1,2.6 if not cast else 3.4,3 if not cast else 3.6,hexs('ff6ca0','ff8cb0','ffc0d0','ffffff','ffffff') if cast else FROST,edge=False); b.px(ox-.6+(0 if d==0 else .8),y+2,LINE,1.4,2.4)
        for i in range(5):
            a=t*tau*(2 if cast else 1)/5+i*tau/5; r=15 if not cast else 12; sx,sy=cos(a)*r,sin(a)*5
            if sy<=0: b.poly([(sx,y+sy+4),(sx+2,y+sy),(sx,y+sy-4),(sx-2,y+sy)],F)
    else:
        lean=0 if d!=2 else -4
        for i,(x,h0) in enumerate([(-7,14),(7,14),(-4,20),(4,19),(0,24)]):
            fl=sin(t*tau*2+i*1.7)*2; b.curve([(x,y),(x*.8+fl*.4+lean*.5,y+h0*.55),(x*.45+fl+lean,y+h0)],6.2,.7,F)
        b.ball(0,y-1,9.5,9,F); b.ball(0 if d!=2 else 1.5,y-2,7.6,7,core)
        for s in(-1,1):
            if d==2 and s<0: continue
            ax=s*9 if d!=2 else 5; ay=y-3+(7 if cast else sin(t*tau+s)*1.5); b.limb(ax*.8,y-4,ax*1.15,ay,2.2,2.8,core); 
            if cast: b.ball(ax*1.2,ay+5,3.4,4,F)
        b.curve([(0,y-9),(1.5*sin(t*tau),y-13),(3*sin(t*tau+1),y-16)],4,.8,core)
        if boss:
            for s in(-1,1): b.curve([(s*5,y+5),(s*10,y+10),(s*9,y+17)],2.4,.7,COAL)
        if d!=1:
            for s in(-1,1):
                ex=s*3 if d==0 else 2.5+s*2.2
                if hurt: b.px(ex-1.5,y-1,FIRE[4],3,1)
                else: b.poly([(ex-s*-2,y+2.5),(ex+s*2,y+1),(ex+s*1,y-1.5),(ex-s*1.5,y-1)],hexs('ffd850','ffe880','fff4b0','ffffff','ffffff'),edge=False)
            b.px((-2.5 if d==0 else 1),y-5,FIRE[3],5 if not cast else 4,1 if not cast else 2.6)
    return b.p.done(flash=.55 if hurt and t<.5 else 0)
def worm(d,an,t,k=1,boss=False):
    b=B(k); hurt=an=='hurt'; bite=an=='cast'; sw=sin(t*tau)*2; lean={0:0,1:0,2:4}[d]; H=26+(3 if bite else 0)-(4 if hurt else 0)
    b.ball(0,2,12,4.5,SAND); 
    for i in range(6):
        u=i/5; x=sw*sin(u*2.4)+lean*u*u*1.8; y=3+H*u*.8
        b.ball(x,y,8.6-u*1.2,5.2,SAND)
        if i%2 and d!=1: b.ball(x+(2 if d==2 else 0),y-1.5,5-u,1.7,hexs('985c48','c48850','e4b468','f8dc98','fff2c4'),edge=False)
    x=sw*sin(2.4)+lean*1.8; y=3+H*.88
    if d==1: b.ball(x,y+1,8.4,7,SAND)
    else:
        mx=x+(3 if d==2 else 0); r=7.4+(1.4 if bite else 0)
        b.ball(x,y+1,9,8,SAND); b.ball(mx,y,r*(.75 if d==2 else 1),r*.86,MAW); b.ball(mx,y-.4,r*.5,r*.5,VOID)
        for i in range(8):
            a=i*tau/8+.2; q=(.75 if d==2 else 1); ox,oy=cos(a)*r*q,sin(a)*r*.86; b.poly([(mx+ox*.98-oy*.2,y+oy*.98+ox*.2),(mx+ox*.98+oy*.2,y+oy*.98-ox*.2),(mx+ox*.5,y+oy*.5)],BONE,edge=False)
        for s in(-1,1): b.eye(x+s*6+(1 if d==2 else 0),y+7,.8,shut=hurt,iris=(120,220,90),flip=-s if d==0 else 1)
    if boss:
        for s in(-1,1): b.curve([(x+s*6,y+6),(x+s*12,y+9),(x+s*13,y+16)],2.8,.7,BONE)
        for i in range(3): b.poly([(-10+sw,5+i*6),(-15,9+i*6),(-8+sw,9+i*6)],BONE); b.poly([(10+sw,5+i*6),(15,9+i*6),(8+sw,9+i*6)],BONE)
    for i in range(7): a=i*2.4; b.ball(-11+i*3.7,1+sin(a)*1.2,2.4,1.9,SAND)
    return b.p.done(flash=.55 if hurt and t<.5 else 0)
def frog(d,an,t,k=1,boss=False):
    b=B(k); hurt=an=='hurt'; leap=an=='leap'; q=-2.5 if an=='windup' else 0; br=sin(t*tau)*.7 if not leap else 2; y=10+br*.5+q*.6+(3 if leap else 0)
    for s in(-1,1):
        if d==2 and s<0: continue
        if leap: b.curve([(s*8 if d!=2 else -7,y-3),(s*13 if d!=2 else -12,y-6),(s*14 if d!=2 else -16,y-12)],4,2.2,BOG)
        else: b.ball(s*10.5 if d!=2 else -7,6,5.5,6,BOG); b.ball(s*12 if d!=2 else -4,1.6,5,2,BOG)
    b.ball(0,y,12+(-q*.4),9.4+br+q*.4,BOG)
    if d!=1: b.ball(0 if d==0 else 4,y-3,8.5,5.6,BELLY,edge=False)
    caps=[(-5,8,3.6),(4,9.4,4.4),(0,10,3)] if d!=2 else [(-7,7,4.2),(-2,9.6,3.6)]
    if boss: caps=[(-8,8,4.6),(8,8,4.6),(0,13,6.5)] if d!=2 else [(-9,7,5),(-3,12,6)]
    for x,yy,r in caps:
        b.limb(x,y+yy-4,x,y+yy,1.6,1.4,BONE); b.ball(x,y+yy+1,r,r*.72,CAP); b.px(x-r*.4,y+yy+2.2,(255,236,210),1.4,1.2); b.px(x+r*.3,y+yy+1.2,(255,236,210),1.2,1)
    for s in(-1,1):
        fx=s*7 if d!=2 else 7+s*1.5
        if d!=1 or True: b.limb(fx,y-4,fx+s*(1.5 if d!=2 else 0),1.5 if not leap else y-10,2.4,2,BOG)
        if d!=2: b.ball(s*6.5,y+7,4,4,BOG)
    if d==2: b.ball(6.5,y+7,4.2,4.2,BOG)
    if d!=1:
        for s in((-1,1) if d==0 else (1,)): b.eye(s*6.5 if d==0 else 8,y+7.4,1.1,shut=hurt,iris=(250,120,60),flip=-s if d==0 else 1,angry=an!='idle')
        mx=0 if d==0 else 8; w=6 if d==0 else 4
        b.px(mx-w,y+.5,LINE,2*w,1); b.px(mx-w-1,y+1.5,LINE,1,1); 
        if d==0: b.px(mx+w,y+1.5,LINE,1,1)
        if boss: c=y+(15 if d==0 else 10.5); b.poly([(mx-3,c),(mx-3,c+4),(mx,c+1.5),(mx+3,c+4),(mx+3,c)],GOLDR)
    return b.p.done(flash=.55 if hurt and t<.5 else 0)
def knight(d,an,t,k=1,boss=False):
    b=B(k); hurt=an=='hurt'; w=t*tau if an in('walk','charge') else 0; bob=abs(sin(w))*1.2 if w else sin(t*tau)*.4; wind=an=='windup'; go=an=='charge'
    side=d==2; 
    if boss: 
        if d!=1: b.poly([(-9,22+bob),(9,22+bob),(12+sin(t*tau)*1.5,3),(-12+sin(t*tau)*1.5,3)] if not side else [(-3,22+bob),(3,22+bob),(-3,3),(-13+sin(t*tau)*2,4)],CLOTH)
    for i,s in enumerate((-1,1)):
        lx=s*4 if not side else s*1.5; sw=sin(w+i*pi)*3; b.limb(lx,9+bob,lx+(sw if side else 0),2+(max(0,sw)*.8 if not side else max(0,cos(w+i*pi))*1.5*(w!=0)),2.6,3,STEEL)
    def sword():
        ax=(-10 if d==0 else 10) if not side else 3
        if wind: h0,h1=(ax,20),(ax*1.3 if not side else -6,33)
        elif go: h0,h1=((ax*.7,10),(ax*.7,-3)) if d==0 else ((ax*.7,22),(ax*.7,36)) if d==1 else ((9,13),(24,13))
        else: h0,h1=(ax,12),((ax*1.25,24) if not side else (8,24))
        b.limb(*h0,*h1,1.5,1,STEEL,lift=.25); b.limb(h0[0]-2.5,h0[1]+1,h0[0]+2.5,h0[1]+1,1.2,1.2,GOLDR); b.ball(*h0,2.4,2.4,STEEL)
    def shield():
        sx=(5 if d==0 else -5) if not side else 7; sy=12+bob
        if wind or go: sx+=(5 if d==0 else -5) if not side else -9
        pts=[(-5.5,6),(5.5,6),(5.5,-1),(0,-8),(-5.5,-1)]; m=.6 if side else 1
        b.poly([(sx+x*m,sy+y) for x,y in pts],GOLDR); b.poly([(sx+x*m*.72,sy+y*.72) for x,y in pts],CLOTH); b.px(sx-.7*m,sy+3,GOLDR[4],1.4,7)
    if d==1: shield(); sword()
    b.ball(0,14+bob,7.6 if not side else 6.4,7.4,STEEL); b.limb(-6 if not side else -4,9+bob,6 if not side else 4,9+bob,1.5,1.5,GOLDR)
    for s in(-1,1):
        if side and s<0: continue
        b.ball(s*8 if not side else 0,18+bob,3.6,3.2,STEEL)
    hy=25+bob; b.ball(0 if not side else 1,hy,7.4,7.6,STEEL)
    if d!=1:
        vx=0 if not side else 4; b.poly([(vx-5.4,hy+2.5),(vx+(5.4 if not side else 4),hy+2.5),(vx+(5.4 if not side else 4),hy-1),(vx+1.5,hy-2),(vx+1,hy-6),(vx-1,hy-6),(vx-1.5,hy-2),(vx-5.4,hy-1)],VOID)
        for s in((-1,1) if not side else (0,)): b.px(vx+s*3-1,hy+1.6,TEAL if not hurt else (255,120,120),2,2 if not hurt else 1,True)
    if boss: b.poly([(-7,hy+5),(-8,hy+13),(-4,hy+8.5),(0,hy+15),(4,hy+8.5),(8,hy+13),(7,hy+5)],GOLDR); b.px(-1,hy+8,(255,90,110),2,2)
    else: b.curve([(0,hy+7),(-1 if not side else -3,hy+11),(-3 if not side else -8,hy+9+sin(t*tau))],2,2.6,CLOTH)
    if d!=1: 
        if side: sword(); shield()
        else: sword(); shield()
    return b.p.done(flash=.55 if hurt and t<.5 else 0)
def wraith(d,an,t,k=1,alpha=1.0,boss=False):
    b=B(k); hurt=an=='hurt'; cast=an=='cast'; y=20+sin(t*tau)*1.6; sx=0 if d!=2 else 2
    n=5; low=[(-10+i*20/(2*n),(2 if i%2 else 7)+sin(t*tau+i)*1.6) for i in range(2*n+1)]
    b.poly([(-7,y+4),(-10,12)]+low+[(10,12),(7,y+4)],SHROUD)
    b.ball(0,y+2,9,10,SHROUD); b.poly([(-6+sx*0,y+9),(-2-sx*2,y+17+sin(t*tau)),(5,y+9)],SHROUD)
    if d!=1:
        b.ball(sx,y+1,6,6.6,VOID)
        for s in(-1,1):
            ex=sx+s*2.7
            if hurt: b.px(ex-1,y+1,(255,130,150),2,1,True)
            else: b.ball(ex,y+2,1.7,2.2 if not cast else 2.8,hexs('58e8c8','8cf4dc','c8fff0','ffffff','ffffff'),edge=False,glow=True)
        if cast: b.ball(sx,y-3,1.8,2.2,CLOTH,edge=False)
    for s in(-1,1):
        if d==2 and s<0: continue
        hx=s*11 if d!=2 else 8; hy=y-6+(9 if cast else sin(t*tau+s)); b.limb(s*6 if d!=2 else 2,y-4,hx,hy,3,2.4,SHROUD)
        if d!=1 and s==1: b.ball(hx,hy-5,2.8,3.2,GOLDR); b.px(hx-1,hy-3.8,(255,250,190),2,2,True)
    return b.p.done(flash=.55 if hurt and t<.5 else 0,alpha=alpha)
def gazer(d,an,t,k=1): # the palace's great eye
    b=B(k); hurt=an=='hurt'; cast=an=='cast'; y=22+sin(t*tau)*2
    for s in(-1,1):
        for i in range(4):
            a=.9-i*.42+sin(t*tau)*.22; L=19-i*2.2; b.limb(s*8,y+1-i*2,s*(8+cos(a)*L*.75),y+1-i*2+sin(a)*L,2.6,1.3,GOLDR)
    b.ball(0,y,12.5,12.5,hexs('2c5a5c','44847c','74b09c','a8d8bc','e0f8e0'))
    if d==1: 
        for i in range(3): b.limb(-6+i*6,y+8,-5+i*5,y-7,1.1,.7,GOLDR)
    else:
        ox=0 if d==0 else 4
        if hurt: b.limb(-8+ox,y,8+ox,y,1.5,1.5,GOLDR)
        else:
            b.ball(ox,y,9*(.8 if d==2 else 1),8.6,hexs('b8a8a0','d8ccc0','f0ead8','fffaf0','ffffff')); b.ball(ox*1.5,y,5.6,5.8,CLOTH if cast else GOLDR); b.ball(ox*1.5,y,2.2 if not cast else 1.4,4.2,VOID,edge=False); b.px(ox*1.5-3,y+3.5,(255,255,255),2,2)
    b.poly([(-5,y+11),(-6,y+17),(-2.5,y+14),(0,y+19),(2.5,y+14),(6,y+17),(5,y+11)],GOLDR)
    for i in range(3): b.curve([(-5+i*5,y-11),(-5+i*5+sin(t*tau+i)*1.5,y-15),(-5+i*5+sin(t*tau+i+1)*2.5,y-19)],1.8,.7,hexs('2c5a5c','44847c','74b09c','a8d8bc','e0f8e0'))
    return b.p.done(flash=.55 if hurt and t<.5 else 0)
SLIME=hexs('1c6c70','24a078','58cc7c','a0ee84','e4ffb8')
def slimeking(d,an,t,k=1):
    b=B(k); hurt=an=='hurt'; s0=sin(t*tau)*1.2; sq={'windup':-4,'leap':5,'hurt':-2}.get(an,s0); rx=17-sq*.7; ry=12.5+sq*.8; y=ry*.86+(4 if an=='leap' else 0)
    b.ball(0,y,rx,ry,SLIME)
    if an!='leap': b.ball(0,3,rx*1.04,4,SLIME,edge=False)
    b.ball(-rx*.4,y+ry*.45,4,2.6,hexs('a0ee84','e4ffb8','ffffff','ffffff','ffffff'),edge=False)
    for s in(-1,1): b.curve([(s*rx*.55,y+ry*.72),(s*rx*.75,y+ry*.95),(s*rx*.7,y+ry*.95+5)],2.6,.8,BONE)
    if d!=1:
        ox=0 if d==0 else 6
        for s in(-1,1): b.eye(ox+s*5.5,y+1,1.3,shut=hurt,iris=(236,90,60),flip=-s if d==0 else 1)
        b.px(ox-3,y-3.5,LINE,6,1); b.poly([(ox-2.5,y-4),(ox-1.2,y-7),(ox,y-4)],BONE,edge=False)
    else: b.ball(0,y,4,4,GOLDR)
    cy=y+ry-1; b.poly([(-6,cy-1),(-7.5,cy+7),(-3.4,cy+3),(0,cy+9),(3.4,cy+3),(7.5,cy+7),(6,cy-1)],GOLDR); b.px(-1,cy+3,(255,90,110),2,2)
    return b.p.done(flash=.55 if hurt and t<.5 else 0)
A={ # name: painter, animations with frame counts
 'boar':(boar,{},dict(idle=6,walk=6,windup=4,charge=4)),'ram':(lambda *a,**q:boar(*a,ram=True,**q),{},dict(idle=6,walk=6,windup=4,charge=4)),
 'ember_imp':(imp,{},dict(idle=8,cast=4)),'ice_wisp':(lambda *a,**q:imp(*a,cold=True,**q),{},dict(idle=8,cast=4)),
 'sand_worm':(worm,{},dict(idle=8,cast=4)),'bog_frog':(frog,{},dict(idle=8,windup=2,leap=2)),
 'knight':(knight,{},dict(idle=6,walk=6,windup=4,charge=4)),'wraith':(wraith,{},dict(idle=8,cast=4,fade=8)),
 'hollow_king':(knight,dict(k=2,boss=True),dict(idle=6,walk=6,windup=4,charge=4)),'great_eye':(gazer,dict(k=2),dict(idle=8,cast=4)),
 'sand_wyrm':(worm,dict(k=2,boss=True),dict(idle=8,cast=4)),'bog_queen':(frog,dict(k=2,boss=True),dict(idle=8,windup=2,leap=2)),
 'frost_heart':(lambda *a,**q:imp(*a,cold=True,**q),dict(k=2,boss=True),dict(idle=8,cast=4)),'storm_ram':(lambda *a,**q:boar(*a,ram=True,**q),dict(k=2,boss=True),dict(idle=6,walk=6,windup=4,charge=4)),
 'slime_king':(slimeking,dict(k=2),dict(idle=8,windup=2,leap=2)),'ember_lord':(imp,dict(k=2,boss=True),dict(idle=8,cast=4))}
def sheets(name):
    fn,kw,an=A[name]; k=kw.get('k',1); o={}
    for a,n in {**an,'hurt':4}.items():
        if a=='fade': o[a]=strip([[fn(d,'idle',i/n,alpha=[1,.85,.6,.4,.25,.25,.25,.25][i],**kw) for i in range(n)] for d in range(3)]); continue
        o[a]=strip([[fn(d,a,i/n,**kw) for i in range(n)] for d in range(3)])
    o['die']=strip([[fn(d,'hurt',0,**kw),fn(d,'hurt',.6,**kw)]+[puff(48*k,48*k,24*k,26*k,i/6,k) for i in range(6)] for d in range(3)])
    return o
if __name__=='__main__':
    for n in sys.argv[1:] or list(A):
        os.makedirs('assets/art/'+n,exist_ok=True)
        for a,im in sheets(n).items(): im.save(f'assets/art/{n}/{a}.png')
